--!strict
-- District architecture. Each style turns one city block into buildings and returns the
-- block's "addresses" (front doors on the sidewalk) used by jobs and pedestrians.
local Kit = require(script.Parent.Kit)
local Shell = require(script.Parent.Shell)

local Styles = {}

local WINDOW_DAY = Color3.fromRGB(120, 150, 180)

local function pick(rng, list)
	return list[rng:range(1, #list)]
end

function Styles.streetLight(pos: Vector3, parent: Instance)
	local pole = Kit.part({
		Name = "StreetLight",
		Size = Vector3.new(0.8, 14, 0.8),
		CFrame = CFrame.new(pos + Vector3.new(0, 7, 0)),
		Color = Color3.fromRGB(40, 42, 50),
		Material = Enum.Material.Metal,
		Parent = parent,
		CastShadow = false,
	})
	local lamp = Kit.part({
		Name = "Lamp",
		Size = Vector3.new(2.4, 0.6, 2.4),
		CFrame = CFrame.new(pos + Vector3.new(0, 14.2, 0)),
		Color = Color3.fromRGB(255, 220, 160),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Parent = pole,
		Tags = { "NightLight" },
	})
	local light = Kit.light(lamp, Color3.fromRGB(255, 205, 150), 22, 0, "PointLight")
	light:AddTag("NightLightSource")
end

local CAR_COLORS = {
	{ 200, 40, 50 },
	{ 30, 60, 120 },
	{ 230, 230, 235 },
	{ 30, 30, 34 },
	{ 90, 160, 110 },
	{ 230, 180, 50 },
	{ 120, 130, 140 },
}

-- A simple parked car (anchored decoration, 6 parts). Long axis along Z.
function Styles.parkedCar(pos: Vector3, rng, parent: Instance)
	local m = Kit.model("ParkedCar", parent, true)
	local color = Kit.rgb(pick(rng, CAR_COLORS))
	Kit.part({
		Name = "Body",
		Size = Vector3.new(6, 2.2, 12),
		CFrame = CFrame.new(pos + Vector3.new(0, 2.1, 0)),
		Color = color,
		Material = Enum.Material.SmoothPlastic,
		Parent = m,
	})
	Kit.part({
		Name = "Cabin",
		Size = Vector3.new(5.2, 2, 6),
		CFrame = CFrame.new(pos + Vector3.new(0, 4.2, 0.5)),
		Color = Color3.fromRGB(30, 36, 48),
		Material = Enum.Material.Glass,
		Transparency = 0.2,
		Parent = m,
		CastShadow = false,
	})
	for _, w in { { -2.9, -4 }, { 2.9, -4 }, { -2.9, 4 }, { 2.9, 4 } } do
		Kit.part({
			Name = "Wheel",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(1, 2.4, 2.4),
			CFrame = CFrame.new(pos + Vector3.new(w[1], 1.2, w[2])),
			Color = Color3.fromRGB(20, 20, 22),
			Material = Enum.Material.Rubber,
			Parent = m,
			CastShadow = false,
		})
	end
end

function Styles.tree(pos: Vector3, rng, parent: Instance, palm: boolean?)
	local h = rng:range(10, 18)
	Kit.part({
		Name = "Trunk",
		Size = Vector3.new(1.4, h, 1.4),
		CFrame = CFrame.new(pos + Vector3.new(0, h / 2, 0)),
		Color = Color3.fromRGB(105, 75, 50),
		Material = Enum.Material.Wood,
		Parent = parent,
		CastShadow = false,
	})
	if palm then
		for i = 0, 4 do
			local a = i * math.pi * 2 / 5
			Kit.part({
				Name = "Frond",
				Size = Vector3.new(1, 0.4, 9),
				CFrame = CFrame.new(pos + Vector3.new(0, h, 0))
					* CFrame.Angles(0, a, 0)
					* CFrame.new(0, -1, 4)
					* CFrame.Angles(math.rad(-20), 0, 0),
				Color = Color3.fromRGB(70, 150, 70),
				Material = Enum.Material.Grass,
				CanCollide = false,
				Parent = parent,
			})
		end
	else
		Kit.part({
			Name = "Leaves",
			Shape = Enum.PartType.Ball,
			Size = Vector3.one * rng:range(9, 13),
			CFrame = CFrame.new(pos + Vector3.new(0, h + 2, 0)),
			Color = Color3.fromRGB(rng:range(60, 90), rng:range(120, 160), rng:range(60, 80)),
			Material = Enum.Material.Grass,
			CanCollide = false,
			Parent = parent,
		})
	end
end

function Styles.park(base: Vector3, inner: number, rng, parent: Instance)
	local m = Kit.model("Park", parent, true)
	Kit.part({
		Name = "Lawn",
		Size = Vector3.new(inner - 6, 0.4, inner - 6),
		CFrame = CFrame.new(base + Vector3.new(0, 1, 0)),
		Color = Color3.fromRGB(80, 140, 80),
		Material = Enum.Material.Grass,
		Parent = m,
	})
	for _ = 1, rng:range(3, 6) do
		Styles.tree(base + Vector3.new(rng:range(-35, 35), 1, rng:range(-35, 35)), rng, m)
	end
	Kit.part({
		Name = "Bench",
		Size = Vector3.new(6, 1, 2),
		CFrame = CFrame.new(base + Vector3.new(0, 2, 10)),
		Color = Color3.fromRGB(120, 85, 55),
		Material = Enum.Material.Wood,
		Parent = m,
		Tags = { "Seat" },
	})
end

local function windowBands(body: BasePart, parent: Instance, count: number)
	local size = body.Size
	for i = 1, count do
		local y = -size.Y / 2 + size.Y * (i / (count + 1))
		Kit.part({
			Name = "Windows",
			Size = Vector3.new(size.X + 0.2, 1.6, size.Z + 0.2),
			CFrame = body.CFrame * CFrame.new(0, y, 0),
			Color = WINDOW_DAY,
			Material = Enum.Material.Glass,
			Transparency = 0.1,
			CanCollide = false,
			CanQuery = false,
			Parent = parent,
			Tags = { "WindowBand" },
		})
	end
end

-- Returns fronts (address positions).
function Styles.block(d, base: Vector3, inner: number, rng, parent: Instance, names): { Vector3 }
	local palette = d.palette
	local fronts = {}
	local style = d.style
	if style == "towers" then
		local count = rng:range(1, 2)
		for i = 1, count do
			local w = rng:range(34, 52)
			local h = rng:range(d.height[1], d.height[2])
			local off = if count == 1
				then Vector3.zero
				else Vector3.new((i == 1 and -1 or 1) * 22, 0, rng:range(-10, 10))
			-- Tower with an enterable glass lobby on the ground floor.
			local tw = w * (if count == 2 then 0.8 else 1)
			local info = Shell.build(
				parent,
				"Tower",
				base + off,
				Vector3.new(tw, h, w),
				Kit.rgb(pick(rng, palette)),
				Enum.Material.Glass,
				{ glassFront = true, lod = true }
			)
			Shell.furnish(info, "lobby")
			local m = info.model
			local body = info.bounds
			windowBands(body, m, math.clamp(math.floor(h / 40), 2, 5))
			Kit.part({
				Name = "Crown",
				Size = Vector3.new(body.Size.X * 0.7, 6, body.Size.Z * 0.7),
				CFrame = body.CFrame * CFrame.new(0, h / 2 + 3, 0),
				Color = Color3.fromRGB(30, 32, 40),
				Material = Enum.Material.Metal,
				Parent = m,
			})
			if rng:next() < 0.35 then
				local sign = Kit.part({
					Name = "RoofSign",
					Size = Vector3.new(body.Size.X * 0.9, 8, 1),
					CFrame = body.CFrame * CFrame.new(0, h / 2 + 10, 0),
					Color = Color3.fromRGB(10, 10, 14),
					Parent = m,
				})
				Kit.sign(
					sign,
					pick(rng, names.towerSigns),
					{ color = Color3.fromRGB(120, 230, 255), background = Color3.fromRGB(10, 10, 14) }
				)
				Kit.sign(sign, pick(rng, names.towerSigns), {
					face = Enum.NormalId.Back,
					color = Color3.fromRGB(255, 120, 200),
					background = Color3.fromRGB(10, 10, 14),
				})
			end
			table.insert(fronts, base + off + Vector3.new(0, 1, -body.Size.Z / 2 - 6))
		end
	elseif style == "shops" then
		local n = rng:range(3, 4)
		local width = (inner - 8) / n
		for i = 1, n do
			local x = -inner / 2 + 4 + width * (i - 0.5)
			local h = rng:range(d.height[1], d.height[2])
			local m = Kit.model("Shop", parent, true)
			local color = Kit.rgb(pick(rng, palette))
			-- Enterable shop: hollow ground floor with counter, shelves and a service bell.
			local info = Shell.build(
				m,
				"Shop",
				base + Vector3.new(x, 0, 10),
				Vector3.new(width - 2, h, 40),
				color,
				Enum.Material.Brick,
				{ atomic = false }
			)
			info.model.Parent = m
			Shell.furnish(info, "shop")
			Shell.counter(info, "treat", "Buy a treat ($60)")
			Kit.part({
				Name = "Awning",
				Size = Vector3.new(width - 2, 0.6, 7),
				CFrame = CFrame.new(base + Vector3.new(x, 0.8 + 11, 10 - 20 - 3))
					* CFrame.Angles(math.rad(-12), 0, 0),
				Color = Kit.rgb(pick(rng, palette)),
				Material = Enum.Material.Fabric,
				Parent = m,
			})
			local sign = Kit.part({
				Name = "Sign",
				Size = Vector3.new(width - 4, 3, 0.5),
				CFrame = CFrame.new(base + Vector3.new(x, 0.8 + 14, 10 - 20.3)),
				Color = Color3.fromRGB(20, 20, 26),
				Parent = m,
			})
			Kit.sign(sign, pick(rng, names.shopNames), {
				face = Enum.NormalId.Back,
				color = Color3.fromRGB(255, 235, 200),
				background = Color3.fromRGB(30, 26, 24),
				font = Enum.Font.FredokaOne,
			})
			table.insert(fronts, base + Vector3.new(x, 1, -16))
		end
	elseif style == "houses" then
		for _, corner in
			{
				Vector3.new(-22, 0, -22),
				Vector3.new(22, 0, -22),
				Vector3.new(-22, 0, 22),
				Vector3.new(22, 0, 22),
			}
		do
			local m = Kit.model("House", parent, true)
			local h = rng:range(d.height[1], d.height[2])
			local p = base + corner
			local facing = if corner.Z < 0 then -1 else 1
			Kit.part({
				Name = "Body",
				Size = Vector3.new(28, h, 24),
				CFrame = CFrame.new(p + Vector3.new(0, 0.8 + h / 2, 0)),
				Color = Kit.rgb(pick(rng, palette)),
				Material = Enum.Material.WoodPlanks,
				Parent = m,
			})
			Kit.part({
				ClassName = "WedgePart",
				Name = "RoofA",
				Size = Vector3.new(30, 7, 13),
				CFrame = CFrame.new(p + Vector3.new(0, 0.8 + h + 3.5, -6.5)) * CFrame.Angles(0, math.pi, 0),
				Color = Color3.fromRGB(120, 60, 50),
				Material = Enum.Material.Slate,
				Parent = m,
			})
			Kit.part({
				ClassName = "WedgePart",
				Name = "RoofB",
				Size = Vector3.new(30, 7, 13),
				CFrame = CFrame.new(p + Vector3.new(0, 0.8 + h + 3.5, 6.5)),
				Color = Color3.fromRGB(120, 60, 50),
				Material = Enum.Material.Slate,
				Parent = m,
			})
			Kit.part({
				Name = "Door",
				Size = Vector3.new(4, 7, 0.4),
				CFrame = CFrame.new(p + Vector3.new(0, 0.8 + 3.5, facing * 12.2)),
				Color = Color3.fromRGB(90, 60, 40),
				Material = Enum.Material.Wood,
				Parent = m,
			})
			Kit.part({
				Name = "PorchLight",
				Size = Vector3.new(0.8, 0.8, 0.8),
				CFrame = CFrame.new(p + Vector3.new(3, 0.8 + 7, facing * 12.6)),
				Color = Color3.fromRGB(255, 210, 150),
				Material = Enum.Material.Neon,
				Parent = m,
				Tags = { "NightLight" },
			})
			table.insert(fronts, p + Vector3.new(0, 1, facing * 18))
		end
		Styles.tree(base + Vector3.new(0, 0.8, 0), rng, parent)
	elseif style == "mansions" then
		local m = Kit.model("Mansion", parent, true)
		local h = rng:range(d.height[1], d.height[2])
		Kit.part({
			Name = "Body",
			Size = Vector3.new(56, h, 36),
			CFrame = CFrame.new(base + Vector3.new(0, 0.8 + h / 2, 8)),
			Color = Kit.rgb(pick(rng, palette)),
			Material = Enum.Material.Marble,
			Parent = m,
		})
		Kit.part({
			Name = "Wing",
			Size = Vector3.new(20, h * 0.7, 20),
			CFrame = CFrame.new(base + Vector3.new(30, 0.8 + h * 0.35, 18)),
			Color = Kit.rgb(pick(rng, palette)),
			Material = Enum.Material.Marble,
			Parent = m,
		})
		Kit.part({
			Name = "Roof",
			Size = Vector3.new(60, 2, 40),
			CFrame = CFrame.new(base + Vector3.new(0, 0.8 + h + 1, 8)),
			Color = Color3.fromRGB(60, 64, 70),
			Material = Enum.Material.Slate,
			Parent = m,
		})
		windowBands(m:FindFirstChild("Body") :: BasePart, m, 2)
		Kit.part({
			Name = "Pool",
			Size = Vector3.new(26, 0.6, 12),
			CFrame = CFrame.new(base + Vector3.new(-10, 1.2, -26)),
			Color = Color3.fromRGB(60, 190, 230),
			Material = Enum.Material.Glass,
			Transparency = 0.2,
			CanCollide = false,
			Parent = m,
		})
		for i = -1, 1, 2 do
			Kit.part({
				Name = "Hedge",
				Size = Vector3.new(4, 5, 40),
				CFrame = CFrame.new(base + Vector3.new(i * 40, 3.3, -10)),
				Color = Color3.fromRGB(50, 110, 55),
				Material = Enum.Material.Grass,
				Parent = m,
			})
		end
		table.insert(fronts, base + Vector3.new(0, 1, -16))
	elseif style == "industrial" or style == "docks" then
		local m = Kit.model(if style == "docks" then "Warehouse" else "Factory", parent, true)
		local h = rng:range(d.height[1], d.height[2])
		Kit.part({
			Name = "Body",
			Size = Vector3.new(64, h, 48),
			CFrame = CFrame.new(base + Vector3.new(0, 0.8 + h / 2, 10)),
			Color = Kit.rgb(pick(rng, palette)),
			Material = Enum.Material.CorrodedMetal,
			Parent = m,
		})
		Kit.part({
			Name = "RollerDoor",
			Size = Vector3.new(18, 14, 0.5),
			CFrame = CFrame.new(base + Vector3.new(0, 0.8 + 7, 10 - 24.2)),
			Color = Color3.fromRGB(150, 150, 140),
			Material = Enum.Material.DiamondPlate,
			Parent = m,
		})
		if style == "industrial" and rng:next() < 0.5 then
			Kit.part({
				Name = "Chimney",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(h + 30, 8, 8),
				CFrame = CFrame.new(base + Vector3.new(20, 0.8 + (h + 30) / 2, 24))
					* CFrame.Angles(0, 0, math.rad(90)),
				Color = Color3.fromRGB(120, 70, 55),
				Material = Enum.Material.Brick,
				Parent = m,
			})
		end
		for _ = 1, rng:range(1, 4) do
			Kit.part({
				Name = "Container",
				Size = Vector3.new(8, 8.5, 20),
				CFrame = CFrame.new(base + Vector3.new(rng:range(-40, 40), 0.8 + 4.25, rng:range(-42, -30)))
					* CFrame.Angles(0, math.rad(rng:range(0, 1) * 90), 0),
				Color = Kit.rgb(
					pick(rng, { { 180, 60, 50 }, { 40, 90, 150 }, { 220, 170, 60 }, { 60, 130, 90 } })
				),
				Material = Enum.Material.CorrodedMetal,
				Parent = m,
			})
		end
		table.insert(fronts, base + Vector3.new(0, 1, -20))
	end
	return fronts
end

function Styles.beach(d, rng, parent: Instance, addAddress: (Vector3) -> ())
	local x0, x1 = d.center[1] - d.size[1] / 2, d.center[1] + d.size[1] / 2
	for i = 1, 26 do
		local x = x0 + (x1 - x0) * (i / 27) + rng:range(-15, 15)
		Styles.tree(Vector3.new(x, 0, 890 + rng:range(0, 20)), rng, parent, true)
		if i % 2 == 0 then
			local m = Kit.model("Umbrella", parent, true)
			local p = Vector3.new(x + 10, 0, 950 + rng:range(-10, 10))
			Kit.part({
				Name = "Pole",
				Size = Vector3.new(0.4, 8, 0.4),
				CFrame = CFrame.new(p + Vector3.new(0, 4, 0)),
				Color = Color3.new(1, 1, 1),
				Parent = m,
			})
			Kit.part({
				Name = "Canopy",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.6, 10, 10),
				CFrame = CFrame.new(p + Vector3.new(0, 8, 0)) * CFrame.Angles(0, 0, math.rad(90)),
				Color = Kit.rgb(d.palette[rng:range(1, #d.palette)]),
				Material = Enum.Material.Fabric,
				CanCollide = false,
				Parent = m,
			})
			Kit.part({
				Name = "Towel",
				Size = Vector3.new(4, 0.2, 7),
				CFrame = CFrame.new(p + Vector3.new(4, 0.1, 0)),
				Color = Kit.rgb(d.palette[rng:range(1, #d.palette)]),
				Material = Enum.Material.Fabric,
				CanCollide = false,
				Parent = m,
				Tags = { "Seat" },
			})
		end
		if i % 5 == 0 then
			local m = Kit.model("Bungalow", parent, true)
			local p = Vector3.new(x, 0, 905)
			Kit.part({
				Name = "Deck",
				Size = Vector3.new(30, 2, 24),
				CFrame = CFrame.new(p + Vector3.new(0, 1, 0)),
				Color = Color3.fromRGB(170, 130, 90),
				Material = Enum.Material.WoodPlanks,
				Parent = m,
			})
			Kit.part({
				Name = "Hut",
				Size = Vector3.new(20, 12, 16),
				CFrame = CFrame.new(p + Vector3.new(0, 8, 0)),
				Color = Color3.fromRGB(240, 230, 210),
				Material = Enum.Material.WoodPlanks,
				Parent = m,
			})
			Kit.part({
				ClassName = "WedgePart",
				Name = "Thatch",
				Size = Vector3.new(22, 5, 18),
				CFrame = CFrame.new(p + Vector3.new(0, 16.5, 0)),
				Color = Color3.fromRGB(200, 170, 110),
				Material = Enum.Material.Grass,
				Parent = m,
			})
			addAddress(p + Vector3.new(0, 2, -16))
		end
	end
	-- Lifeguard tower and boardwalk planks
	Kit.part({
		Name = "Boardwalk",
		Size = Vector3.new(d.size[1], 1, 12),
		CFrame = CFrame.new(d.center[1], 0.5, 880),
		Color = Color3.fromRGB(160, 120, 80),
		Material = Enum.Material.WoodPlanks,
		Parent = parent,
	})
end

function Styles.pier(d, parent: Instance)
	local cx, cz = d.center[1], d.center[2]
	Kit.part({
		Name = "Deck",
		Size = Vector3.new(d.size[1], 2, d.size[2]),
		CFrame = CFrame.new(cx, 1, cz),
		Color = Color3.fromRGB(110, 80, 60),
		Material = Enum.Material.WoodPlanks,
		Parent = parent,
	})
	for ix = -2, 2 do
		for iz = -2, 2 do
			Kit.part({
				Name = "Piling",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(40, 3, 3),
				CFrame = CFrame.new(cx + ix * 70, -19, cz + iz * 60) * CFrame.Angles(0, 0, math.rad(90)),
				Color = Color3.fromRGB(80, 60, 45),
				Material = Enum.Material.Wood,
				Parent = parent,
				CastShadow = false,
			})
		end
	end
	-- Neon railings
	for _, side in { -1, 1 } do
		Kit.part({
			Name = "NeonRail",
			Size = Vector3.new(d.size[1], 0.6, 0.6),
			CFrame = CFrame.new(cx, 4, cz + side * d.size[2] / 2),
			Color = Color3.fromRGB(255, 60, 180),
			Material = Enum.Material.Neon,
			Parent = parent,
			Tags = { "NightLight" },
		})
		Kit.part({
			Name = "NeonRail",
			Size = Vector3.new(0.6, 0.6, d.size[2]),
			CFrame = CFrame.new(cx + side * d.size[1] / 2, 4, cz),
			Color = Color3.fromRGB(60, 220, 255),
			Material = Enum.Material.Neon,
			Parent = parent,
			Tags = { "NightLight" },
		})
	end
	-- Walkway from the beach to the pier
	Kit.part({
		Name = "Walkway",
		Size = Vector3.new(24, 2, 90),
		CFrame = CFrame.new(cx + 120, 1, cz - 190),
		Color = Color3.fromRGB(110, 80, 60),
		Material = Enum.Material.WoodPlanks,
		Parent = parent,
	})
end

function Styles.undercity(d, parent: Instance)
	local c = Vector3.new(d.center[1], d.elevation, d.center[2])
	local w, l, h = d.size[1], d.size[2], 40
	local m = Kit.model("UndercityShell", parent)
	local wall = Color3.fromRGB(45, 52, 60)
	Kit.part({
		Name = "Floor",
		Size = Vector3.new(w, 2, l),
		CFrame = CFrame.new(c - Vector3.new(0, 1, 0)),
		Color = Color3.fromRGB(40, 44, 50),
		Material = Enum.Material.Concrete,
		Parent = m,
	})
	Kit.part({
		Name = "Ceiling",
		Size = Vector3.new(w, 2, l),
		CFrame = CFrame.new(c + Vector3.new(0, h, 0)),
		Color = wall,
		Material = Enum.Material.Concrete,
		Parent = m,
	})
	for _, s in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
		local size = if s[1] ~= 0 then Vector3.new(2, h, l) else Vector3.new(w, h, 2)
		Kit.part({
			Name = "Wall",
			Size = size,
			CFrame = CFrame.new(c + Vector3.new(s[1] * w / 2, h / 2, s[2] * l / 2)),
			Color = wall,
			Material = Enum.Material.Concrete,
			Parent = m,
		})
	end
	-- Flooded channel and pipe work
	Kit.part({
		Name = "Channel",
		Size = Vector3.new(w - 20, 0.6, 18),
		CFrame = CFrame.new(c + Vector3.new(0, 0.2, -40)),
		Color = Color3.fromRGB(40, 120, 140),
		Material = Enum.Material.Glass,
		Transparency = 0.3,
		CanCollide = false,
		Parent = m,
	})
	for i = -3, 3 do
		Kit.part({
			Name = "Pipe",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(l, 3, 3),
			CFrame = CFrame.new(c + Vector3.new(i * 28, h - 4, 0)) * CFrame.Angles(0, math.rad(90), 0),
			Color = Color3.fromRGB(90, 70, 55),
			Material = Enum.Material.CorrodedMetal,
			Parent = m,
		})
		local lamp = Kit.part({
			Name = "CageLamp",
			Size = Vector3.new(1.5, 1.5, 1.5),
			CFrame = CFrame.new(c + Vector3.new(i * 28, h - 8, 30)),
			Color = Color3.fromRGB(90, 220, 240),
			Material = Enum.Material.Neon,
			Parent = m,
		})
		Kit.light(lamp, Color3.fromRGB(90, 220, 240), 30, 1.2)
	end
end

return Styles
