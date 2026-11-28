--!strict
-- Generates Halcyon Bay from Config/Districts with a fixed seed, so every server builds the
-- identical city. Returns the world index other services use (locations, addresses, ...).
--
-- Performance budget (docs/ARCHITECTURE.md §Performance): ~6-9k parts total, buildings are
-- Atomic streaming models, towers use StreamingMesh LOD so the skyline renders from afar
-- at low cost, small decoration has no shadows and the city is fully anchored.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local DistrictsConfig = require(Shared.Config.Districts)
local Rng = require(Shared.Util.Rng)
local Kit = require(script.Parent.Kit)
local Landmarks = require(script.Parent.Landmarks)
local CityLayout = require(Shared.Domain.CityLayout)

local CityBuilder = {}

local BLOCK = DistrictsConfig.BlockSize
local ROAD = DistrictsConfig.RoadWidth
-- Roads run on lines at 60 + k*120 so cell centres sit on multiples of 120.
local MAIN = { minX = -1140, maxX = 1020, minZ = -860, maxZ = 840 }

local SHOP_NAMES = {
	"Noodle Theory",
	"Bayline Books",
	"Thread & Tide",
	"Pixel Pantry",
	"Velvet Vinyl",
	"Copper Kettle",
	"Gadget Garage",
	"Sunny Side",
	"Halcyon Hardware",
	"Mango & Mint",
	"Byte Bazaar",
	"The Grind",
	"Kite & Co.",
	"Lantern Lane",
	"Salt & Sugar",
	"Bloom Florist",
	"Fresh Catch",
	"Neon Noodles",
}
local TOWER_SIGNS =
	{ "ASHGROVE", "HALCYON WIRE", "VALE TRUST", "BAYLINE", "LUMEN BANK", "NOVA MEDIA", "TIDEWAY" }

type District = typeof(DistrictsConfig.List[1])

export type World = {
	folder: Folder,
	locations: { [string]: Vector3 },
	addresses: { [string]: { Vector3 } }, -- per district: building fronts on the sidewalk
	allAddresses: { Vector3 },
	sidewalkNodes: { Vector3 },
	districtAt: (pos: Vector3) -> string?,
	districtById: { [string]: District },
	surfaceY: (districtId: string) -> number,
}

local function inRect(d: District, x: number, z: number): boolean
	return math.abs(x - d.center[1]) <= d.size[1] / 2 and math.abs(z - d.center[2]) <= d.size[2] / 2
end

local function generatesBlocks(d: District): boolean
	return d.style ~= "beach" and d.style ~= "pier" and not d.hidden
end

