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

	it("returns the same cached network to every caller (server and map agree)", function()
		expect(CityLayout.segments()).toBe(CityLayout.segments())
		expect(#CityLayout.land()).toBe(5)
	end)
end)
