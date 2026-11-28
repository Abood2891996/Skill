--!strict
-- The city's road network and land shapes, computed from Config/Districts.
-- Shared by the server (CityBuilder builds it) and the client (the map draws it), so the
-- map is always an exact picture of the real city. Pure logic, unit-tested.
local Districts = require(script.Parent.Parent.Config.Districts)

local CityLayout = {}

local BLOCK = Districts.BlockSize
local ROAD = Districts.RoadWidth
local LINE_OFFSET = BLOCK / 2

CityLayout.BLOCK = BLOCK
CityLayout.ROAD = ROAD
CityLayout.MAIN = { minX = -1140, maxX = 1020, minZ = -860, maxZ = 840 }

export type Segment = {
	x0: number,
	z0: number,
	x1: number,
	z1: number,
	y0: number,
	y1: number,
	width: number,
	kind: "street" | "avenue" | "ramp" | "boulevard",
}

local cache: { Segment }? = nil

local function crestBounds()
	for _, d in Districts.List do
		if d.id == "crestview" then
			return d,
				d.center[1] - d.size[1] / 2 - 20,
				d.center[1] + d.size[1] / 2 + 20,
				d.center[2] - d.size[2] / 2 - 20,
				d.center[2] + d.size[2] / 2 + 20
		end
	end
	error("crestview district missing")
end

function CityLayout.segments(): { Segment }
	if cache then
		return cache
	end
	local out: { Segment } = {}
	local MAIN = CityLayout.MAIN
	local crest, cMinX, cMaxX, cMinZ, cMaxZ = crestBounds()
	local function add(x0, z0, x1, z1, y, width, kind)
		if math.abs(x1 - x0) + math.abs(z1 - z0) >= 1 then
			table.insert(
				out,
				{ x0 = x0, z0 = z0, x1 = x1, z1 = z1, y0 = y, y1 = y, width = width, kind = kind }
			)
		end
	end
	-- Every 4th line is a wider avenue: easier to read on the map, easier to navigate.
	local function kindFor(v: number): "street" | "avenue"
		return if math.floor((v - LINE_OFFSET) / BLOCK) % 4 == 0 then "avenue" else "street"
	end
	local function widthFor(k: string): number
		return if k == "avenue" then ROAD + 6 else ROAD
	end

	local x = MAIN.minX + LINE_OFFSET - (MAIN.minX % BLOCK)
	while x <= MAIN.maxX do
		local k = kindFor(x)
		if x > cMinX and x < cMaxX then
			add(x, MAIN.minZ, x, cMinZ, 0.2, widthFor(k), k)
			add(x, cMaxZ, x, MAIN.maxZ, 0.2, widthFor(k), k)
		else
			add(x, MAIN.minZ, x, MAIN.maxZ, 0.2, widthFor(k), k)
		end
		x += BLOCK
	end
	local z = MAIN.minZ + LINE_OFFSET - (MAIN.minZ % BLOCK)
	if z < MAIN.minZ then
		z += BLOCK
	end
	while z <= MAIN.maxZ do
		local k = kindFor(z)
		if z > cMinZ and z < cMaxZ then
			add(MAIN.minX, z, cMinX, z, 0.2, widthFor(k), k)
			add(cMaxX, z, MAIN.maxX, z, 0.2, widthFor(k), k)
		else
			add(MAIN.minX, z, MAIN.maxX, z, 0.2, widthFor(k), k)
		end
		z += BLOCK
	end
	-- Crestview's own grid on the plateau
	local ce = crest.elevation + 0.2
	for gx = math.ceil((cMinX + 20) / BLOCK), math.floor((cMaxX - 20) / BLOCK) do
		local lx = gx * BLOCK + LINE_OFFSET
		if lx > cMinX + 20 and lx < cMaxX - 20 then
			add(lx, cMinZ + 20, lx, cMaxZ - 20, ce, ROAD, "street")
		end
	end
	for gz = math.ceil((cMinZ + 20) / BLOCK), math.floor((cMaxZ - 20) / BLOCK) do
		local lz = gz * BLOCK + LINE_OFFSET
		if lz > cMinZ + 20 and lz < cMaxZ - 20 then
			add(cMinX + 20, lz, cMaxX - 20, lz, ce, ROAD, "street")
		end
	end
	-- Hill road from the Grid up to Crestview (x = 660 is a city road line)
	table.insert(out, {
		x0 = 660,
		z0 = cMaxZ + 130,
		x1 = 660,
		z1 = cMaxZ,
		y0 = 0,
		y1 = crest.elevation,
		width = ROAD + 6,
		kind = "ramp",
	})
	-- Coastal boulevard
	add(-380, 860, 1000, 860, 0.2, ROAD + 8, "boulevard")
	cache = out
	return out
end

-- Nearest point on any road to (x, z). Returns { x, y, z, dirX, dirZ, distance } or nil
-- if no road is within maxDistance. Used to put summoned cars on a real street.
function CityLayout.nearestRoad(x: number, z: number, maxDistance: number)
	local best, bestD = nil, maxDistance
	for _, seg in CityLayout.segments() do
		local ax, az, bx, bz = seg.x0, seg.z0, seg.x1, seg.z1
		local dx, dz = bx - ax, bz - az
		local len2 = dx * dx + dz * dz
		local t = if len2 > 0 then math.clamp(((x - ax) * dx + (z - az) * dz) / len2, 0, 1) else 0
		-- keep cars off the very ends of a road (junction edges)
		local px, pz = ax + dx * t, az + dz * t
		local d = math.sqrt((x - px) ^ 2 + (z - pz) ^ 2)
		if d < bestD then
			local len = math.sqrt(len2)
			bestD = d
			best = {
				x = px,
				z = pz,
				y = seg.y0 + (seg.y1 - seg.y0) * t,
				dirX = if len > 0 then dx / len else 0,
				dirZ = if len > 0 then dz / len else 1,
				distance = d,
				kind = seg.kind,
			}
		end
	end
	return best
end

-- Land areas for the map (rectangles in studs): mainland, port strip, plateau, beach, pier.
function CityLayout.land()
	local MAIN = CityLayout.MAIN
	local crest = crestBounds()
	return {
		{
			kind = "land",
			x = (MAIN.minX + MAIN.maxX) / 2,
			z = (MAIN.minZ + MAIN.maxZ) / 2,
			w = MAIN.maxX - MAIN.minX + 80,
			h = MAIN.maxZ - MAIN.minZ + 60,
		},
		{ kind = "land", x = -1000, z = 40, w = 420, h = 900 },
		{
			kind = "hill",
			x = crest.center[1],
			z = crest.center[2],
			w = crest.size[1] + 40,
			h = crest.size[2] + 40,
		},
		{ kind = "sand", x = 300, z = 960, w = 1400, h = 200 },
		{ kind = "pier", x = -560, z = 980, w = 360, h = 300 },
	}
end

return CityLayout