function CityBuilder.build(): World
	local rng = Rng.new(DistrictsConfig.CitySeed)
	local old = Workspace:FindFirstChild("City")
	if old then
		old:Destroy()
	end
	local city = Instance.new("Folder")
	city.Name = "City"
	city.Parent = Workspace

	local byId: { [string]: District } = {}
	for _, d in DistrictsConfig.List do
		byId[d.id] = d
	end
	local crest = byId.crestview

	local function districtAt(pos: Vector3): string?
		-- Hidden districts first (the Undercity sits below Ironworks).
		for _, d in DistrictsConfig.List do
			if d.hidden and inRect(d, pos.X, pos.Z) and pos.Y < -60 then
				return d.id
			end
		end
		for _, d in DistrictsConfig.List do
			if not d.hidden and inRect(d, pos.X, pos.Z) then
				return d.id
			end
		end
		return nil
	end

	local function surfaceY(id: string): number
		local d = byId[id]
		return if d then d.elevation else 0
	end

	------------------------------------------------------------------ TERRAIN
	local terrain = Workspace.Terrain
	terrain:Clear()
	terrain.WaterColor = Color3.fromRGB(28, 110, 140)
	terrain.WaterReflectance = 0.6
	terrain.WaterTransparency = 0.35
	terrain.WaterWaveSize = 0.12
	terrain.WaterWaveSpeed = 8
	terrain:FillBlock(CFrame.new(0, -32, 200), Vector3.new(5200, 60, 5200), Enum.Material.Water)
	-- LAND is built from Parts, not Terrain. Terrain snaps heights to a 4-stud grid, so its
	-- surface rose above the roads and pavements and hid them (and showed green everywhere).
	-- Parts give exact heights: every road (top 0.4) and pavement (top 0.8) sits on top.
	-- Terrain is only used for the sea, the eastern cliffs and the islands.
	local ground = Instance.new("Folder")
	ground.Name = "Ground"
	ground.Parent = city
	local PAVEMENT = Color3.fromRGB(118, 120, 124)
	local function slab(
		name: string,
		minX: number,
		maxX: number,
		minZ: number,
		maxZ: number,
		top: number,
		depth: number,
		color: Color3,
		material: Enum.Material
	)
		-- Parts are limited to 2048 studs per axis: split big areas into tiles.
		local tile = 2000
		local x = minX
		while x < maxX do
			local x2 = math.min(x + tile, maxX)
			local z = minZ
			while z < maxZ do
				local z2 = math.min(z + tile, maxZ)
				Kit.part({
					Name = name,
					Size = Vector3.new(x2 - x, depth, z2 - z),
					CFrame = CFrame.new((x + x2) / 2, top - depth / 2, (z + z2) / 2),
					Color = color,
					Material = material,
					CastShadow = false,
					Parent = ground,
				})
				z = z2
			end
			x = x2
		end
	end
	-- Mainland and the Port Lumen strip (city pavement, not grass)
	slab(
		"Ground",
		MAIN.minX - 40,
		MAIN.maxX + 40,
		MAIN.minZ - 30,
		MAIN.maxZ + 30,
		0,
		12,
		PAVEMENT,
		Enum.Material.Concrete
	)
	slab("Ground", -1210, MAIN.minX - 40, -410, 490, 0, 12, PAVEMENT, Enum.Material.Concrete)
	-- Crestview plateau: rock cliffs with a lawn on top (roads and pavements sit above it)
	do
		local minX, maxX = crest.center[1] - crest.size[1] / 2 - 20, crest.center[1] + crest.size[1] / 2 + 20
		local minZ, maxZ = crest.center[2] - crest.size[2] / 2 - 20, crest.center[2] + crest.size[2] / 2 + 20
		slab(
			"Cliff",
			minX,
			maxX,
			minZ,
			maxZ,
			crest.elevation - 1,
			crest.elevation + 11,
			Color3.fromRGB(112, 102, 92),
			Enum.Material.Slate
		)
		slab(
			"Ground",
			minX,
			maxX,
			minZ,
			maxZ,
			crest.elevation,
			1,
			Color3.fromRGB(96, 140, 84),
			Enum.Material.Grass
		)
	end
	terrain:FillBlock(CFrame.new(1120, 0, -480), Vector3.new(200, 80, 600), Enum.Material.Rock) -- cliffs to the east
	-- Coral Coast: sand at street level, then a lower strip down to the water
	slab("Sand", -400, 1000, MAIN.maxZ + 30, 1010, 0, 12, Color3.fromRGB(226, 205, 150), Enum.Material.Sand)
	slab("Sand", -400, 1000, 1010, 1090, -0.6, 10, Color3.fromRGB(214, 192, 138), Enum.Material.Sand)
	-- Islands for exploration (boat-only shards)
	terrain:FillBall(Vector3.new(900, -14, 1120), 40, Enum.Material.Sand)
	terrain:FillBall(Vector3.new(1400, -20, 400), 70, Enum.Material.Grass)

	------------------------------------------------------------------ LANDMARKS FIRST
	-- Landmarks reserve their cells so generated blocks never overlap them.
	local reserved: { [string]: boolean } = {}
	local function cellKey(cx: number, cz: number): string
		return cx .. ":" .. cz
	end
	local locations: { [string]: Vector3 } = {}
	local ids = {}
	for id in DistrictsConfig.Locations do
		table.insert(ids, id)
	end
	table.sort(ids)
	for _, id in ids do
		local loc = DistrictsConfig.Locations[id]
		local d = byId[loc.district]
		local x = d.center[1] + loc.offset[1]
		local z = d.center[2] + loc.offset[3]
		local y = d.elevation + loc.offset[2]
		if generatesBlocks(d) and loc.offset[2] == 0 then
			-- snap to a free cell centre in the same district (elevated points such as the
			-- Spire roof belong to their tower's block and are placed by Landmarks)
			local cx, cz = math.round(x / BLOCK), math.round(z / BLOCK)
			local found = false
			for radius = 0, 3 do
				for dx = -radius, radius do
					for dz = -radius, radius do
						if not found and math.max(math.abs(dx), math.abs(dz)) == radius then
							local k = cellKey(cx + dx, cz + dz)
							local wx, wz = (cx + dx) * BLOCK, (cz + dz) * BLOCK
							if not reserved[k] and inRect(d, wx, wz) then
								reserved[k] = true
								x, z = wx, wz
								found = true
							end
						end
					end
				end
			end
		end
		locations[id] = Vector3.new(x, y, z)
	end

	------------------------------------------------------------------ ROADS
	local roads = Instance.new("Folder")
	roads.Name = "Roads"
	roads.Parent = city
	local asphalt = Color3.fromRGB(38, 40, 46)
	local marking = Color3.fromRGB(235, 210, 120)

	local function roadSegment(a: Vector3, b: Vector3, width: number)
		local mid = (a + b) / 2
		local len = (b - a).Magnitude
		if len < 1 then
			return
		end
		local cf = CFrame.lookAt(mid, b)
		Kit.part({
			Name = "Road",
			Size = Vector3.new(width, 0.4, len),
			CFrame = cf,
			Color = asphalt,
			Material = Enum.Material.Asphalt,
			Parent = roads,
			CastShadow = false,
		})
		Kit.part({
			Name = "Line",
			Size = Vector3.new(0.5, 0.05, len),
			CFrame = cf * CFrame.new(0, 0.22, 0),
			Color = marking,
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
			Parent = roads,
			CastShadow = false,
		})
	end

	-- The network itself comes from Shared/Domain/CityLayout (the map draws the same data).
	for _, seg in CityLayout.segments() do
		if seg.kind == "ramp" then
			local rise = seg.y1 - seg.y0
			local run = math.abs(seg.z0 - seg.z1)
			local len = math.sqrt(run * run + rise * rise)
			local angle = math.atan(rise / run)
			local mid = Vector3.new(seg.x0, (seg.y0 + seg.y1) / 2, (seg.z0 + seg.z1) / 2)
			Kit.part({
				Name = "HillRoad",
				Size = Vector3.new(seg.width, 1, len + 2),
				CFrame = CFrame.new(mid) * CFrame.Angles(angle, 0, 0),
				Color = asphalt,
				Material = Enum.Material.Asphalt,
				Parent = roads,
			})
			locations.hill_road = Vector3.new(seg.x0, 0, seg.z0)
		else
			roadSegment(Vector3.new(seg.x0, seg.y0, seg.z0), Vector3.new(seg.x1, seg.y1, seg.z1), seg.width)
		end
	end

	------------------------------------------------------------------ BLOCKS
	local addresses: { [string]: { Vector3 } } = {}
	local allAddresses: { Vector3 } = {}
	local sidewalkNodes: { Vector3 } = {}
	local districtFolders: { [string]: Folder } = {}
	for _, d in DistrictsConfig.List do
		local f = Instance.new("Folder")
		f.Name = d.name
		f.Parent = city
		districtFolders[d.id] = f
		addresses[d.id] = {}
	end

	local function addAddress(id: string, pos: Vector3)
		table.insert(addresses[id], pos)
		table.insert(allAddresses, pos)
	end

	local Styles = require(script.Parent.Styles)
	-- Nearest block-generating district by distance to its rectangle.
	local function nearestDistrict(x: number, z: number)
		local best, bestD = nil, math.huge
		for _, dd in DistrictsConfig.List do
			if generatesBlocks(dd) and dd.id ~= "crestview" then
				local dx = math.max(math.abs(x - dd.center[1]) - dd.size[1] / 2, 0)
				local dz = math.max(math.abs(z - dd.center[2]) - dd.size[2] / 2, 0)
				local dist = dx * dx + dz * dz
				if dist < bestD then
					best, bestD = dd, dist
				end
			end
		end
		return best
	end
	local lights = 0
	for cx = math.floor(MAIN.minX / BLOCK) + 1, math.floor(MAIN.maxX / BLOCK) do
		for cz = math.floor(MAIN.minZ / BLOCK) + 1, math.floor(MAIN.maxZ / BLOCK) do
			local wx, wz = cx * BLOCK, cz * BLOCK
			local id = districtAt(Vector3.new(wx, 0, wz))
			local d = id and byId[id]
			local y = if d then d.elevation else 0
			-- Blocks between districts take the style of the nearest district, so the whole
			-- mainland is city (no accidental empty fields). Gameplay still uses districtAt.
			local filler = false
			if not d then
				d = nearestDistrict(wx, wz)
				filler = true
			end
			local inner = BLOCK - ROAD
			local base = Vector3.new(wx, y, wz)
			if d and not generatesBlocks(d) then
				continue
			end
			-- sidewalk slab for every land block
			Kit.part({
				Name = "Sidewalk",
				Size = Vector3.new(inner, 0.8, inner),
				CFrame = CFrame.new(base + Vector3.new(0, 0.4, 0)),
				Color = Color3.fromRGB(150, 150, 155),
				Material = Enum.Material.Concrete,
				Parent = if d then districtFolders[d.id] else city,
			})
			table.insert(sidewalkNodes, base + Vector3.new(inner / 2 - 2, 1, inner / 2 - 2))
			-- Parked cars at the kerb make the streets feel lived-in.
			if
				d
				and (d.style == "towers" or d.style == "shops" or d.style == "houses")
				and rng:next() < 0.35
			then
				Styles.parkedCar(
					base + Vector3.new(inner / 2 + 4.5, 0.2, rng:range(-30, 30)),
					rng,
					if d then districtFolders[d.id] else city
				)
			end
			if (cx + cz) % 2 == 0 and lights < 220 then
				lights += 1
				Styles.streetLight(
					base + Vector3.new(inner / 2 - 2, 0.8, inner / 2 - 2),
					if d then districtFolders[d.id] else city
				)
			end
			if reserved[cellKey(cx, cz)] or not d then
				if not d then
					Styles.park(base, inner, rng, city)
				end
				continue
			end
			if rng:next() > d.density * (if filler then 0.9 else 1) then
				Styles.park(base, inner, rng, districtFolders[d.id])
				continue
			end
			local fronts = Styles.block(d, base, inner, rng, districtFolders[d.id], {
				shopNames = SHOP_NAMES,
				towerSigns = TOWER_SIGNS,
			})
			for _, f in fronts do
				addAddress(d.id, f)
			end
		end
	end

	------------------------------------------------------------------ SPECIAL AREAS
	Styles.beach(byId.coral, rng, districtFolders.coral, function(p)
		addAddress("coral", p)
	end)
	Styles.pier(byId.neonpier, districtFolders.neonpier)
	for _, p in { Vector3.new(-520, 3, 900), Vector3.new(-600, 3, 1060), Vector3.new(-420, 3, 1000) } do
		addAddress("neonpier", p)
	end
	Styles.undercity(byId.undercity, districtFolders.undercity)

	Landmarks.build(locations, districtFolders, byId)

	return {
		folder = city,
		locations = locations,
		addresses = addresses,
		allAddresses = allAddresses,
		sidewalkNodes = sidewalkNodes,
		districtAt = districtAt,
		districtById = byId,
		surfaceY = surfaceY,
	}
end

return CityBuilder
