--!strict
-- Picks the daily and weekly missions for a period. Seeded by the period number so all
-- servers agree. Periods are UTC-based.
local Rng = require(script.Parent.Parent.Util.Rng)

local DailyRotation = {}

local DAY = 86400
local WEEK = DAY * 7
-- Unix epoch was a Thursday; offset so weeks start on Monday 00:00 UTC.
local WEEK_OFFSET = DAY * 3

function DailyRotation.dayKey(unix: number): number
	return unix // DAY
end

function DailyRotation.weekKey(unix: number): number
	return (unix + WEEK_OFFSET) // WEEK
end

function DailyRotation.secondsUntilNextDay(unix: number): number
	return DAY - unix % DAY
end

function DailyRotation.pick(pool: { any }, count: number, key: number, salt: string): { string }
	local rng = Rng.new(salt .. ":" .. tostring(key))
	local ids = {}
	for _, q in pool do
		table.insert(ids, q.id)
	end
	table.sort(ids)
	return rng:sample(ids, count)
end

return DailyRotation
