--!strict
-- Enterable buildings. `Shell.build` makes a hollow ground floor (floor, walls with a real
-- doorway facing the street, windows, a lit ceiling) with solid upper floors above it, and
-- `Shell.furnish` dresses the inside for what the building is (shop, café, office...).
-- The front of every building faces -Z (towards the street), matching the city layout.
local Kit = require(script.Parent.Kit)

local Shell = {}

local DOOR_W, DOOR_H = 10, 11
local GROUND_H = 16
local WALL = 1

export type Info = {
	model: Model,
	bounds: BasePart, -- invisible box covering the whole building (for anchoring signs/screens)
	floorY: number, -- top of the floor
	ceilingY: number,
	inner: Vector3, -- inner size of the ground floor
	center: Vector3, -- centre of the floor at floor height
	door: Vector3, -- just outside the doorway
}

local function rgb(c: Color3, f: number): Color3
	return Color3.new(math.clamp(c.R * f, 0, 1), math.clamp(c.G * f, 0, 1), math.clamp(c.B * f, 0, 1))
end

-- pos = ground centre of the footprint. size = full building size (X wide, Y tall, Z deep).
function Shell.build(
	parent: Instance,
	name: string,
	pos: Vector3,
	size: Vector3,
	color: Color3,
	material: Enum.Material?,
	opts: { glassFront: boolean?, atomic: boolean?, lod: boolean?, light: boolean? }?
): Info
	local o = opts or {}
	local m = Kit.model(name, parent, o.atomic ~= false)
	if o.lod then
		m.LevelOfDetail = Enum.ModelLevelOfDetail.StreamingMesh
	end
	local mat = material or Enum.Material.Concrete
	local base = pos.Y + 0.8 -- sidewalk top
	local h = math.min(size.Y, GROUND_H)
	local w, d = size.X, size.Z
	local floorY = base + 0.5
	-- Floor
	Kit.part({
		Name = "Floor",
		Size = Vector3.new(w, 1, d),
		CFrame = CFrame.new(pos.X, base, pos.Z),
		Color = Color3.fromRGB(70, 66, 62),
		Material = Enum.Material.Marble,
		Parent = m,
	})
	-- Back and side walls
	Kit.part({
		Name = "Wall",
		Size = Vector3.new(w, h, WALL),
		CFrame = CFrame.new(pos.X, base + h / 2, pos.Z + d / 2 - WALL / 2),
		Color = color,
		Material = mat,
		Parent = m,
	})
	for _, side in { -1, 1 } do
		Kit.part({
			Name = "Wall",
			Size = Vector3.new(WALL, h, d),
			CFrame = CFrame.new(pos.X + side * (w / 2 - WALL / 2), base + h / 2, pos.Z),
			Color = color,
			Material = mat,
			Parent = m,
		})
		-- window strip on the outside of each side wall
		Kit.part({
			Name = "Window",
			Size = Vector3.new(0.2, 4, d - 8),
			CFrame = CFrame.new(pos.X + side * (w / 2 + 0.05), base + h * 0.55, pos.Z),
			Color = Color3.fromRGB(150, 190, 220),
			Material = Enum.Material.Glass,
			Transparency = 0.2,
			CanCollide = false,
			CanQuery = false,
			Parent = m,
			Tags = { "WindowBand" },
		})
	end
	-- Front wall with a doorway in the middle
	local fz = pos.Z - d / 2 + WALL / 2
	local sideW = (w - DOOR_W) / 2
	local frontColor = if o.glassFront then Color3.fromRGB(170, 200, 225) else color
	local frontMat = if o.glassFront then Enum.Material.Glass else mat
	for _, side in { -1, 1 } do
		Kit.part({
			Name = "Front",
			Size = Vector3.new(sideW, h, WALL),
			CFrame = CFrame.new(pos.X + side * (DOOR_W / 2 + sideW / 2), base + h / 2, fz),
			Color = frontColor,
			Material = frontMat,
			Transparency = if o.glassFront then 0.35 else 0,
			Parent = m,
		})
	end
	Kit.part({
		Name = "Lintel",
		Size = Vector3.new(DOOR_W, h - DOOR_H, WALL),
		CFrame = CFrame.new(pos.X, base + DOOR_H + (h - DOOR_H) / 2, fz),
		Color = rgb(color, 0.8),
		Material = mat,
		Parent = m,
	})
	-- Door frame accent so entrances are easy to spot
	Kit.part({
		Name = "DoorFrame",
		Size = Vector3.new(DOOR_W + 2, 1, WALL + 0.4),
		CFrame = CFrame.new(pos.X, base + DOOR_H + 0.5, fz),
		Color = Color3.fromRGB(255, 205, 100),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Parent = m,
		Tags = { "NightLight" },
	})
	-- Ceiling / roof of the ground floor
	Kit.part({
		Name = "Ceiling",
		Size = Vector3.new(w, 1, d),
		CFrame = CFrame.new(pos.X, base + h + 0.5, pos.Z),
		Color = rgb(color, 0.7),
		Material = mat,
		Parent = m,
	})
	local lamp = Kit.part({
		Name = "CeilingLamp",
		Size = Vector3.new(math.min(w - 6, 14), 0.3, 3),
		CFrame = CFrame.new(pos.X, base + h - 0.2, pos.Z),
		Color = Color3.fromRGB(255, 244, 220),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Parent = m,
	})
	-- Real lights only where asked (landmarks): ordinary shops glow via the neon lamp, which
	-- keeps the light count low for phones.
	if o.light then
		Kit.light(lamp, Color3.fromRGB(255, 238, 210), math.max(w, d) * 0.8, 1.2)
	end
	-- Solid upper floors
	if size.Y > h + 2 then
		Kit.part({
			Name = "Upper",
			Size = Vector3.new(w, size.Y - h - 1, d),
			CFrame = CFrame.new(pos.X, base + h + 1 + (size.Y - h - 1) / 2, pos.Z),
			Color = color,
			Material = mat,
			Parent = m,
		})
	end
	local bounds = Kit.part({
		Name = "Bounds",
		Size = Vector3.new(w, size.Y, d),
		CFrame = CFrame.new(pos.X, base + size.Y / 2, pos.Z),
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Parent = m,
	})
	return {
		model = m,
		bounds = bounds,
		floorY = floorY,
		ceilingY = base + h,
		inner = Vector3.new(w - 2 * WALL, h, d - 2 * WALL),
		center = Vector3.new(pos.X, floorY, pos.Z),
		door = Vector3.new(pos.X, pos.Y, pos.Z - d / 2 - 6),
	}
