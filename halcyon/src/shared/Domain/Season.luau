--!strict
-- Which season is active for a unix time, and a key that changes once per season per year.
local Seasons = require(script.Parent.Parent.Config.Seasons)

local Season = {}

function Season.at(unix: number)
	local t = os.date("!*t", unix) :: any
	local month, year = t.month :: number, t.year :: number
	for _, s in Seasons do
		if table.find(s.months, month) then
			-- Winter spans the new year: Jan/Feb belong to the previous December's season.
			local seasonYear = if s.id == "winter" and month <= 2 then year - 1 else year
			return s, s.id .. ":" .. seasonYear
		end
	end
	error("no season for month " .. month)
end

return Season
