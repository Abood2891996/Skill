-- Cross-checks the configuration tables so content mistakes are caught before Studio.
local Districts = use("src/shared/Config/Districts")
local Collectibles = use("src/shared/Config/Collectibles")
local Properties = use("src/shared/Config/Properties")
local Jobs = use("src/shared/Config/Jobs")
local Vehicles = use("src/shared/Config/Vehicles")
local Events = use("src/shared/Config/Events")
local Economy = use("src/shared/Config/Economy")
local Status = use("src/shared/Config/Status")

local districtIds = {}
for _, d in Districts.List do
	districtIds[d.id] = true
end

describe("World config", function()
	it("locations, shards, homes and job hubs reference real districts/locations", function()
		for id, loc in Districts.Locations do
			if not districtIds[loc.district] then
				error("location " .. id .. " in unknown district")
			end
		end
		local seen = {}
		for _, s in Collectibles.Shards do
			expect(districtIds[s.district]).toBeTruthy()
			expect(seen[s.id] == nil).toBeTruthy()
			seen[s.id] = true
		end
		expect(#Collectibles.Shards).toBe(30)
		for _, p in Properties.List do
			if not Districts.Locations[p.entrance] then
				error("property " .. p.id .. " entrance missing")
			end
			expect(districtIds[p.district]).toBeTruthy()
		end
		for _, j in Jobs.List do
			if not Districts.Locations[j.hub] then
				error("job " .. j.id .. " hub missing")
			end
			if j.vehicle then
				local found = false
				for _, v in Vehicles.List do
					if v.id == j.vehicle and v.jobOnly == j.id then
						found = true
					end
				end
				if not found then
					error("job vehicle " .. j.vehicle .. " not defined as jobOnly for " .. j.id)
				end
			end
		end
		for _, e in Events.List do
			expect(districtIds[e.district]).toBeTruthy()
		end
	end)

	it("stamp rewards reference real titles and are in ascending order", function()
		local last = 0
		for _, r in Economy.StampRewards do
			expect(r.stamps > last).toBeTruthy()
			last = r.stamps
			if r.title then
				expect(Status.Titles[r.title] ~= nil).toBeTruthy()
			end
		end
	end)

	it("the starter vehicle and starter home are free", function()
		for _, v in Vehicles.List do
			if v.id == "scoot" then
				expect(v.price).toBe(0)
			end
		end
		for _, p in Properties.List do
			if p.id == "ferry_loft" then
				expect(p.price).toBe(0)
			end
		end
	end)
end)