end

------------------------------------------------------------------ furnishing
type Piece = {
	o: { number },
	s: { number },
	c: { number },
	m: string?,
	neon: boolean?,
	seat: boolean?,
	glass: boolean?,
}

local function place(info: Info, pieces: { Piece })
	for _, p in pieces do
		local size = Vector3.new(p.s[1], p.s[2], p.s[3])
		local cf = CFrame.new(info.center + Vector3.new(p.o[1], size.Y / 2 + (p.o[2] or 0), p.o[3]))
		local part = Kit.part({
			Name = "Furniture",
			Size = size,
			CFrame = cf,
			Color = Color3.fromRGB(p.c[1], p.c[2], p.c[3]),
			Material = if p.neon
				then Enum.Material.Neon
				elseif p.glass then Enum.Material.Glass
				elseif p.m then (Enum.Material :: any)[p.m]
				else Enum.Material.SmoothPlastic,
			Transparency = if p.glass then 0.3 else 0,
			Parent = info.model,
		})
		if p.seat then
			local seat = Instance.new("Seat")
			seat.Size = Vector3.new(size.X, 1, size.Z)
			seat.CFrame = part.CFrame * CFrame.new(0, size.Y / 2, 0)
			seat.Anchored = true
			seat.Transparency = 1
			seat.Parent = info.model
		end
	end
end

