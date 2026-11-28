--!strict
-- Nameplates (name, title, class tier, reputation), titles and trails, daily Ledger Stamps
-- and the Roblox Premium thank-you. Status is visible to everyone: that's the point of
-- climbing - but it's earned status (net worth from play, reputation only from play).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Status = require(Shared.Config.Status)
local Cosmetics = require(Shared.Config.Cosmetics)
local Economy = require(Shared.Config.Economy)
local Standing = require(Shared.Domain.Standing)
local Stamps = require(Shared.Domain.Stamps)

local SocialService = {}
local S: any

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

function SocialService.refreshNameplate(player: Player)
	local profile = S.Data.get(player)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not profile or not head then
		return
	end
	local d = profile.data
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	local gui = head:FindFirstChild("Nameplate") :: BillboardGui?
	if not gui then
		local g = Instance.new("BillboardGui")
		g.Name = "Nameplate"
		g.Size = UDim2.fromOffset(220, 64)
		g.StudsOffset = Vector3.new(0, 2.8, 0)
		g.MaxDistance = 90
		for i, name in { "PlayerName", "Title", "Status" } do
			local label = Instance.new("TextLabel")
			label.Name = name
			label.BackgroundTransparency = 1
			label.Size = UDim2.new(1, 0, if i == 1 then 0.42 else 0.28, 0)
			label.Position = UDim2.fromScale(0, if i == 1 then 0 elseif i == 2 then 0.42 else 0.7)
			label.Font = if i == 1 then Enum.Font.GothamBlack else Enum.Font.GothamMedium
			label.TextScaled = true
			label.TextStrokeTransparency = 0.35
			label.Parent = g
		end
		g.Parent = head
		gui = g
	end
	local style = Cosmetics.Nameplates[d.cosmetics.nameplate_equipped or "nameplate_default"]
		or Cosmetics.Nameplates.nameplate_default
	local tier = Standing.tier(Standing.netWorth(d))
	local nameLabel = (gui :: any).PlayerName :: TextLabel
	local tag = S.Crews.tag(player)
	nameLabel.Text = if tag then "[" .. tag .. "] " .. player.DisplayName else player.DisplayName
	nameLabel.TextColor3 = rgb(style.color)
	nameLabel.TextStrokeColor3 = rgb(style.stroke)
	local titleLabel = (gui :: any).Title :: TextLabel
	titleLabel.Text = Status.Titles[d.title] or ""
	titleLabel.TextColor3 = Color3.fromRGB(255, 225, 150)
	local statusLabel = (gui :: any).Status :: TextLabel
	statusLabel.Text = tier.name .. " · " .. Standing.repTier(d.rep)
	statusLabel.TextColor3 = rgb(tier.color)
end

