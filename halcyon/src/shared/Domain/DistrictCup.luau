--!strict
-- Weekly District Cup: every player represents the district of their home. Work, events
-- and races earn points for that district across ALL servers (summed in a DataStore).
-- Residents of last week's winner get a reward when they next play. Pure logic.
local Properties = require(script.Parent.Parent.Config.Properties)

local DistrictCup = {}

local homeDistrict = {}
for _, p in Properties.List do
	homeDistrict[p.id] = p.district
end

DistrictCup.Points = { job = 1, event = 3, race = 2 }
DistrictCup.Reward = { cash = 10_000, rep = 25, title = "title_cup" }

function DistrictCup.representing(data: any): string
	return homeDistrict[data.properties.home] or "port"
end

-- Adds deltas into a stored record ({ [district] = points }). Returns the record.
function DistrictCup.merge(record: { [string]: number }?, deltas: { [string]: number }): { [string]: number }
	local out = record or {}
	for district, points in deltas do
		if type(points) == "number" and points > 0 then
			out[district] = (out[district] or 0) + math.floor(points)
		end
	end
	return out
end

function DistrictCup.standings(record: { [string]: number }?): { { district: string, points: number } }
	local list = {}
	for district, points in record or {} do
		table.insert(list, { district = district, points = points })
	end
	table.sort(list, function(a, b)
		if a.points ~= b.points then
			return a.points > b.points
		end
		return a.district < b.district -- deterministic tie-break
	end)
	return list
end

function DistrictCup.winner(record: { [string]: number }?): string?
	local s = DistrictCup.standings(record)
	return if s[1] and s[1].points > 0 then s[1].district else nil
end

return DistrictCup
