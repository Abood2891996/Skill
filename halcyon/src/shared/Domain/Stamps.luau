--!strict
-- Daily Ledger Stamps: one per UTC day you play. Cumulative and never lost when you miss
-- days, so taking a break is never punished.
local Economy = require(script.Parent.Parent.Config.Economy)
local DailyRotation = require(script.Parent.DailyRotation)

local Stamps = {}

-- Returns nil if already stamped today, otherwise { count, rewards = {...} }.
function Stamps.claim(data: any, unix: number)
	local today = DailyRotation.dayKey(unix)
	if data.stamps.lastDay == today then
		return nil
	end
	data.stamps.lastDay = today
	data.stamps.count += 1
	local rewards = {}
	for _, reward in Economy.StampRewards do
		if reward.stamps == data.stamps.count then
			table.insert(rewards, reward)
		end
	end
	return { count = data.stamps.count, rewards = rewards }
end

function Stamps.nextReward(count: number)
	for _, reward in Economy.StampRewards do
		if reward.stamps > count then
			return reward
		end
	end
	return nil
end

return Stamps
