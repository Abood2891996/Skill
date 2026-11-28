--!strict
-- Cash, XP, levels and reputation. The ONLY place that changes these values.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Wallet = require(Shared.Domain.Wallet)
local Progression = require(Shared.Domain.Progression)
local Standing = require(Shared.Domain.Standing)
local Signal = require(Shared.Util.Signal)
local Format = require(Shared.Util.Format)
local Telemetry = require(script.Parent.Telemetry)

local EconomyService = {}
EconomyService.LevelUp = Signal.new() -- (player, newLevel)
EconomyService.CashEarned = Signal.new() -- (player, amount, source)

local S: any

-- Maps our sources to AnalyticsService transaction type names.
local TRANSACTION = {
	job = "Gameplay",
	quest = "Gameplay",
	collectible = "Gameplay",
	event = "Gameplay",
	stamp = "TimedReward",
	purchase = "IAP",
	resale = "Shop",
	premium = "TimedReward",
	admin = "Gameplay",
}

local function leaderstats(player: Player, data: any)
	local folder = player:FindFirstChild("leaderstats")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "leaderstats"
		local cash = Instance.new("StringValue")
		cash.Name = "Cash"
		cash.Parent = folder
		local level = Instance.new("IntValue")
		level.Name = "Level"
		level.Parent = folder
		folder.Parent = player
	end
	local level = Progression.fromTotalXp(data.xp);
	(folder :: any).Cash.Value = Format.shortCash(data.cash);
	(folder :: any).Level.Value = level
end

function EconomyService:Init(services)
	S = services
end

function EconomyService:Start()
	S.Data.ProfileLoaded:Connect(function(player, profile)
		leaderstats(player, profile.data)
	end)
end

local function data(player: Player): any?
	local profile = S.Data.get(player)
	return profile and profile.data
end

function EconomyService.grantCash(
	player: Player,
	amount: number,
	source: Wallet.Source,
	sku: string?
): boolean
	local d = data(player)
	if not d then
		return false
	end
	amount = math.floor(amount)
	Wallet.rollover(d, os.time())
	local ok, err = Wallet.grant(d, amount, source)
	if not ok then
		warn(
			string.format(
				"[Economy] refused grant of %s to %s: %s",
				tostring(amount),
				player.Name,
				tostring(err)
			)
		)
		return false
	end
	Telemetry.economy(player, "source", amount, d.cash, TRANSACTION[source] or "Gameplay", sku)
	leaderstats(player, d)
	S.State.dirty(player)
	if Wallet.isEarnedSource(source) then
		EconomyService.CashEarned:Fire(player, amount, source)
	end
	return true
end

function EconomyService.spendCash(
	player: Player,
	amount: number,
	reason: string,
	sku: string?
): (boolean, string?)
	local d = data(player)
	if not d then
		return false, "not loaded"
	end
	local ok, err = Wallet.spend(d, math.floor(amount), reason)
	if not ok then
		return false, err
	end
	if amount > 0 then
		Telemetry.economy(player, "sink", amount, d.cash, "Shop", sku or reason)
	end
	leaderstats(player, d)
	S.State.dirty(player)
	return true
end

-- Temporary XP boosts from shop/café counters (in memory only).
local boosts: { [Player]: { xp: number, untilT: number, name: string } } = {}

function EconomyService.setBoost(player: Player, name: string, xp: number, seconds: number)
	boosts[player] = { xp = xp, untilT = os.clock() + seconds, name = name }
end

function EconomyService.boost(player: Player)
	local b = boosts[player]
	if b and b.untilT > os.clock() then
		return { name = b.name, xp = b.xp, secondsLeft = b.untilT - os.clock() }
	end
	boosts[player] = nil
	return nil
end

function EconomyService.addXp(player: Player, amount: number)
	local d = data(player)
	if not d or amount <= 0 then
		return
	end
	local b = EconomyService.boost(player)
	if b then
		amount *= 1 + b.xp
	end
	local before = Progression.fromTotalXp(d.xp)
	d.xp += math.floor(amount)
	local after = Progression.fromTotalXp(d.xp)
	leaderstats(player, d)
	S.State.dirty(player)
	if after > before then
		EconomyService.LevelUp:Fire(player, after)
		S.State.notify(player, {
			kind = "levelup",
			title = "Level " .. after,
			text = "New vehicles, homes and jobs may now be unlocked.",
		})
		Telemetry.custom(player, "LevelUp", after)
	end
end

function EconomyService.addRep(player: Player, amount: number)
	local d = data(player)
	if not d or amount <= 0 then
		return
	end
	local before = Standing.repTier(d.rep)
	d.rep += math.floor(amount)
	local after = Standing.repTier(d.rep)
	S.State.dirty(player)
	S.Crews.contribute(player, math.floor(amount))
	if after ~= before then
		S.State.notify(
			player,
			{ kind = "rep", title = after, text = "The city is starting to know your name." }
		)
	end
	S.Quests.refresh(player)
end

-- Applies a reward table { cash, xp, rep, title, cosmetic } from quests, shards, stamps.
function EconomyService.applyReward(player: Player, reward: any, source: Wallet.Source)
	local d = data(player)
	if not d or not reward then
		return
	end
	if reward.cash and reward.cash > 0 then
		EconomyService.grantCash(player, reward.cash, source)
	end
	if reward.xp then
		EconomyService.addXp(player, reward.xp)
	end
	if reward.rep then
		EconomyService.addRep(player, reward.rep)
	end
	if reward.title then
		d.titles[reward.title] = true
		if d.title == "" then
			d.title = reward.title
		end
		S.Social.refreshNameplate(player)
	end
	if reward.cosmetic then
		d.cosmetics[reward.cosmetic] = true
	end
	S.State.dirty(player)
end

-- Values quests and the UI can ask about.
function EconomyService.stat(player: Player, name: string): number
	local d = data(player)
	if not d then
		return 0
	end
	if name == "level" then
		return (Progression.fromTotalXp(d.xp))
	elseif name == "rep" then
		return d.rep
	elseif name == "shards" then
		return d.stats.shards
	elseif name == "propertyTier" then
		return Standing.bestPropertyTier(d)
	elseif name == "netWorth" then
		return Standing.netWorth(d)
	end
	return 0
end

function EconomyService.level(player: Player): number
	return EconomyService.stat(player, "level")
end

return EconomyService
