--!strict
-- Game Passes, Developer Products and Subscriptions.
--  * All prompts are opened by the SERVER after checks (id configured, daily cash cap).
--  * Developer Product grants go through ReceiptProcessor (idempotent, save-confirmed).
--  * Pass/subscription ownership is checked with Roblox and cached per session.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Products = require(Shared.Config.Products)
local ReceiptProcessor = require(script.Parent.Parent.Data.ReceiptProcessor)
local Wallet = require(Shared.Domain.Wallet)
local Telemetry = require(script.Parent.Telemetry)

local MonetizationService = {}
local S: any

local owned: { [Player]: { [string]: boolean } } = {}
local subscribed: { [Player]: { [string]: boolean } } = {}
local pendingBillboard: { [Player]: string } = {}

local productByNumber: { [number]: string } = {}
for key, product in Products.DeveloperProducts do
	if product.id ~= 0 then
		productByNumber[product.id] = key
	end
end
local passByNumber: { [number]: string } = {}
for key, pass in Products.GamePasses do
	if pass.id ~= 0 then
		passByNumber[pass.id] = key
	end
end

function MonetizationService.ownsPass(player: Player, key: string): boolean
	return (owned[player] and owned[player][key]) == true
end

function MonetizationService.isSubscribed(player: Player, key: string): boolean
	return (subscribed[player] and subscribed[player][key]) == true
end

function MonetizationService.hasPerk(player: Player, perk: string): boolean
	for key, pass in Products.GamePasses do
		if MonetizationService.ownsPass(player, key) and table.find(pass.perks, perk) then
			return true
		end
	end
	for key, sub in Products.Subscriptions do
		if MonetizationService.isSubscribed(player, key) and table.find(sub.perks, perk) then
			return true
		end
	end
	return false
end

function MonetizationService.ownedPasses(player: Player)
	local list = {}
	for key in owned[player] or {} do
		list[key] = true
	end
	for key in subscribed[player] or {} do
		list["sub_" .. key] = true
	end
	return list
end

-- Applies one-time pass contents to the profile (titles, nameplates). Idempotent.
local function applyPassContents(player: Player)
	local profile = S.Data.get(player)
	if not profile then
		return
	end
	local d = profile.data
	for key in owned[player] or {} do
		local pass = Products.GamePasses[key]
		for _, perk in pass.perks do
			if perk:sub(1, 6) == "title_" then
				d.titles[perk] = true
			elseif perk == "nameplate_gold" then
				d.cosmetics.nameplate_gold = true
			end
		end
	end
	for key in subscribed[player] or {} do
		for _, perk in Products.Subscriptions[key].perks do
			if perk:sub(1, 6) == "title_" then
				d.titles[perk] = true
			end
		end
		d.cosmetics.trail_insider = true
		-- This month's exclusive Insider paint (kept forever once granted)
		local month = (os.date("!*t", os.time()) :: any).month
		local paintId = "paint_insider_" .. month
		if not d.cosmetics[paintId] then
			d.cosmetics[paintId] = true
			S.State.notify(
				player,
				{
					kind = "purchase",
					title = "Insider paint",
					text = "This month's exclusive paint is in your garage.",
				}
			)
		end
	end
	-- Gold nameplate is applied automatically the first time (players can change it later)
	if d.cosmetics.nameplate_gold and not d.cosmetics.nameplate_equipped then
		d.cosmetics.nameplate_equipped = "nameplate_gold"
	end
	S.State.dirty(player)
	S.Social.refreshNameplate(player)
end

local function refreshOwnership(player: Player)
	owned[player] = owned[player] or {}
	for key, pass in Products.GamePasses do
		if pass.id ~= 0 then
			local ok, has =
				pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, pass.id)
			if ok and has then
				owned[player][key] = true
			end
		end
	end
	subscribed[player] = {}
	for key, sub in Products.Subscriptions do
		if sub.id ~= "" then
			local ok, status =
				pcall(MarketplaceService.GetUserSubscriptionStatusAsync, MarketplaceService, player, sub.id)
			if ok and status and status.IsSubscribed then
				subscribed[player][key] = true
			end
		end
	end
	applyPassContents(player)
end

