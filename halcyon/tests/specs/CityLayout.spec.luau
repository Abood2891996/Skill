local CityLayout = use("src/shared/Domain/CityLayout")
local Districts = use("src/shared/Config/Districts")

describe("CityLayout", function()
	it("builds a road grid with avenues, a hill road and the coastal boulevard", function()
		local segs = CityLayout.segments()
		expect(#segs).toBeGreaterThan(30)
		local kinds = {}
		for _, s in segs do
			kinds[s.kind] = (kinds[s.kind] or 0) + 1
			expect(s.width >= CityLayout.ROAD).toBeTruthy()
			-- axis-aligned (the map draws them as straight bars)
			expect(math.abs(s.x1 - s.x0) < 1 or math.abs(s.z1 - s.z0) < 1).toBeTruthy()
		end
		expect(kinds.ramp).toBe(1)
		expect(kinds.boulevard).toBe(1)
		expect(kinds.avenue).toBeGreaterThan(3)
	end)

	it("never runs a ground-level road through the Crestview plateau", function()
		local crest
		for _, d in Districts.List do
			if d.id == "crestview" then
				crest = d
			end
		end
		local minX, maxX = crest.center[1] - crest.size[1] / 2, crest.center[1] + crest.size[1] / 2
		local minZ, maxZ = crest.center[2] - crest.size[2] / 2, crest.center[2] + crest.size[2] / 2
		for _, s in CityLayout.segments() do
			if s.kind ~= "ramp" and s.y0 < 1 then
				local midX, midZ = (s.x0 + s.x1) / 2, (s.z0 + s.z1) / 2
				local inside = midX > minX and midX < maxX and midZ > minZ and midZ < maxZ
				if inside then
					error(string.format("ground road through Crestview at %d,%d", midX, midZ))
				end
			end
		end
	end)

	it("finds the nearest street for summoning a car", function()
		local r = CityLayout.nearestRoad(10, 25, 200)
		expect(r ~= nil).toBeTruthy()
		expect(r.distance < 60).toBeTruthy()
		-- the point really is on a road segment's centre line
		local onRoad = false
		for _, s in CityLayout.segments() do
			if
				math.abs(s.z1 - s.z0) < 1
				and math.abs(r.z - s.z0) < 0.01
				and r.x >= math.min(s.x0, s.x1) - 0.01
				and r.x <= math.max(s.x0, s.x1) + 0.01
			then
				onRoad = true
			elseif
				math.abs(s.x1 - s.x0) < 1
				and math.abs(r.x - s.x0) < 0.01
				and r.z >= math.min(s.z0, s.z1) - 0.01
				and r.z <= math.max(s.z0, s.z1) + 0.01
			then
				onRoad = true
			end
		end
		expect(onRoad).toBeTruthy()
		expect(math.abs(r.dirX) + math.abs(r.dirZ)).toBeNear(1, 0.001)
		-- on the Crestview plateau, the street height is the plateau's
		local crest = CityLayout.nearestRoad(780, -480, 200)
		expect(crest.y > 30).toBeTruthy()
		-- out at sea: nothing nearby
		expect(CityLayout.nearestRoad(3000, 3000, 200)).toBe(nil)
	end)

	it("returns the same cached network to every caller (server and map agree)", function()
		expect(CityLayout.segments()).toBe(CityLayout.segments())
		expect(#CityLayout.land()).toBe(5)
	end)
end)
