--!strict
-- All cash changes go through here so the rules (integers only, caps, earned vs bought)
-- are enforced in one place. Operates on a player's profile data table.
local Economy = require(script.Parent.Parent.Config.Economy)

local Wallet = {}

export type Source =
	"job"
	| "quest"
	| "collectible"
	| "stamp"
	| "event"
	| "purchase"
	| "resale"
	| "admin"
	| "premium"

-- Sources that count as "earned by playing" (for leaderboards, quests, reputation).
local EARNED: { [string]: boolean } = { job = true, quest = true, collectible = true, event = true }

local function validAmount(amount: any): boolean
	return type(amount) == "number" and amount == amount and amount > 0 and math.floor(amount) == amount
end

-- Resets the per-day counters when the UTC day changes (also mid-session).
function Wallet.rollover(data: any, unix: number)
	local today = unix // 86400
	if data.stats.earnedDay ~= today then
		data.stats.earnedDay = today
		data.stats.earnedToday = 0
		data.stats.cashProductsToday = 0
	end
end

function Wallet.grant(data: any, amount: number, source: Source): (boolean, string?)
	if not validAmount(amount) then
		return false, "invalid amount"
	end
	if amount > Economy.MaxSingleGrant then
		return false, "grant exceeds MaxSingleGrant"
	end
	data.cash = math.min(Economy.MaxCash, data.cash + amount)
	if EARNED[source] then
		data.stats.earned += amount
		data.stats.earnedToday += amount
	end
	data.stats.lifetimeCash += amount
	return true
end

function Wallet.canAfford(data: any, amount: number): boolean
	return validAmount(amount) and data.cash >= amount
end

function Wallet.spend(data: any, amount: number, _reason: string): (boolean, string?)
	if amount == 0 then
		return true
	end
	if not validAmount(amount) then
		return false, "invalid amount"
	end
	if data.cash < amount then
		return false, "not enough cash"
	end
	data.cash -= amount
	data.stats.spent += amount
	return true
end

Wallet.isEarnedSource = function(source: string): boolean
	return EARNED[source] == true
end

return Wallet
