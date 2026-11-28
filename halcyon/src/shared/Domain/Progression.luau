--!strict
local Economy = require(script.Parent.Parent.Config.Economy)

local Progression = {}

-- XP needed to go from `level` to `level + 1`.
function Progression.xpToNext(level: number): number
	return math.floor(Economy.Level.Base * level ^ Economy.Level.Exponent)
end

-- Returns level, xp into the current level, xp needed for the next level.
function Progression.fromTotalXp(totalXp: number): (number, number, number)
	local level = 1
	local remaining = math.max(0, math.floor(totalXp))
	while level < Economy.Level.Max do
		local need = Progression.xpToNext(level)
		if remaining < need then
			return level, remaining, need
		end
		remaining -= need
		level += 1
	end
	return Economy.Level.Max, 0, 0
end

function Progression.jobLevel(jobXp: number): number
	return math.clamp(1 + math.floor(jobXp / Economy.JobXpPerLevel), 1, Economy.JobMaxLevel)
end

return Progression