local function applyTrail(player: Player)
	local profile = S.Data.get(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not profile or not root then
		return
	end
	local old = root:FindFirstChild("CosmeticTrail")
	if old then
		old:Destroy()
	end
	local id = profile.data.cosmetics.trail_equipped
	local def = id and Cosmetics.Trails[id]
	if not def or not profile.data.cosmetics[id] then
		return
	end
	local a0 = root:FindFirstChild("TrailTop") or Instance.new("Attachment")
	a0.Name = "TrailTop"
	(a0 :: Attachment).Position = Vector3.new(0, 1, 0)
	a0.Parent = root
	local a1 = root:FindFirstChild("TrailBottom") or Instance.new("Attachment")
	a1.Name = "TrailBottom"
	(a1 :: Attachment).Position = Vector3.new(0, -1, 0)
	a1.Parent = root
	local trail = Instance.new("Trail")
	trail.Name = "CosmeticTrail"
	trail.Attachment0 = a0 :: Attachment
	trail.Attachment1 = a1 :: Attachment
	trail.Color = ColorSequence.new(rgb(def.colors[1]), rgb(def.colors[2]))
	trail.Transparency = NumberSequence.new(0.3, 1)
	trail.Lifetime = 0.5
	trail.LightEmission = 0.8
	trail.Parent = root
end

local function dailyStamp(player: Player)
	local profile = S.Data.get(player)
	if not profile then
		return
	end
	local result = Stamps.claim(profile.data, os.time())
	if not result then
		return
	end
	local text = string.format("Ledger Stamp #%d collected.", result.count)
	for _, reward in result.rewards do
		S.Economy.applyReward(player, reward, "stamp")
		text ..= " Reward unlocked!"
	end
	if S.Monetization.hasPerk(player, "stamp_bonus_1500") then
		S.Economy.grantCash(player, 1500, "stamp")
		text ..= " Insider bonus +$1,500."
	end
	if player.MembershipType == Enum.MembershipType.Premium then
		S.Economy.grantCash(player, Economy.PremiumDailyBonus, "premium")
		text ..= " Premium thank-you +$" .. Economy.PremiumDailyBonus .. "."
	end
	S.State.notify(player, { kind = "stamp", title = "Welcome back!", text = text })
end

function SocialService:Init(services)
	S = services
end

function SocialService:Start()
	S.Data.ProfileLoaded:Connect(function(player)
		local function onCharacter()
			task.wait(0.5)
			SocialService.refreshNameplate(player)
			applyTrail(player)
		end
		player.CharacterAdded:Connect(onCharacter)
		if player.Character then
			task.spawn(onCharacter)
		end
		task.delay(3, dailyStamp, player)
	end)

	-- Refresh nameplates periodically (net worth changes as people play)
	task.spawn(function()
		while true do
			task.wait(15)
			for _, p in Players:GetPlayers() do
				SocialService.refreshNameplate(p)
			end
		end
	end)

	local Schema = S.Net.Schema
	S.Net.handle("EquipTitle", { Schema.id() }, 1, 3, function(player, titleId)
		local profile = S.Data.get(player)
		if not profile or not (profile.data.titles[titleId] or titleId == "none") then
			return false, "Locked."
		end
		profile.data.title = if titleId == "none" then "" else titleId
		SocialService.refreshNameplate(player)
		S.State.dirty(player)
		return true
	end)
	S.Net.handle(
		"EquipCosmetic",
		{ Schema.oneOf({ "trail", "nameplate" }), Schema.id() },
		1,
		3,
		function(player, slot, id)
			local profile = S.Data.get(player)
			if not profile then
				return false
			end
			local d = profile.data
			local valid = if slot == "trail"
				then Cosmetics.Trails[id] ~= nil or id == "none"
				else Cosmetics.Nameplates[id] ~= nil
			local unlocked = id == "none" or id == "nameplate_default" or d.cosmetics[id]
			if not valid or not unlocked then
				return false, "Locked."
			end
			d.cosmetics[slot .. "_equipped"] = if id == "none" then nil else id
			SocialService.refreshNameplate(player)
			applyTrail(player)
			S.State.dirty(player)
			return true
		end
	)
	S.Net.handle(
		"SaveSettings",
		{ Schema.number(0, 1), Schema.number(0, 1), Schema.boolean() },
		0.5,
		2,
		function(player, music, sfx, low)
			local profile = S.Data.get(player)
			if not profile then
				return false
			end
			profile.data.settings.music = music
			profile.data.settings.sfx = sfx
			profile.data.settings.lowGraphics = low
			S.State.dirty(player)
			return true
		end
	)
	S.Net.handle("GuideSeen", {}, 0.2, 1, function(player)
		local profile = S.Data.get(player)
		if profile then
			profile.data.tutorial.guideSeen = true
			S.State.dirty(player)
		end
		return true
	end)
	S.Net.handle("IntroSeen", {}, 0.2, 1, function(player)
		local profile = S.Data.get(player)
		if profile then
			profile.data.tutorial.introSeen = true
			S.State.dirty(player)
		end
		require(script.Parent.Telemetry).onboarding(player, "intro_finished")
		return true
	end)
end

return SocialService