-- What a Developer Product does once paid for. Returns ok, err.
local function grant(player: Player, profile, productId: number): (boolean, string?)
	local key = productByNumber[productId]
	local product = key and Products.DeveloperProducts[key]
	if not product then
		return false, "unknown product"
	end
	local g = product.grant
	if g.cash then
		-- Bought cash: added to the wallet but never counted as "earned".
		local ok = S.Economy.grantCash(player, g.cash, "purchase", key)
		if not ok then
			return false, "cash grant failed"
		end
		profile.data.stats.cashProductsToday += 1
	elseif g.event == "sky_show" then
		S.Events.skyShow(player)
	elseif g.event == "billboard_message" then
		local text = pendingBillboard[player] or (player.DisplayName .. " says hello to Halcyon Bay!")
		pendingBillboard[player] = nil
		S.News.shoutout(player, text)
	end
	Telemetry.custom(
		player,
		"ProductGranted",
		product.price,
		{ [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = key }
	)
	S.State.notify(
		player,
		{ kind = "purchase", title = "Thank you!", text = product.name .. ": " .. product.summary }
	)
	return true
end

function MonetizationService:Init(services)
	S = services
end

function MonetizationService:Start()
	MarketplaceService.ProcessReceipt = function(receipt)
		local player = Players:GetPlayerByUserId(receipt.PlayerId)
		local decision = ReceiptProcessor.process(receipt, {
			getProfile = function()
				return player and S.Data.wait(player, 10)
			end,
			grant = function(profile, productId)
				return grant(player :: Player, profile, productId)
			end,
			save = function(profile)
				return S.Data.saveProfile(profile)
			end,
			now = os.time,
			log = warn,
		})
		return if decision == ReceiptProcessor.GRANTED
			then Enum.ProductPurchaseDecision.PurchaseGranted
			else Enum.ProductPurchaseDecision.NotProcessedYet
	end

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if purchased and passByNumber[passId] then
			owned[player] = owned[player] or {}
			owned[player][passByNumber[passId]] = true
			applyPassContents(player)
			local pass = Products.GamePasses[passByNumber[passId]]
			S.State.notify(player, {
				kind = "purchase",
				title = pass.name,
				text = "Unlocked. Enjoy - and thank you for supporting Halcyon!",
			})
			Telemetry.custom(
				player,
				"PassPurchased",
				pass.price,
				{ [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = passByNumber[passId] }
			)
		end
	end)

	Players.UserSubscriptionStatusChanged:Connect(function(player)
		refreshOwnership(player)
	end)

	S.Data.ProfileLoaded:Connect(function(player)
		refreshOwnership(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		owned[player] = nil
		subscribed[player] = nil
		pendingBillboard[player] = nil
	end)

	local Schema = S.Net.Schema
	S.Net.handle(
		"PromptPurchase",
		{ Schema.oneOf({ "pass", "product", "subscription" }), Schema.id() },
		0.5,
		2,
		function(player, kind, key)
			if kind == "pass" then
				local pass = Products.GamePasses[key]
				if not pass or pass.id == 0 then
					return false, "Coming soon."
				end
				if MonetizationService.ownsPass(player, key) then
					return false, "You already own this."
				end
				MarketplaceService:PromptGamePassPurchase(player, pass.id)
				return true
			elseif kind == "product" then
				local product = Products.DeveloperProducts[key]
				if not product or product.id == 0 then
					return false, "Coming soon."
				end
				local profile = S.Data.get(player)
				if
					product.grant.cash
					and profile
					and profile.data.stats.cashProductsToday >= Products.Limits.MaxCashProductsPerDay
				then
					return false, "Daily limit reached for cash bundles. See you tomorrow!"
				end
				MarketplaceService:PromptProductPurchase(player, product.id)
				return true
			else
				local sub = Products.Subscriptions[key]
				if not sub or sub.id == "" then
					return false, "Coming soon."
				end
				MarketplaceService:PromptSubscriptionPurchase(player, sub.id)
				return true
			end
		end
	)

	S.Net.handle("SetShoutout", { Schema.string(80) }, 0.2, 2, function(player, text)
		local filtered = S.Vehicles.filterText(player, text)
		if not filtered or filtered == "" then
			return false, "That message isn't allowed."
		end
		pendingBillboard[player] = filtered
		return true, filtered
	end)

	-- Reset the per-day counters with the UTC day.
	S.Data.ProfileLoaded:Connect(function(_, profile)
		Wallet.rollover(profile.data, os.time())
	end)
end

return MonetizationService
