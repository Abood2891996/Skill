--!strict
-- Net worth, class tier and reputation tier. Pure logic.
local Status = require(script.Parent.Parent.Config.Status)
local Vehicles = require(script.Parent.Parent.Config.Vehicles)
local Properties = require(script.Parent.Parent.Config.Properties)

local Standing = {}

local vehicleValue, propertyValue, propertyTier = {}, {}, {}
for _, v in Vehicles.List do
	vehicleValue[v.id] = v.price or 0
end
for _, p in Properties.List do
	propertyValue[p.id] = p.price or 0
	propertyTier[p.id] = p.tier
end

-- Cash plus the cash value of owned vehicles and homes. Game Pass items count as 0:
-- status reflects what you built, and Robux can't buy a higher class tier directly.
function Standing.netWorth(data: any): number
	local total = data.cash
	for id in data.vehicles.owned do
		total += vehicleValue[id] or 0
	end
	for id in data.properties.owned do
		total += propertyValue[id] or 0
	end
	return total
end

function Standing.tier(netWorth: number)
	local current = Status.Tiers[1]
	for _, t in Status.Tiers do
		if netWorth >= t.minNetWorth then
			current = t
		end
	end
	return current
end

function Standing.repTier(rep: number): string
	local name = Status.Reputation[1].name
	for _, r in Status.Reputation do
		if rep >= r.min then
			name = r.name
		end
	end
	return name
end

function Standing.bestPropertyTier(data: any): number
	local best = 0
	for id in data.properties.owned do
		best = math.max(best, propertyTier[id] or 0)
	end
	return best
end

return Standing
