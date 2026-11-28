local Season = use("src/shared/Domain/Season")
local Seasons = use("src/shared/Config/Seasons")
local DistrictCup = use("src/shared/Domain/DistrictCup")
local Quests = use("src/shared/Config/Story/Quests")
local Vehicles = use("src/shared/Config/Vehicles")
local Status = use("src/shared/Config/Status")

local function unix(y, m, d)
	return os.time({ year = y, month = m, day = d, hour = 12 })
end

describe("Seasons", function()
	it("covers every month exactly once", function()
		local seen = {}
		for _, s in Seasons do
			for _, m in s.months do
				expect(seen[m] == nil).toBeTruthy()
				seen[m] = s.id
			end
		end
		for m = 1, 12 do
			expect(seen[m] ~= nil).toBeTruthy()
		end
	end)

	it("keys winter by the December it started in", function()
		local _, dec = Season.at(unix(2026, 12, 20))
		local _, jan = Season.at(unix(2027, 1, 10))
		local _, feb = Season.at(unix(2027, 2, 10))
		local s, mar = Season.at(unix(2027, 3, 10))
		expect(dec).toBe("winter:2026")
		expect(jan).toBe(dec)
		expect(feb).toBe(dec)
		expect(s.id).toBe("bloom")
		expect(mar).toBe("bloom:2027")
	end)

	it("every season has a 3-mission chain whose rewards exist", function()
		local paints = {}
		for _, p in Vehicles.Paints do
			paints[p.id] = p
		end
		for _, s in Seasons do
			local chain = {}
			for _, q in Quests.Seasonal do
				if q.season == s.id then
					table.insert(chain, q)
				end
			end
			expect(#chain).toBe(3)
			expect(paints[s.paint] ~= nil and paints[s.paint].price == nil).toBeTruthy() -- earned, never sold
			expect(Status.Titles[s.title] ~= nil).toBeTruthy()
		end
	end)
end)

describe("DistrictCup", function()
	it("merges points, ignores bad values and ranks deterministically", function()
		local r = DistrictCup.merge(nil, { maple = 5, port = 3 })
		DistrictCup.merge(r, { port = 2, grid = -50, coral = 0 / 0 })
		expect(r.maple).toBe(5)
		expect(r.port).toBe(5)
		expect(r.grid).toBe(nil)
		local s = DistrictCup.standings(r)
		expect(s[1].district).toBe("maple") -- tie broken alphabetically
		expect(DistrictCup.winner(r)).toBe("maple")
		expect(DistrictCup.winner({})).toBe(nil)
	end)

	it("you represent the district of your home", function()
		expect(DistrictCup.representing({ properties = { home = "crest_villa" } })).toBe("crestview")
		expect(DistrictCup.representing({ properties = { home = "ferry_loft" } })).toBe("port")
		expect(DistrictCup.representing({ properties = { home = "nope" } })).toBe("port")
	end)
end)
