--!strict
-- Generates a home interior from a property definition + decor theme. Each owner gets a
-- private copy (a "pocket") far above the city, so every player can own any home.
local Kit = require(script.Parent.Kit)

local InteriorBuilder = {}

local THEMES = {
	theme_plain = {
		floor = { 200, 190, 175 },
		wall = { 235, 232, 225 },
		accent = { 90, 120, 160 },
		floorMat = "WoodPlanks",
		wallMat = "SmoothPlastic",
	},
	theme_cozy = {
		floor = { 150, 100, 70 },
		wall = { 240, 220, 190 },
		accent = { 200, 90, 60 },
		floorMat = "WoodPlanks",
		wallMat = "Fabric",
	},
	theme_harbor = {
		floor = { 180, 200, 210 },
		wall = { 220, 235, 245 },
		accent = { 30, 90, 140 },
		floorMat = "WoodPlanks",
		wallMat = "SmoothPlastic",
	},
	theme_neon = {
		floor = { 25, 20, 35 },
		wall = { 35, 30, 55 },
		accent = { 255, 60, 180 },
		floorMat = "Glass",
		wallMat = "SmoothPlastic",
	},
	theme_marble = {
		floor = { 240, 238, 232 },
		wall = { 250, 248, 244 },
		accent = { 180, 150, 90 },
		floorMat = "Marble",
		wallMat = "Marble",
	},
	theme_gold = {
		floor = { 40, 35, 30 },
		wall = { 30, 28, 26 },
		accent = { 212, 175, 55 },
		floorMat = "Granite",
		wallMat = "SmoothPlastic",
	},
}

local FURNITURE = {
	bed = { size = { 8, 2.5, 11 }, color = "accent" },
	kitchenette = { size = { 12, 4, 3 }, color = "wall" },
	sofa = { size = { 10, 3, 4 }, color = "accent" },
	table = { size = { 6, 3, 6 }, color = "floor" },
	pool = { size = { 24, 0.6, 12 }, color = { 70, 190, 230 }, glass = true },
	sky_pool = { size = { 30, 0.6, 14 }, color = { 70, 200, 240 }, glass = true },
	infinity_pool = { size = { 34, 0.6, 14 }, color = { 60, 190, 230 }, glass = true },
	fireplace = { size = { 8, 6, 2 }, color = { 120, 80, 60 }, fire = true },
	fire_pit = { size = { 5, 1, 5 }, color = { 90, 80, 70 }, fire = true },
	dj_booth = { size = { 8, 4, 4 }, color = { 30, 30, 40 }, neon = true },
	library = { size = { 14, 10, 2 }, color = { 110, 75, 50 } },
	cinema = { size = { 24, 12, 1 }, color = { 15, 15, 18 }, screen = true },
	chef_kitchen = { size = { 18, 4, 4 }, color = "wall" },
	ballroom = { size = { 40, 0.2, 30 }, color = { 240, 230, 200 }, floorDecal = true },
	beach_bar = { size = { 12, 4, 4 }, color = { 180, 140, 90 } },
}

local function rgb(theme, key)
	local c = if type(key) == "table" then key else theme[key]
	return Color3.fromRGB(c[1], c[2], c[3])
end