-- Layouts are in floor-local coordinates: x across, z from front (-) to back (+).
local function layout(kind: string, w: number, d: number): { Piece }
	local bx = w / 2 - 3 -- near side walls
	local bz = d / 2 - 3 -- near back wall
	local wood, dark, white = { 120, 85, 55 }, { 40, 42, 50 }, { 235, 235, 230 }
	if kind == "shop" then
		return {
			{ o = { 0, 0, bz - 4 }, s = { math.min(w - 8, 16), 4, 3 }, c = wood, m = "Wood" }, -- counter
			{ o = { -bx, 0, 0 }, s = { 2, 9, d * 0.55 }, c = dark }, -- shelves
			{ o = { bx, 0, 0 }, s = { 2, 9, d * 0.55 }, c = dark },
			{ o = { -bx + 1.6, 3, -3 }, s = { 1.2, 1.2, 1.2 }, c = { 230, 90, 80 } },
			{ o = { -bx + 1.6, 5, 2 }, s = { 1.2, 1.2, 1.2 }, c = { 90, 180, 230 } },
			{ o = { bx - 1.6, 3, 1 }, s = { 1.2, 1.2, 1.2 }, c = { 240, 200, 80 } },
			{ o = { bx - 1.6, 5, -2 }, s = { 1.2, 1.2, 1.2 }, c = { 120, 210, 140 } },
		}
	elseif kind == "cafe" then
		local t = {
			{ o = { 0, 0, bz - 3 }, s = { w * 0.6, 4, 3 }, c = wood, m = "Wood" },
			{ o = { -4, 4, bz - 2.5 }, s = { 2, 2.4, 2 }, c = { 160, 160, 170 }, m = "Metal" },
		}
		for i = -1, 1 do
			table.insert(t, { o = { i * (w / 3.5), 0, -2 }, s = { 4, 3, 4 }, c = white })
			table.insert(
				t,
				{ o = { i * (w / 3.5) - 3, 0, -2 }, s = { 1.6, 1.8, 1.6 }, c = { 200, 90, 60 }, seat = true }
			)
			table.insert(
				t,
				{ o = { i * (w / 3.5) + 3, 0, -2 }, s = { 1.6, 1.8, 1.6 }, c = { 200, 90, 60 }, seat = true }
			)
		end
		return t
	elseif kind == "office" or kind == "newsroom" then
		local t = {}
		for i = -1, 1 do
			for j = 0, 1 do
				table.insert(
					t,
					{ o = { i * (w / 3.4), 0, j * 9 - 2 }, s = { 6, 3, 3 }, c = wood, m = "Wood" }
				)
				table.insert(
					t,
					{
						o = { i * (w / 3.4), 3, j * 9 - 1.6 },
						s = { 2.6, 1.8, 0.3 },
						c = { 60, 200, 240 },
						neon = true,
					}
				)
			end
		end
		table.insert(t, { o = { 0, 2, bz }, s = { w * 0.6, 7, 0.4 }, c = { 20, 24, 30 } }) -- wall board
		return t
	elseif kind == "hall" then
		return {
			{ o = { 0, 0, bz - 6 }, s = { 14, 4, 4 }, c = { 200, 180, 140 }, m = "Marble" },
			{ o = { -bx + 2, 0, -4 }, s = { 3, 2, 10 }, c = wood, seat = true },
			{ o = { bx - 2, 0, -4 }, s = { 3, 2, 10 }, c = wood, seat = true },
			{ o = { -6, 0, 4 }, s = { 2, 14, 2 }, c = white, m = "Marble" },
			{ o = { 6, 0, 4 }, s = { 2, 14, 2 }, c = white, m = "Marble" },
		}
	elseif kind == "hospital" then
		local t = { { o = { 0, 0, -4 }, s = { 12, 4, 3 }, c = white } }
		for i = -1, 1, 2 do
			for j = 0, 1 do
				table.insert(
					t,
					{
						o = { i * (bx - 3), 0, j * 10 + 2 },
						s = { 4, 2, 8 },
						c = { 240, 240, 250 },
						seat = true,
					}
				)
				table.insert(
					t,
					{
						o = { i * (bx - 3) - i * 3, 0, j * 10 + 2 },
						s = { 0.2, 8, 8 },
						c = { 140, 200, 200 },
						glass = true,
					}
				)
			end
		end
		return t
	elseif kind == "station" then
		return {
			{ o = { -bx + 1, 0, 0 }, s = { 2, 7, d * 0.6 }, c = { 180, 40, 40 }, m = "Metal" }, -- lockers
			{ o = { bx - 4, 0, 4 }, s = { 0.8, 15, 0.8 }, c = { 200, 200, 210 }, m = "Metal" }, -- pole
			{ o = { 2, 0.05, -2 }, s = { w * 0.45, 0.1, d * 0.6 }, c = { 220, 190, 40 } }, -- bay lines
			{ o = { 6, 0, bz - 2 }, s = { 8, 3, 3 }, c = wood, seat = true },
		}
	elseif kind == "garage" then
		return {
			{ o = { -6, 0, 2 }, s = { 1, 6, 12 }, c = { 220, 180, 40 }, m = "Metal" }, -- lift
			{ o = { 6, 0, 2 }, s = { 1, 6, 12 }, c = { 220, 180, 40 }, m = "Metal" },
			{ o = { 0, 2, bz }, s = { w * 0.7, 8, 0.6 }, c = { 60, 60, 70 }, m = "DiamondPlate" }, -- tool wall
			{ o = { bx - 2, 0, -4 }, s = { 3, 3, 3 }, c = { 20, 20, 22 }, m = "Rubber" },
			{ o = { bx - 2, 3, -4 }, s = { 3, 3, 3 }, c = { 20, 20, 22 }, m = "Rubber" },
		}
	elseif kind == "arcade" then
		local t = { { o = { 0, 0, bz - 3 }, s = { 12, 4, 3 }, c = { 60, 20, 80 } } }
		for i = -2, 2 do
			if i ~= 0 then
				table.insert(t, { o = { i * 4.5, 0, 2 }, s = { 3, 6, 2.5 }, c = { 30, 30, 40 } })
				table.insert(
					t,
					{
						o = { i * 4.5, 4, 0.6 },
						s = { 2.4, 1.8, 0.2 },
						c = if i % 2 == 0 then { 255, 60, 170 } else { 60, 220, 255 },
						neon = true,
					}
				)
			end
		end
		return t
	elseif kind == "terminal" then
		return {
			{ o = { 0, 0, bz - 4 }, s = { 16, 4, 3 }, c = { 60, 90, 120 } }, -- ticket desk
			{ o = { -bx + 3, 0, -4 }, s = { 3, 2, 14 }, c = wood, seat = true },
			{ o = { bx - 3, 0, -4 }, s = { 3, 2, 14 }, c = wood, seat = true },
			{ o = { 0, 8, bz - 0.5 }, s = { 16, 4, 0.4 }, c = { 20, 20, 24 } }, -- departures board
		}
	elseif kind == "factory" then
		return {
			{ o = { -6, 0, 3 }, s = { 6, 6, 6 }, c = { 110, 110, 100 }, m = "CorrodedMetal" },
			{ o = { 6, 0, 3 }, s = { 6, 8, 6 }, c = { 130, 90, 60 }, m = "CorrodedMetal" },
			{ o = { 0, 0, -3 }, s = { w * 0.6, 2, 3 }, c = { 50, 50, 55 }, m = "DiamondPlate" }, -- conveyor
		}
	elseif kind == "club" then
		return {
			{ o = { 0, 0, bz - 3 }, s = { w * 0.6, 4, 3 }, c = { 200, 160, 60 }, m = "Foil" },
			{ o = { -bx + 2, 0, 0 }, s = { 4, 2.4, 12 }, c = { 60, 80, 120 }, m = "Fabric", seat = true },
			{ o = { bx - 2, 0, 0 }, s = { 4, 2.4, 12 }, c = { 60, 80, 120 }, m = "Fabric", seat = true },
		}
	elseif kind == "warehouse" then
		local t = {}
		for i = -1, 1 do
			table.insert(t, { o = { i * 7, 0, 4 }, s = { 4, 4, 4 }, c = { 160, 120, 70 }, m = "WoodPlanks" })
			table.insert(t, { o = { i * 7, 4, 4 }, s = { 4, 4, 4 }, c = { 150, 110, 65 }, m = "WoodPlanks" })
		end
		return t
	elseif kind == "lobby" then
		return {
			{ o = { 0, 0, bz - 4 }, s = { 10, 4, 3 }, c = { 220, 220, 225 }, m = "Marble" },
			{ o = { -bx + 2, 0, 0 }, s = { 3, 2, 8 }, c = { 40, 40, 48 }, seat = true },
			{ o = { bx - 2, 0, -bz + 4 }, s = { 2, 5, 2 }, c = { 70, 140, 70 }, m = "Grass" }, -- plant
		}
	end
	return {}
end

function Shell.furnish(info: Info, kind: string)
	place(info, layout(kind, info.inner.X, info.inner.Z))
end

-- Adds a counter that sells a small boost (handled by InteractionService, tag "BoostCounter").
function Shell.counter(info: Info, boost: string, label: string)
	local counter = Kit.part({
		Name = "ServiceBell",
		Size = Vector3.new(1, 1, 1),
		CFrame = CFrame.new(info.center + Vector3.new(0, 4.6, info.inner.Z / 2 - 7)),
		Color = Color3.fromRGB(230, 190, 80),
		Material = Enum.Material.Foil,
		Parent = info.model,
		Tags = { "BoostCounter" },
	})
	counter:SetAttribute("Boost", boost)
	Kit.prompt(counter, label, "Counter", 0, 10)
	return counter
end

return Shell
