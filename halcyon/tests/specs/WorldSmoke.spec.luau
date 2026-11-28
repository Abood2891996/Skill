-- Smoke test: runs the real world/vehicle/interior builders against tests/mock/Roblox.luau.
-- Catches runtime errors (nil indexes, bad math, NaN positions) and checks that every
-- location, prop and door the story and systems depend on actually exists in the world.
local M = loadMock()
local CityBuilder = use("src/server/World/CityBuilder")
local VehicleFactory = use("src/server/World/VehicleFactory")
local InteriorBuilder = use("src/server/World/InteriorBuilder")
local Districts = use("src/shared/Config/Districts")
local Quests = use("src/shared/Config/Story/Quests")
local Characters = use("src/shared/Config/Story/Characters")
local Properties = use("src/shared/Config/Properties")
local Vehicles = use("src/shared/Config/Vehicles")
local Jobs = use("src/shared/Config/Jobs")

local world
describe("CityBuilder (mock engine)", function()
	it("builds Halcyon Bay without errors", function()
		world = CityBuilder.build()
		expect(world ~= nil).toBeTruthy()
	end)

	it("stays inside the part budget", function()
		local parts = M.countParts(world.folder)
		print(
			string.format(
				"    city parts: %d, instances by class: Model=%d SurfaceGui=%d PointLight=%d ProximityPrompt=%d",
				parts,
				M.created.Model or 0,
				M.created.SurfaceGui or 0,
				M.created.PointLight or 0,
				M.created.ProximityPrompt or 0
			)
		)
		expect(parts).toBeGreaterThan(1500)
		expect(parts).toBeLessThan(12000)
		expect((M.created.PointLight or 0) < 400).toBeTruthy()
	end)

	it("resolves every configured location to a finite position", function()
		for id in Districts.Locations do
			local p = world.locations[id]
			if not p then
				error("missing location " .. id)
			end
			M.checkFinite(p, id)
		end
		for _, extra in { "spire_roof", "undercity_arrival", "vip_inside", "hill_road" } do
			expect(world.locations[extra] ~= nil).toBeTruthy()
		end
	end)

	it("places landmarks in their own district (snapping kept them inside)", function()
		for id, loc in Districts.Locations do
			local d = world.districtById[loc.district]
			local p = world.locations[id]
			if not d.hidden and (d.style ~= "beach" and d.style ~= "pier") then
				local inside = math.abs(p.X - d.center[1]) <= d.size[1] / 2
					and math.abs(p.Z - d.center[2]) <= d.size[2] / 2
				if not inside then
					error(id .. " snapped outside " .. d.id)
				end
			end
		end
	end)

	it("no two landmarks share a city block", function()
		local seen = {}
		for id, loc in Districts.Locations do
			local d = world.districtById[loc.district]
			if not d.hidden and d.style ~= "beach" and d.style ~= "pier" and loc.offset[2] == 0 then
				local p = world.locations[id]
				local key = math.round(p.X) .. ":" .. math.round(p.Z)
				if seen[key] then
					error(id .. " shares a block with " .. seen[key])
				end
				seen[key] = id
			end
		end
	end)

	it("generates job addresses and pedestrian nodes", function()
		expect(#world.allAddresses).toBeGreaterThan(100)
		expect(#world.sidewalkNodes).toBeGreaterThan(100)
		for _, d in Districts.List do
			if not d.hidden then
				if #world.addresses[d.id] == 0 then
					error("no addresses in " .. d.id)
				end
			end
		end
		for _, job in Jobs.List do
			expect(world.locations[job.hub] ~= nil).toBeTruthy()
		end
	end)

	it("creates every story prop that quests ask the player to interact with", function()
		local props = {}
		for _, p in M.services.CollectionService:GetTagged("StoryProp") do
			props[p:GetAttribute("PropId")] = true
		end
		for _, q in Quests.Story do
			for _, stage in q.stages do
				for _, o in stage.objectives do
					if o.type == "interact" and not props[o.target] then
						error("quest " .. q.id .. " needs missing prop " .. o.target)
					end
				end
			end
		end
	end)

	it("every property has a working entrance door", function()
		local served = {}
		for _, door in M.services.CollectionService:GetTagged("PropertyDoor") do
			for _, id in string.split(door:GetAttribute("Properties"), ",") do
				served[id] = true
			end
			expect(door:FindFirstChildOfClass("ProximityPrompt") ~= nil).toBeTruthy()
		end
		for _, p in Properties.List do
			if not served[p.id] then
				error("no door for " .. p.id)
			end
		end
	end)

	it("has screens, boards, spawn, boat pads and stations", function()
		local CS = M.services.CollectionService
		expect(#CS:GetTagged("NewsScreen")).toBeGreaterThan(3)
		expect(#CS:GetTagged("AdBoard")).toBeGreaterThan(1)
		expect(#CS:GetTagged("BoatSpawn")).toBe(2)
		expect(#CS:GetTagged("JobStation")).toBe(5)
		expect(#CS:GetTagged("LeaderboardBoard")).toBe(1)
		expect(world.folder:FindFirstChild("ArrivalSpawn", true) ~= nil).toBeTruthy()
		for _, npc in Characters.NPCs do
			expect(world.locations[npc.location] ~= nil).toBeTruthy()
		end
	end)
end)

describe("Playability (mock engine)", function()
	local CS = M.services.CollectionService
	local Characters = use("src/shared/Config/Story/Characters")
	local MapIcons = use("src/shared/Config/MapIcons")

	it("every landmark building is enterable: a doorway, a floor and furniture", function()
		local checked = 0
		for _, name in
			{
				"FerryTerminal",
				"DockOffice",
				"HalcyonWire",
				"CityHall",
				"SwiftBoxHub",
				"PorchlightCafe",
				"BaysideHospital",
				"Station9",
				"RustbeltGarage",
				"PixelPalace",
				"BaylineMotors",
			}
		do
			local model = world.folder:FindFirstChild(name, true)
			if not model then
				error("missing landmark " .. name)
			end
			expect(model:FindFirstChild("Lintel") ~= nil).toBeTruthy()
			expect(model:FindFirstChild("Floor") ~= nil).toBeTruthy()
			expect(model:FindFirstChild("Furniture") ~= nil).toBeTruthy()
			-- the doorway is a real gap: two front pieces with space between them
			local fronts = {}
			for _, c in model:GetChildren() do
				if c.Name == "Front" then
					table.insert(fronts, c)
				end
			end
			expect(#fronts).toBe(2)
			local gap = math.abs(fronts[1].Position.X - fronts[2].Position.X)
				- (fronts[1].Size.X + fronts[2].Size.X) / 2
			expect(gap >= 9.9).toBeTruthy()
			checked += 1
		end
		expect(checked).toBe(11)
	end)

	it("most city shops and tower lobbies are enterable too", function()
		local shells = 0
		for _, d in world.folder:GetDescendants() do
			if d.Name == "Lintel" then
				shells += 1
			end
		end
		expect(shells).toBeGreaterThan(150)
		expect(#CS:GetTagged("BoostCounter")).toBeGreaterThan(50)
	end)

	it("story characters stand inside their buildings, not in the street", function()
		for id, npc in Characters.NPCs do
			local at = world.locations[npc.location]
			local spot = npc.spot or { 0, -26 }
			local stand = at + Vector3.new(spot[1], 0, spot[2])
			local bounds
			for _, d in world.folder:GetDescendants() do
				if
					d.Name == "Bounds"
					and math.abs(d.Position.X - at.X) < 1
					and math.abs(d.Position.Z - at.Z) < 1
				then
					bounds = d
				end
			end
			if bounds then
				local inside = math.abs(stand.X - bounds.Position.X) < bounds.Size.X / 2 - 1
					and math.abs(stand.Z - bounds.Position.Z) < bounds.Size.Z / 2 - 1
				if not inside then
					error(id .. " stands outside their building")
				end
			end
		end
	end)

	it("has 8 free car stands, each with a prompt and a show car", function()
		local stands = CS:GetTagged("RentalStand")
		expect(#stands).toBe(#MapIcons.FreeCars)
		for _, s in stands do
			expect(s:FindFirstChildOfClass("ProximityPrompt") ~= nil).toBeTruthy()
			expect(s.Parent:FindFirstChild("ShowCar") ~= nil).toBeTruthy()
			expect(s:GetAttribute("SpawnX") ~= nil).toBeTruthy()
		end
	end)

	it("every home entrance has a real building behind it", function()
		for _, door in CS:GetTagged("PropertyDoor") do
			local model = door.Parent
			if model.Name:find("Entrance_") then
				expect(model:FindFirstChild("Body") ~= nil).toBeTruthy()
			end
		end
	end)

	it("labels every landmark and every map icon points at a real place", function()
		expect(#CS:GetTagged("Landmark")).toBeGreaterThan(30)
		for _, e in MapIcons.Icons do
			if not world.locations[e.location] then
				error("map icon for unknown location " .. e.location)
			end
			expect(MapIcons.Categories[e.category] ~= nil).toBeTruthy()
		end
	end)

	it("roads and pavements are never buried: land is made of exact Parts, not Terrain", function()
		for _, fill in M.terrainFills do
			local name = fill.material and fill.material.Name
			if name ~= "Water" and name ~= "Rock" then
				-- terrain is allowed only for the sea and the eastern cliffs (no roads there)
				error("terrain " .. tostring(name) .. " used for land at " .. tostring(fill.center))
			end
		end
		local maxGround = -math.huge
		for _, d in world.folder.Ground:GetChildren() do
			local top = d.Position.Y + d.Size.Y / 2
			if top < 30 then
				maxGround = math.max(maxGround, top)
			end
		end
		expect(maxGround <= 0.001).toBeTruthy()
		for _, r in world.folder.Roads:GetChildren() do
			if r.Name == "Road" then
				local top = r.Position.Y + r.Size.Y / 2
				if top < 30 and top < 0.39 then
					error("road below street level")
				end
			end
		end
	end)

	it("leaves no accidental empty fields: most mainland blocks have buildings", function()
		local parks, blocks = 0, 0
		for _, d in world.folder:GetDescendants() do
			if d.Name == "Sidewalk" then
				blocks += 1
			elseif d.Name == "Park" then
				parks += 1
			end
		end
		expect(parks / blocks < 0.2).toBeTruthy()
	end)
end)

describe("VehicleFactory (mock engine)", function()
	it("builds every vehicle with a driver seat and the right drivetrain", function()
		for _, def in Vehicles.List do
			local model = VehicleFactory.build(
				def,
				{ cframe = CFrame.new(0, 10, 0), ownerId = 1, wheelDirection = 1, plate = "TEST" }
			)
			expect(model:FindFirstChild("DriveSeat") ~= nil).toBeTruthy()
			local motors, steering = 0, 0
			for _, d in model:GetDescendants() do
				if d.ClassName == "HingeConstraint" then
					if d.Name == "Motor" then
						motors += 1
					end
					if d.Name == "Steering" then
						steering += 1
					end
				end
			end
			if def.class == "boat" then
				expect(motors).toBe(0)
				expect(model.PrimaryPart:FindFirstChild("Thrust") ~= nil).toBeTruthy()
			elseif def.class == "bike" then
				expect(motors).toBe(2)
				expect(steering).toBe(1)
			else
				expect(motors).toBe(4)
				expect(steering).toBe(2)
			end
			local seats = 0
			for _, c in model:GetChildren() do
				if c.ClassName == "Seat" or c.ClassName == "VehicleSeat" then
					seats += 1
				end
			end
			if seats ~= def.seats then
				error(def.id .. " has " .. seats .. " seats, expected " .. def.seats)
			end
		end
	end)

	it("wheels sit below the chassis (ground clearance)", function()
		for _, def in Vehicles.List do
			if def.class ~= "boat" then
				local model = VehicleFactory.build(
					def,
					{ cframe = CFrame.new(0, 10, 0), ownerId = 1, wheelDirection = 1 }
				)
				local chassis = model.PrimaryPart
				local bottom = chassis.Position.Y - chassis.Size.Y / 2
				local w = model:FindFirstChild("Wheel1")
				local wheelBottom = w.Position.Y - w.Size.Y / 2
				if wheelBottom >= bottom then
					error(def.id .. " wheels don't reach below the chassis")
				end
			end
		end
	end)
end)

describe("InteriorBuilder (mock engine)", function()
	it("builds every home with every theme, with an exit door and spawn inside", function()
		local themes =
			{ "theme_plain", "theme_cozy", "theme_harbor", "theme_neon", "theme_marble", "theme_gold" }
		for _, p in Properties.List do
			for _, t in themes do
				local origin = Vector3.new(0, 3000, 0)
				local model, spawn, exit = InteriorBuilder.build(p, t, origin, "Tester", { lights = true })
				expect(exit:FindFirstChildOfClass("ProximityPrompt") ~= nil).toBeTruthy()
				local dx = math.abs(spawn.Position.X - origin.X)
				local dz = math.abs(spawn.Position.Z - origin.Z)
				expect(dx <= p.size[1] / 2 and dz <= p.size[3] / 2).toBeTruthy()
				expect(#model:GetChildren() > 8).toBeTruthy()
			end
		end
	end)
end)