-- Returns model, spawn CFrame (inside the front door), exit part
function InteriorBuilder.build(
	def,
	themeId: string?,
	origin: Vector3,
	ownerName: string,
	extras: { lights: boolean?, showroom: { string }? }?
)
	local theme = THEMES[themeId or "theme_plain"] or THEMES.theme_plain
	local model = Instance.new("Model")
	model.Name = "Home_" .. ownerName
	local w, h, l = def.size[1], def.size[2], def.size[3]
	local floorMat = (Enum.Material :: any)[theme.floorMat]
	local wallMat = (Enum.Material :: any)[theme.wallMat]
	for floor = 0, def.floors - 1 do
		local y = origin.Y + floor * h
		Kit.part({
			Name = "Floor",
			Size = Vector3.new(w, 1, l),
			CFrame = CFrame.new(origin.X, y, origin.Z),
			Color = rgb(theme, "floor"),
			Material = floorMat,
			Parent = model,
		})
		for _, s in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local size = if s[1] ~= 0 then Vector3.new(1, h, l) else Vector3.new(w, h, 1)
			local wall = Kit.part({
				Name = "Wall",
				Size = size,
				CFrame = CFrame.new(origin.X + s[1] * w / 2, y + h / 2, origin.Z + s[2] * l / 2),
				Color = rgb(theme, "wall"),
				Material = wallMat,
				Parent = model,
			})
			-- A big window on the back wall: the "view" is what you pay for in a home.
			if s[2] == 1 then
				wall.Transparency = 0.6
				wall.Material = Enum.Material.Glass
				wall.Color = Color3.fromRGB(170, 210, 240)
			end
		end
		if floor > 0 then
			Kit.part({
				ClassName = "WedgePart",
				Name = "Stairs",
				Size = Vector3.new(6, h, 18),
				CFrame = CFrame.new(origin.X + w / 2 - 4, y - h / 2 + 0.5, origin.Z - l / 2 + 12),
				Color = rgb(theme, "accent"),
				Material = floorMat,
				Parent = model,
			})
		end
	end
	Kit.part({
		Name = "Ceiling",
		Size = Vector3.new(w, 1, l),
		CFrame = CFrame.new(origin.X, origin.Y + def.floors * h, origin.Z),
		Color = rgb(theme, "wall"),
		Material = wallMat,
		Parent = model,
	})
	local lamp = Kit.part({
		Name = "CeilingLamp",
		Size = Vector3.new(4, 0.4, 4),
		CFrame = CFrame.new(origin.X, origin.Y + h - 1, origin.Z),
		Color = Color3.fromRGB(255, 240, 210),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Parent = model,
	})
	Kit.light(lamp, Color3.fromRGB(255, 236, 200), math.max(w, l), 1.4)

	-- Furniture laid out along the walls from the feature list
	local features = table.clone(def.features)
	table.insert(features, 1, "sofa")
	table.insert(features, 2, "table")
	local slotX = -w / 2 + 8
	local row = 0
	for _, feature in features do
		local f = FURNITURE[feature]
		if f then
			local size = Vector3.new(f.size[1], f.size[2], f.size[3])
			if slotX + size.X > w / 2 - 4 then
				slotX = -w / 2 + 8
				row += 1
			end
			local z = origin.Z + l / 2 - 6 - row * 16
			local p = Kit.part({
				Name = feature,
				Size = size,
				CFrame = CFrame.new(origin.X + slotX + size.X / 2, origin.Y + 0.5 + size.Y / 2, z),
				Color = rgb(theme, f.color),
				Material = if f.glass
					then Enum.Material.Glass
					elseif f.neon then Enum.Material.Neon
					else Enum.Material.SmoothPlastic,
				Transparency = if f.glass then 0.25 else 0,
				CanCollide = not f.glass,
				Parent = model,
			})
			if f.fire then
				local fire = Instance.new("Fire")
				fire.Size = 4
				fire.Heat = 4
				fire.Parent = p
			end
			if feature == "sofa" or feature == "bed" then
				local seat = Instance.new("Seat")
				seat.Size = Vector3.new(size.X - 1, 1, 2)
				seat.CFrame = p.CFrame * CFrame.new(0, size.Y / 2, 0)
				seat.Anchored = true
				seat.Transparency = 1
				seat.Parent = model
			end
			slotX += size.X + 4
		end
	end

	-- Owner plaque + exit door
	local plaque = Kit.part({
		Name = "Plaque",
		Size = Vector3.new(10, 2.4, 0.4),
		CFrame = CFrame.new(origin.X, origin.Y + 10, origin.Z - l / 2 + 0.8),
		Color = Color3.fromRGB(20, 20, 26),
		Parent = model,
	})
	Kit.sign(
		plaque,
		ownerName .. "'s " .. def.name,
		{
			face = Enum.NormalId.Back,
			color = rgb(theme, "accent"),
			background = Color3.fromRGB(20, 20, 26),
			font = Enum.Font.Garamond,
		}
	)
	local exit = Kit.part({
		Name = "ExitDoor",
		Size = Vector3.new(6, 9, 0.6),
		CFrame = CFrame.new(origin.X, origin.Y + 5, origin.Z - l / 2 + 0.9),
		Color = Color3.fromRGB(80, 60, 45),
		Material = Enum.Material.Wood,
		Parent = model,
	})
	Kit.prompt(exit, "Leave", "Front door", 0, 10)

	if extras and extras.lights then
		for i = 1, 6 do
			local bulb = Kit.part({
				Name = "PartyLight",
				Size = Vector3.new(1, 1, 1),
				CFrame = CFrame.new(origin.X - w / 2 + i * w / 7, origin.Y + h - 2, origin.Z),
				Color = Color3.fromHSV(i / 6, 0.8, 1),
				Material = Enum.Material.Neon,
				CanCollide = false,
				Parent = model,
				Tags = { "PartyLight" },
			})
			Kit.light(bulb, bulb.Color, 20, 1)
		end
	end

	local spawn = CFrame.new(origin.X, origin.Y + 4, origin.Z - l / 2 + 8)
	return model, spawn, exit
end

return InteriorBuilder
