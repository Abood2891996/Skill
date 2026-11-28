--!strict
-- District prosperity: a living, server-wide economy layer. Work, events and purchases in a
-- district raise it; it drifts back over time. High prosperity = better pay, slightly higher
-- shop prices and a "booming" look (more lights, more pedestrians). Pure logic.
local Economy = require(script.Parent.Parent.Config.Economy)

local P = Economy.Prosperity
local Prosperity = {}
Prosperity.__index = Prosperity

function Prosperity.new(districtIds: { string })
	local values = {}
	for _, id in districtIds do
		values[id] = P.Start
	end
	return setmetatable({ values = values }, Prosperity)
end

function Prosperity:get(id: string): number
	return self.values[id] or P.Start
end

function Prosperity:contribute(id: string, amount: number)
	if self.values[id] == nil then
		return
	end
	self.values[id] = math.clamp(self.values[id] + amount, P.Min, P.Max)
end

-- dt in seconds. Moves values toward Start at DecayPerHour.
function Prosperity:tick(dt: number)
	local step = P.DecayPerHour * dt / 3600
	for id, v in self.values do
		if v > P.Start then
			self.values[id] = math.max(P.Start, v - step)
		elseif v < P.Start then
			self.values[id] = math.min(P.Start, v + step)
		end
	end
end

local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function Prosperity:payMultiplier(id: string): number
	return lerp(P.PayMultiplier.Low, P.PayMultiplier.High, self:get(id) / P.Max)
end

function Prosperity:priceMultiplier(id: string): number
	return lerp(P.PriceMultiplier.Low, P.PriceMultiplier.High, self:get(id) / P.Max)
end

-- Highest-prosperity district (for the weekly "Boom District" news headline).
function Prosperity:leader(): (string?, number)
	local best, bestValue = nil, -1
	local ids = {}
	for id in self.values do
		table.insert(ids, id)
	end
	table.sort(ids)
	for _, id in ids do
		if self.values[id] > bestValue then
			best, bestValue = id, self.values[id]
		end
	end
	return best, bestValue
end

return Prosperity
