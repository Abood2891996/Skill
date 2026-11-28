--!strict
-- Hand-designed landmarks placed at the named locations. Each landmark gives a district
-- its identity and a reason to visit. Interactive parts are tagged for services:
--   "StoryProp"   (attribute PropId)   -> InteractionService
--   "PropertyDoor"(attribute Property) -> PropertyService
--   "NewsScreen"  -> NewsService writes headlines
--   "AdBoard"     -> NewsService rotates official city info / event promos
--   "SponsorSlot" -> reserved frames where the owner may add Roblox's official ad units
--   "Spinner"     -> rotated on the client (no server cost)
--   "VipDoor"     -> MonetizationService checks the VIP pass
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(script.Parent.Kit)
local Shell = require(script.Parent.Shell)
local VehicleFactory = require(script.Parent.VehicleFactory)
local VehiclesConfig = require(ReplicatedStorage.Shared.Config.Vehicles)
local DistrictsConfig = require(ReplicatedStorage.Shared.Config.Districts)

local Landmarks = {}

-- Floating name + icon above a landmark, readable from far away (client hides it up close).
local function landmarkLabel(anchor: BasePart, icon: string, text: string, color: Color3, height: number)
	local gui = Instance.new("BillboardGui")
	gui.Name = "LandmarkLabel"
	gui.Size = UDim2.fromOffset(220, 64)
	gui.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	gui.MaxDistance = 900
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.Parent = gui
	local iconLabel = Instance.new("TextLabel")
	iconLabel.Name = "Icon"
	iconLabel.Size = UDim2.fromOffset(40, 40)
	iconLabel.Position = UDim2.new(0.5, -20, 0, 0)
	iconLabel.BackgroundColor3 = color
	iconLabel.Text = icon
	iconLabel.TextScaled = true
	iconLabel.Font = Enum.Font.GothamBold
	iconLabel.TextColor3 = Color3.new(1, 1, 1)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = iconLabel
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Thickness = 2
	stroke.Parent = iconLabel
	iconLabel.Parent = frame
	local name = Instance.new("TextLabel")
	name.Name = "Title"
	name.Size = UDim2.new(1, 0, 0, 22)
	name.Position = UDim2.fromOffset(0, 42)
	name.BackgroundTransparency = 1
	name.Text = text
	name.TextScaled = true
	name.Font = Enum.Font.GothamBlack
	name.TextColor3 = Color3.new(1, 1, 1)
	name.TextStrokeTransparency = 0.25
	name.Parent = frame
	gui.Parent = anchor
	anchor:AddTag("Landmark")
	anchor:SetAttribute("Icon", icon)
	anchor:SetAttribute("Title", text)
	return gui
end

-- What each landmark building is inside, plus its map/label icon and colour.
local KINDS = {
	FerryTerminal = { "terminal", "⛴", { 60, 140, 200 } },
	DockOffice = { "office", "⚓", { 60, 90, 120 } },
	MarinaClub = { "club", "⛵", { 60, 160, 200 } },
	HalcyonWire = { "newsroom", "📰", { 200, 60, 80 } },
	CityHall = { "hall", "🏛", { 180, 160, 110 } },
	SwiftBoxHub = { "warehouse", "📦", { 255, 140, 30 } },
	BaylineMotors = { "lobby", "🚗", { 90, 170, 255 } },
	Threadline = { "shop", "👕", { 120, 170, 150 } },
	PorchlightCafe = { "cafe", "☕", { 240, 180, 80 } },
	BaysideHospital = { "hospital", "🏥", { 220, 60, 60 } },
	Station9 = { "station", "🚒", { 200, 40, 40 } },
	RustbeltGarage = { "garage", "🔧", { 110, 110, 120 } },
	ValeFoundry = { "factory", "🏭", { 150, 90, 60 } },
	AzureCrown = { "club", "🏖", { 60, 200, 210 } },
	PixelPalace = { "arcade", "🕹", { 200, 60, 200 } },
}

-- Enterable landmark building. Returns model, bounds (invisible box), shell info.
local function building(
	parent: Instance,
	name: string,
	pos: Vector3,
	size: Vector3,
	color: Color3,
	material: Enum.Material?,
	label: string?
)
	local kind = KINDS[name]
	local info = Shell.build(
		parent,
		name,
		pos,
		size,
		color,
		material,
		{ glassFront = name == "BaylineMotors", light = true }
	)
	if kind then
		Shell.furnish(info, kind[1])
		if kind[1] == "cafe" then
			Shell.counter(info, "coffee", "Buy a coffee ($40)")
		elseif kind[1] == "shop" then
			Shell.counter(info, "treat", "Buy a treat ($60)")
		end
	end
	local m = info.model
	if label then
		local sign = Kit.part({
			Name = "Sign",
			Size = Vector3.new(math.min(size.X - 4, 40), 5, 0.6),
			CFrame = CFrame.new(pos + Vector3.new(0, math.min(size.Y, 16) + 4, -size.Z / 2 - 0.4)),
			Color = Color3.fromRGB(16, 18, 26),
			Parent = m,
		})
		Kit.sign(sign, label, {
			face = Enum.NormalId.Front,
			color = Color3.fromRGB(255, 240, 210),
			background = Color3.fromRGB(16, 18, 26),
		})
		if kind then
			landmarkLabel(
				info.bounds,
				kind[2],
				label,
				Color3.fromRGB(kind[3][1], kind[3][2], kind[3][3]),
				size.Y / 2 + 10
			)
		end
	end
	return m, info.bounds, info
end

local function screen(parent: Instance, cf: CFrame, size: Vector3, tag: string): BasePart
	local frame = Kit.part({
		Name = tag,
		Size = size,
		CFrame = cf,
		Color = Color3.fromRGB(10, 12, 18),
		Material = Enum.Material.SmoothPlastic,
		Parent = parent,
		Tags = { tag },
	})
	local label = Kit.sign(frame, "HALCYON BAY", {
		face = Enum.NormalId.Front,
		color = Color3.fromRGB(120, 230, 255),
		background = Color3.fromRGB(8, 10, 16),
		ppu = 14,
		brightness = 2,
	})
	label.Name = "Text"
	return frame
end

local function storyProp(
	parent: Instance,
	id: string,
	pos: Vector3,
	size: Vector3,
	color: Color3,
	action: string,
	object: string,
	hold: number?
)
	local p = Kit.part({
		Name = id,
		Size = size,
		CFrame = CFrame.new(pos),
		Color = color,
		Material = Enum.Material.Metal,
		Parent = parent,
		Tags = { "StoryProp" },
	})
	p:SetAttribute("PropId", id)
	Kit.prompt(p, action, object, hold or 0.6, 10)
	return p
end

-- What the building around each home entrance looks like (size X wide, Y tall, Z deep).
local HOME_STYLES = {
	ferry_loft = { size = { 34, 22, 28 }, color = { 150, 80, 60 }, material = "Brick" },
	maple_cottage = {
		size = { 30, 14, 26 },
		color = { 220, 200, 170 },
		material = "WoodPlanks",
		roof = { 120, 60, 50 },
	},
	bazaar_flat = { size = { 40, 34, 30 }, color = { 230, 190, 110 }, material = "Brick" },
	coral_bungalow = {
		size = { 30, 12, 24 },
		color = { 245, 235, 215 },
		material = "WoodPlanks",
		roof = { 200, 170, 110 },
	},
	grid_condo = { size = { 44, 120, 40 }, color = { 60, 80, 110 }, material = "Glass" },
	crest_villa = { size = { 56, 24, 40 }, color = { 240, 236, 225 }, material = "Marble", pool = true },
	sea_villa = { size = { 50, 20, 40 }, color = { 250, 250, 245 }, material = "Marble", pool = true },
}

local function door(parent: Instance, propertyIds: { string }, pos: Vector3, label: string)
	local m = Kit.model("Entrance_" .. label, parent, true)
	-- The building behind the door, styled for the kind of home (doors used to stand alone).
	local style = HOME_STYLES[propertyIds[1]]
	if style then
		local size = Vector3.new(style.size[1], style.size[2], style.size[3])
		Kit.part({
			Name = "Body",
			Size = size,
			CFrame = CFrame.new(pos + Vector3.new(0, 0.8 + size.Y / 2, size.Z / 2 + 1)),
			Color = Color3.fromRGB(style.color[1], style.color[2], style.color[3]),
			Material = (Enum.Material :: any)[style.material],
			Parent = m,
		})
		-- windows on the front, a band per floor
		local floors = math.max(1, math.floor(size.Y / 12))
		for i = 1, floors do
			Kit.part({
				Name = "Windows",
				Size = Vector3.new(size.X - 6, 3, 0.3),
				CFrame = CFrame.new(pos + Vector3.new(0, 0.8 + i * (size.Y / (floors + 1)) + 4, 0.8)),
				Color = Color3.fromRGB(150, 190, 220),
				Material = Enum.Material.Glass,
				Transparency = 0.15,
				CanCollide = false,
				Parent = m,
				Tags = { "WindowBand" },
			})
		end
		if style.roof then
			Kit.part({
				ClassName = "WedgePart",
				Name = "RoofA",
				Size = Vector3.new(size.X + 2, 8, size.Z / 2 + 1),
				CFrame = CFrame.new(pos + Vector3.new(0, 0.8 + size.Y + 4, size.Z / 4 + 0.5))
					* CFrame.Angles(0, math.pi, 0),
				Color = Color3.fromRGB(style.roof[1], style.roof[2], style.roof[3]),
				Material = Enum.Material.Slate,
				Parent = m,
			})
			Kit.part({
				ClassName = "WedgePart",
				Name = "RoofB",
				Size = Vector3.new(size.X + 2, 8, size.Z / 2 + 1),
				CFrame = CFrame.new(pos + Vector3.new(0, 0.8 + size.Y + 4, size.Z * 0.75 + 1.5)),
				Color = Color3.fromRGB(style.roof[1], style.roof[2], style.roof[3]),
				Material = Enum.Material.Slate,
				Parent = m,
			})
		end
		if style.pool then
			Kit.part({
				Name = "Pool",
				Size = Vector3.new(16, 0.6, 8),
				CFrame = CFrame.new(pos + Vector3.new(size.X / 2 + 12, 1.1, size.Z / 2)),
				Color = Color3.fromRGB(60, 190, 230),
				Material = Enum.Material.Glass,
				Transparency = 0.2,
				CanCollide = false,
				Parent = m,
			})
		end
	end
	Kit.part({
		Name = "Frame",
		Size = Vector3.new(10, 12, 2),
		CFrame = CFrame.new(pos + Vector3.new(0, 6.8, 0)),
		Color = Color3.fromRGB(230, 225, 215),
		Material = Enum.Material.Marble,
		Parent = m,
	})
	local d = Kit.part({
		Name = "Door",
		Size = Vector3.new(6, 9, 0.6),
		CFrame = CFrame.new(pos + Vector3.new(0, 5.3, -1.2)),
		Color = Color3.fromRGB(60, 45, 35),
		Material = Enum.Material.Wood,
		Parent = m,
		Tags = { "PropertyDoor" },
	})
	d:SetAttribute("Properties", table.concat(propertyIds, ","))
	Kit.prompt(d, "Enter home", label, 0, 10)
	local sign = Kit.part({
		Name = "Plaque",
		Size = Vector3.new(9, 2, 0.4),
		CFrame = CFrame.new(pos + Vector3.new(0, 13.8, -1.2)),
		Color = Color3.fromRGB(20, 22, 30),
		Parent = m,
	})
	Kit.sign(sign, label, {
		color = Color3.fromRGB(255, 220, 150),
		background = Color3.fromRGB(20, 22, 30),
		font = Enum.Font.Garamond,
	})
end

function Landmarks.build(locations: { [string]: Vector3 }, folders: { [string]: Folder }, _districts)
	local L = locations
	local function f(locId: string): Instance
		return folders[DistrictsConfig.Locations[locId].district]
	end

	--------------------------------------------------------------- SKYLINE SPIRE
	do
		local p = L.spire_lobby
		local m = Kit.model("SkylineSpire", f("spire_lobby"))
		m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- visible from anywhere: it's the city's compass
		m.LevelOfDetail = Enum.ModelLevelOfDetail.StreamingMesh
		local h = 420
		Kit.part({
			Name = "Plinth",
			Size = Vector3.new(80, 3, 80),
			CFrame = CFrame.new(p + Vector3.new(0, 1.5, 0)),
			Color = Color3.fromRGB(200, 200, 205),
			Material = Enum.Material.Marble,
			Parent = m,
		})
		local tower = Kit.part({
			Name = "Shaft",
			Size = Vector3.new(54, h, 54),
			CFrame = CFrame.new(p + Vector3.new(0, 3 + h / 2, 0)),
			Color = Color3.fromRGB(30, 38, 52),
			Material = Enum.Material.Glass,
			Reflectance = 0.25,
			Parent = m,
		})
		for i = 1, 10 do
			Kit.part({
				Name = "Ring",
				Size = Vector3.new(56, 1.2, 56),
				CFrame = tower.CFrame * CFrame.new(0, -h / 2 + i * (h / 11), 0),
				Color = Color3.fromRGB(70, 200, 230),
				Material = Enum.Material.Neon,
				CanCollide = false,
				Parent = m,
				Tags = { "SpireRing" },
			})
		end
		Kit.part({
			Name = "Roof",
			Size = Vector3.new(60, 4, 60),
			CFrame = CFrame.new(p + Vector3.new(0, 3 + h + 2, 0)),
			Color = Color3.fromRGB(40, 44, 52),
			Material = Enum.Material.Metal,
			Parent = m,
		})
		local crown = Kit.part({
			Name = "Crown",
			Shape = Enum.PartType.Ball,
			Size = Vector3.one * 18,
			CFrame = CFrame.new(p + Vector3.new(0, 3 + h + 16, 0)),
			Color = Color3.fromRGB(60, 70, 80),
			Material = Enum.Material.Glass,
			Transparency = 0.2,
			Parent = m,
			Tags = { "SpireCrown" },
		})
		Kit.light(crown, Color3.fromRGB(90, 230, 255), 60, 0)
		L.spire_roof = p + Vector3.new(0, 3 + h + 4, 0)
		-- Lobby doors and elevators
		Kit.part({
			Name = "Lobby",
			Size = Vector3.new(24, 14, 1),
			CFrame = CFrame.new(p + Vector3.new(0, 10, -27.6)),
			Color = Color3.fromRGB(190, 220, 240),
			Material = Enum.Material.Glass,
			Transparency = 0.4,
			Parent = m,
		})
		local elevator = Kit.part({
			Name = "Elevator",
			Size = Vector3.new(8, 12, 1),
			CFrame = CFrame.new(p + Vector3.new(16, 9, -28)),
			Color = Color3.fromRGB(200, 170, 90),
			Material = Enum.Material.Foil,
			Parent = m,
			Tags = { "SpireElevator" },
		})
		Kit.prompt(elevator, "Ride elevator", "Skyline Spire", 0.4, 10)
		local penthouse = Kit.part({
			Name = "PenthouseLift",
			Size = Vector3.new(8, 12, 1),
			CFrame = CFrame.new(p + Vector3.new(-16, 9, -28)),
			Color = Color3.fromRGB(240, 240, 250),
			Material = Enum.Material.Foil,
			Parent = m,
			Tags = { "PropertyDoor" },
		})
		penthouse:SetAttribute("Properties", "spire_penthouse")
		Kit.prompt(penthouse, "Private elevator", "Skyline Penthouse", 0, 10)
		storyProp(
			m,
			"clue_spire_plaque",
			p + Vector3.new(0, 5, -41),
			Vector3.new(8, 5, 1),
			Color3.fromRGB(170, 140, 80),
			"Read plaque",
			"Spire dedication"
		)
		screen(m, CFrame.new(p + Vector3.new(0, 60, -27.8)), Vector3.new(44, 24, 0.8), "NewsScreen")
		-- Rooftop exit back down
		local down = Kit.part({
			Name = "RoofElevator",
			Size = Vector3.new(8, 10, 8),
			CFrame = CFrame.new(L.spire_roof + Vector3.new(20, 5, 20)),
			Color = Color3.fromRGB(200, 170, 90),
			Material = Enum.Material.Foil,
			Parent = m,
			Tags = { "SpireElevatorDown" },
		})
		Kit.prompt(down, "Ride down", "Lobby", 0.4, 10)
	end

	--------------------------------------------------------------- PORT LUMEN
	do
		local p = L.ferry_dock
		local m, body = building(
			f("ferry_dock"),
			"FerryTerminal",
			p,
			Vector3.new(70, 22, 40),
			Color3.fromRGB(220, 220, 215),
			Enum.Material.Concrete,
			"FERRY TERMINAL"
		)
		local spawn = Instance.new("SpawnLocation")
		spawn.Name = "ArrivalSpawn"
		spawn.Anchored = true
		spawn.Size = Vector3.new(16, 1, 16)
		spawn.CFrame = CFrame.new(p + Vector3.new(0, 1, -34))
		spawn.Transparency = 1
		spawn.CanCollide = false
		spawn.Duration = 0
		spawn.Parent = m
		screen(m, body.CFrame * CFrame.new(0, 4, -20.6), Vector3.new(30, 12, 0.6), "NewsScreen")
		-- The Last Ferry, moored
		local ferry = Kit.model("Ferry", m, true)
		Kit.part({
			Name = "Hull",
			Size = Vector3.new(30, 10, 80),
			CFrame = CFrame.new(p + Vector3.new(-80, 2, 0)),
			Color = Color3.fromRGB(240, 240, 240),
			Material = Enum.Material.Metal,
			Parent = ferry,
		})
		Kit.part({
			Name = "Stripe",
			Size = Vector3.new(30.4, 2, 80.4),
			CFrame = CFrame.new(p + Vector3.new(-80, 4, 0)),
			Color = Color3.fromRGB(180, 50, 50),
			Parent = ferry,
		})
		Kit.part({
			Name = "Cabin",
			Size = Vector3.new(22, 10, 40),
			CFrame = CFrame.new(p + Vector3.new(-80, 12, 4)),
			Color = Color3.fromRGB(230, 230, 235),
			Parent = ferry,
		})
		Kit.part({
			Name = "Gangway",
			Size = Vector3.new(30, 1, 8),
			CFrame = CFrame.new(p + Vector3.new(-50, 1, 0)),
			Color = Color3.fromRGB(120, 120, 125),
			Material = Enum.Material.DiamondPlate,
			Parent = ferry,
		})
	end
	building(
		f("dock_office"),
		"DockOffice",
		L.dock_office,
		Vector3.new(30, 14, 24),
		Color3.fromRGB(60, 90, 120),
		Enum.Material.WoodPlanks,
		"DOCK OFFICE"
	)
	do
		local p = L.marina
		local m = Kit.model("Marina", f("marina"), true)
		for i = -2, 2 do
			Kit.part({
				Name = "Jetty",
				Size = Vector3.new(8, 1, 70),
				CFrame = CFrame.new(p + Vector3.new(-120 + i * 26, 0.5, 0)),
				Color = Color3.fromRGB(140, 110, 80),
				Material = Enum.Material.WoodPlanks,
				Parent = m,
			})
		end
		local pad = Kit.part({
			Name = "BoatPad",
			Size = Vector3.new(12, 0.2, 12),
			CFrame = CFrame.new(p + Vector3.new(-170, -1, 0)),
			Transparency = 1,
			CanCollide = false,
			Parent = m,
			Tags = { "BoatSpawn" },
		})
		pad:SetAttribute("Marina", "port")
		building(
			m,
			"MarinaClub",
			p,
			Vector3.new(36, 14, 26),
			Color3.fromRGB(240, 240, 235),
			Enum.Material.WoodPlanks,
			"LUMEN MARINA"
		)
	end
	do
		local p = L.airstrip
		local m = Kit.model("Airstrip", f("airstrip"), true)
		Kit.part({
			Name = "Runway",
			Size = Vector3.new(40, 0.4, 300),
			CFrame = CFrame.new(p + Vector3.new(0, 0.3, 0)),
			Color = Color3.fromRGB(50, 52, 56),
			Material = Enum.Material.Asphalt,
			Parent = m,
		})
		local tower = Kit.part({
			Name = "ControlTower",
			Size = Vector3.new(10, 28, 10),
			CFrame = CFrame.new(p + Vector3.new(60, 14, -120)),
			Color = Color3.fromRGB(200, 200, 200),
			Parent = m,
		})
		Kit.part({
			Name = "Cab",
			Size = Vector3.new(14, 6, 14),
			CFrame = tower.CFrame * CFrame.new(0, 17, 0),
			Color = Color3.fromRGB(100, 160, 200),
			Material = Enum.Material.Glass,
			Parent = m,
		})
	end

	--------------------------------------------------------------- THE GRID
	do
		local m, body = building(
			f("wire_newsroom"),
			"HalcyonWire",
			L.wire_newsroom,
			Vector3.new(50, 60, 44),
			Color3.fromRGB(200, 60, 80),
			Enum.Material.Brick,
			"HALCYON WIRE"
		)
		screen(m, body.CFrame * CFrame.new(0, 6, -22.6), Vector3.new(40, 20, 0.6), "NewsScreen")
	end
	do
		local m = building(
			f("city_hall"),
			"CityHall",
			L.city_hall,
			Vector3.new(70, 30, 50),
			Color3.fromRGB(235, 230, 215),
			Enum.Material.Marble,
			"CITY HALL"
		)
		for i = -3, 3 do
			if i == 0 then
				continue -- keep the doorway clear
			end
			Kit.part({
				Name = "Column",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(28, 3, 3),
				CFrame = CFrame.new(L.city_hall + Vector3.new(i * 9, 14.8, -27))
					* CFrame.Angles(0, 0, math.rad(90)),
				Color = Color3.fromRGB(245, 242, 235),
				Material = Enum.Material.Marble,
				Parent = m,
			})
		end
		storyProp(
			m,
			"clue_cityhall_archive",
			L.city_hall + Vector3.new(30, 3, -30),
			Vector3.new(4, 5, 3),
			Color3.fromRGB(90, 70, 50),
			"Search archive",
			"Old city records",
			1.2
		)
		local board = Kit.part({
			Name = "Leaderboard",
			Size = Vector3.new(26, 18, 1),
			CFrame = CFrame.new(L.city_hall + Vector3.new(-50, 10, -20)) * CFrame.Angles(0, math.rad(20), 0),
			Color = Color3.fromRGB(14, 16, 24),
			Parent = m,
			Tags = { "LeaderboardBoard" },
		})
		Kit.sign(
			board,
			"TOP EARNERS",
			{ color = Color3.fromRGB(255, 210, 90), background = Color3.fromRGB(14, 16, 24), ppu = 12 }
		).Name =
			"Text"
	end
	for i, offset in { Vector3.new(-60, 0, 60), Vector3.new(60, 0, -60) } do
		local frame = screen(
			f("spire_lobby"),
			CFrame.new(L.spire_lobby + offset + Vector3.new(0, 30, 0))
				* CFrame.Angles(0, math.rad(45 + i * 90), 0),
			Vector3.new(30, 16, 0.8),
			"AdBoard"
		)
		frame.Name = "AdBoard"
	end

	--------------------------------------------------------------- BAZAAR MILE
	building(
		f("courier_hub"),
		"SwiftBoxHub",
		L.courier_hub,
		Vector3.new(60, 18, 44),
		Color3.fromRGB(255, 140, 30),
		Enum.Material.Metal,
		"SWIFTBOX COURIERS"
	)
	do
		local m = building(
			f("dealership"),
			"BaylineMotors",
			L.dealership,
			Vector3.new(70, 16, 50),
			Color3.fromRGB(230, 235, 240),
			Enum.Material.Glass,
			"BAYLINE MOTORS"
		)
		local kiosk = Kit.part({
			Name = "Kiosk",
			Size = Vector3.new(4, 5, 3),
			CFrame = CFrame.new(L.dealership + Vector3.new(0, 3.3, -32)),
			Color = Color3.fromRGB(30, 34, 44),
			Parent = m,
			Tags = { "DealershipKiosk" },
		})
		Kit.prompt(kiosk, "Browse cars", "Bayline Motors", 0, 10)
		for i = -1, 1 do
			local turntable = Kit.part({
				Name = "Turntable",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(1, 18, 18),
				CFrame = CFrame.new(L.dealership + Vector3.new(i * 22, 1.3, -44))
					* CFrame.Angles(0, 0, math.rad(90)),
				Color = Color3.fromRGB(200, 200, 210),
				Material = Enum.Material.Metal,
				Parent = m,
				Tags = { "Spinner", "ShowroomPad" },
			})
			turntable:SetAttribute("Slot", i + 2)
		end
	end
	building(
		f("outfitter"),
		"Threadline",
		L.outfitter,
		Vector3.new(50, 18, 40),
		Color3.fromRGB(120, 170, 150),
		Enum.Material.Brick,
		"THREADLINE OUTFITTERS"
	)
	screen(
		f("outfitter"),
		CFrame.new(L.outfitter + Vector3.new(0, 36, 0)) * CFrame.Angles(0, math.rad(180), 0),
		Vector3.new(30, 14, 0.8),
		"AdBoard"
	)

	--------------------------------------------------------------- MAPLE ROW
	do
		local m = building(
			f("maple_cafe"),
			"PorchlightCafe",
			L.maple_cafe,
			Vector3.new(40, 14, 32),
			Color3.fromRGB(240, 180, 80),
			Enum.Material.WoodPlanks,
			"THE PORCHLIGHT CAFÉ"
		)
		for i, station in { "Espresso", "Milk", "Syrup", "Ice", "Cup" } do
			local s = Kit.part({
				Name = station,
				Size = Vector3.new(4, 4, 3),
				CFrame = CFrame.new(L.maple_cafe + Vector3.new(-14 + i * 4.5, 3.3, 4)), -- inside, behind the tables
				Color = Color3.fromRGB(80 + i * 25, 60, 50),
				Material = Enum.Material.Metal,
				Parent = m,
				Tags = { "JobStation" },
			})
			s:SetAttribute("Station", station)
			s:SetAttribute("Job", "barista")
			Kit.prompt(s, station, "Café station", 0, 8)
		end
	end
	do
		local m = Kit.model("MapleCommons", f("maple_park"), true)
		Kit.part({
			Name = "Lawn",
			Size = Vector3.new(84, 0.4, 84),
			CFrame = CFrame.new(L.maple_park + Vector3.new(0, 1, 0)),
			Color = Color3.fromRGB(90, 150, 80),
			Material = Enum.Material.Grass,
			Parent = m,
		})
		local tower = Kit.part({
			Name = "WaterTower",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(14, 16, 16),
			CFrame = CFrame.new(L.maple_park + Vector3.new(26, 26, 26)),
			Color = Color3.fromRGB(180, 200, 210),
			Material = Enum.Material.Metal,
			Parent = m,
		})
		Kit.part({
			Name = "Legs",
			Size = Vector3.new(2, 20, 2),
			CFrame = tower.CFrame * CFrame.new(0, -12, 0),
			Color = Color3.fromRGB(120, 120, 125),
			Parent = m,
		})
		Kit.part({
			Name = "Bandstand",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(2, 30, 30),
			CFrame = CFrame.new(L.maple_park + Vector3.new(-14, 2, -10)) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(240, 235, 225),
			Material = Enum.Material.WoodPlanks,
			Parent = m,
		})
	end
	do
		local m = building(
			f("hospital"),
			"BaysideHospital",
			L.hospital,
			Vector3.new(66, 40, 48),
			Color3.fromRGB(240, 245, 250),
			Enum.Material.Concrete,
			"BAYSIDE HOSPITAL"
		)
		Kit.part({
			Name = "Cross",
			Size = Vector3.new(10, 3, 0.5),
			CFrame = CFrame.new(L.hospital + Vector3.new(0, 34, -24.4)),
			Color = Color3.fromRGB(220, 40, 40),
			Material = Enum.Material.Neon,
			Parent = m,
		})
		Kit.part({
			Name = "Cross2",
			Size = Vector3.new(3, 10, 0.5),
			CFrame = CFrame.new(L.hospital + Vector3.new(0, 34, -24.4)),
			Color = Color3.fromRGB(220, 40, 40),
			Material = Enum.Material.Neon,
			Parent = m,
		})
	end

	--------------------------------------------------------------- CRESTVIEW
	do
		local p = L.ashgrove_gate
		local m = Kit.model("AshgroveEstate", f("ashgrove_gate"), true)
		for i = -1, 1, 2 do
			local pillar = Kit.part({
				Name = "GatePillar",
				Size = Vector3.new(5, 18, 5),
				CFrame = CFrame.new(p + Vector3.new(i * 14, 9.8, -40)),
				Color = Color3.fromRGB(230, 225, 210),
				Material = Enum.Material.Marble,
				Parent = m,
			})
			Kit.part({
				Name = "Lion",
				Size = Vector3.new(4, 4, 6),
				CFrame = pillar.CFrame * CFrame.new(0, 11, 0),
				Color = Color3.fromRGB(200, 170, 90),
				Material = Enum.Material.Foil,
				Parent = m,
			})
		end
		Kit.part({
			Name = "Gate",
			Size = Vector3.new(23, 14, 0.6),
			CFrame = CFrame.new(p + Vector3.new(0, 7.8, -40)),
			Color = Color3.fromRGB(30, 30, 34),
			Material = Enum.Material.Metal,
			Transparency = 0.2,
			Parent = m,
		})
		local house = Kit.part({
			Name = "Manor",
			Size = Vector3.new(90, 34, 50),
			CFrame = CFrame.new(p + Vector3.new(0, 17.8, 20)),
			Color = Color3.fromRGB(240, 236, 225),
			Material = Enum.Material.Marble,
			Parent = m,
		})
		Kit.part({
			Name = "ManorRoof",
			Size = Vector3.new(94, 3, 54),
			CFrame = house.CFrame * CFrame.new(0, 18.5, 0),
			Color = Color3.fromRGB(50, 56, 64),
			Material = Enum.Material.Slate,
			Parent = m,
		})
		local entry = Kit.part({
			Name = "EstateDoor",
			Size = Vector3.new(10, 14, 0.6),
			CFrame = CFrame.new(p + Vector3.new(0, 7.8, -5.4)),
			Color = Color3.fromRGB(70, 50, 35),
			Material = Enum.Material.Wood,
			Parent = m,
			Tags = { "PropertyDoor" },
		})
		entry:SetAttribute("Properties", "ashgrove_estate")
		Kit.prompt(entry, "Enter estate", "The Ashgrove Estate", 0, 10)
	end
	do
		local m = Kit.model("CrestLookout", f("crest_lookout"), true)
		Kit.part({
			Name = "Platform",
			Size = Vector3.new(30, 1, 30),
			CFrame = CFrame.new(L.crest_lookout + Vector3.new(0, 1.3, 0)),
			Color = Color3.fromRGB(180, 170, 150),
			Material = Enum.Material.Cobblestone,
			Parent = m,
		})
		local scope = Kit.part({
			Name = "Telescope",
			Size = Vector3.new(1.5, 1.5, 5),
			CFrame = CFrame.new(L.crest_lookout + Vector3.new(0, 5, -8)) * CFrame.Angles(math.rad(15), 0, 0),
			Color = Color3.fromRGB(200, 170, 90),
			Material = Enum.Material.Foil,
			Parent = m,
			Tags = { "Telescope" },
		})
		Kit.prompt(scope, "Look through", "Telescope", 0, 8)
	end

	--------------------------------------------------------------- IRONWORKS
	do
		local m = building(
			f("fire_hq"),
			"Station9",
			L.fire_hq,
			Vector3.new(56, 22, 44),
			Color3.fromRGB(170, 40, 35),
			Enum.Material.Brick,
			"STATION 9"
		)
		Kit.part({
			Name = "Bell",
			Shape = Enum.PartType.Ball,
			Size = Vector3.one * 3,
			CFrame = CFrame.new(L.fire_hq + Vector3.new(20, 26, -23)),
			Color = Color3.fromRGB(200, 170, 70),
			Material = Enum.Material.Foil,
			Parent = m,
		})
	end
	do
		local m = building(
			f("mechanic_bay"),
			"RustbeltGarage",
			L.mechanic_bay,
			Vector3.new(56, 18, 44),
			Color3.fromRGB(80, 80, 88),
			Enum.Material.CorrodedMetal,
			"RUSTBELT GARAGE"
		)
		local bay = Kit.part({
			Name = "PaintBooth",
			Size = Vector3.new(16, 0.4, 16),
			CFrame = CFrame.new(L.mechanic_bay + Vector3.new(0, 1, -36)),
			Color = Color3.fromRGB(240, 200, 60),
			Material = Enum.Material.Neon,
			Transparency = 0.5,
			Parent = m,
			Tags = { "PaintBooth" },
		})
		Kit.prompt(bay, "Paint & plates", "Rustbelt Garage", 0, 14)
	end
	do
		local p = L.foundry
		local m = building(
			f("foundry"),
			"ValeFoundry",
			p,
			Vector3.new(80, 34, 56),
			Color3.fromRGB(120, 70, 55),
			Enum.Material.Brick,
			"VALE FOUNDRY"
		)
		Kit.part({
			Name = "Chimney",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(90, 10, 10),
			CFrame = CFrame.new(p + Vector3.new(30, 45, 20)) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(110, 60, 50),
			Material = Enum.Material.Brick,
			Parent = m,
		})
		local hatchPos = L.undercity_gate
		storyProp(
			m,
			"undercity_hatch",
			hatchPos + Vector3.new(0, 1.2, 0),
			Vector3.new(8, 0.6, 8),
			Color3.fromRGB(70, 80, 70),
			"Open hatch",
			"Sealed Maintenance Hatch",
			1.5
		)
	end

	--------------------------------------------------------------- UNDERCITY
	do
		local p = L.ledger_vault
		local m = Kit.model("LumenVault", f("ledger_vault"))
		Kit.part({
			Name = "VaultDoor",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(2, 26, 26),
			CFrame = CFrame.new(p + Vector3.new(0, 14, 100)) * CFrame.Angles(0, math.rad(90), 0),
			Color = Color3.fromRGB(150, 140, 110),
			Material = Enum.Material.DiamondPlate,
			Parent = m,
		})
		storyProp(
			m,
			"ledger_book",
			p + Vector3.new(0, 3, 70),
			Vector3.new(3, 0.6, 2),
			Color3.fromRGB(110, 40, 30),
			"Read the Ledger",
			"The Lumen Ledger",
			2
		)
		Kit.part({
			Name = "Lectern",
			Size = Vector3.new(4, 2.6, 3),
			CFrame = CFrame.new(p + Vector3.new(0, 1.3, 70)),
			Color = Color3.fromRGB(70, 50, 35),
			Material = Enum.Material.Wood,
			Parent = m,
		})
		local exit = Kit.part({
			Name = "Ladder",
			Size = Vector3.new(4, 30, 1),
			CFrame = CFrame.new(p + Vector3.new(-100, 15, 0)),
			Color = Color3.fromRGB(90, 90, 95),
			Material = Enum.Material.Metal,
			Parent = m,
			Tags = { "UndercityExit" },
		})
		Kit.prompt(exit, "Climb up", "To Ironworks", 0.5, 10)
		L.undercity_arrival = p + Vector3.new(-80, 2, 0)

		-- The Deep Archive (Chapter 6): shelves of records and a terminal that still hums.
		local a = L.deep_archive
		local archive = Kit.model("DeepArchive", f("deep_archive"))
		for i = -2, 2 do
			Kit.part({
				Name = "Shelf",
				Size = Vector3.new(2, 14, 18),
				CFrame = CFrame.new(a + Vector3.new(i * 7, 7, 14)),
				Color = Color3.fromRGB(70, 55, 40),
				Material = Enum.Material.WoodPlanks,
				Parent = archive,
			})
		end
		local terminal = storyProp(
			archive,
			"archive_terminal",
			a + Vector3.new(0, 3, -6),
			Vector3.new(5, 4, 2),
			Color3.fromRGB(40, 60, 70),
			"Wake terminal",
			"Archive terminal",
			2
		)
		Kit.light(terminal, Color3.fromRGB(90, 230, 255), 24, 1.5)
		Kit.part({
			Name = "Desk",
			Size = Vector3.new(6, 2.6, 3),
			CFrame = CFrame.new(a + Vector3.new(12, 1.3, -6)),
			Color = Color3.fromRGB(80, 60, 45),
			Material = Enum.Material.Wood,
			Parent = archive,
		})
		storyProp(
			archive,
			"second_ledger",
			a + Vector3.new(12, 2.9, -6),
			Vector3.new(2.4, 0.5, 1.8),
			Color3.fromRGB(30, 60, 110),
			"Read",
			"The Second Ledger",
			1.5
		)
	end

	--------------------------------------------------------------- CORAL COAST
	do
		local m, body = building(
			f("resort"),
			"AzureCrown",
			L.resort,
			Vector3.new(90, 46, 50),
			Color3.fromRGB(250, 245, 235),
			Enum.Material.Concrete,
			"AZURE CROWN RESORT"
		)
		Kit.part({
			Name = "CrownLights",
			Size = Vector3.new(92, 2, 52),
			CFrame = body.CFrame * CFrame.new(0, 24, 0),
			Color = Color3.fromRGB(255, 200, 120),
			Material = Enum.Material.Neon,
			CanCollide = false,
			Parent = m,
			Tags = { "NightLight" },
		})
	end
	do
		local m = Kit.model("Boardwalk", f("boardwalk"), true)
		for i = 0, 3 do
			local stall = Kit.part({
				Name = "Stall",
				Size = Vector3.new(12, 9, 10),
				CFrame = CFrame.new(L.boardwalk + Vector3.new(-40 + i * 26, 4.5, 0)),
				Color = Color3.fromRGB(255, 160 - i * 20, 120 + i * 20),
				Material = Enum.Material.WoodPlanks,
				Parent = m,
			})
			Kit.sign(
				stall,
				({ "ICE CREAM", "TACOS", "SURF RENTAL", "LEMONADE" })[i + 1],
				{ face = Enum.NormalId.Front, color = Color3.new(1, 1, 1), font = Enum.Font.FredokaOne }
			)
		end
		local pad = Kit.part({
			Name = "BoatPad",
			Size = Vector3.new(12, 0.2, 12),
			CFrame = CFrame.new(L.boardwalk + Vector3.new(0, -1, 200)),
			Transparency = 1,
			CanCollide = false,
			Parent = m,
			Tags = { "BoatSpawn" },
		})
		pad:SetAttribute("Marina", "coral")
	end

	--------------------------------------------------------------- NEON PIER
	do
		local p = L.arcade
		local m, body = building(
			f("arcade"),
			"PixelPalace",
			p + Vector3.new(0, 2, 0),
			Vector3.new(50, 20, 40),
			Color3.fromRGB(40, 20, 60),
			Enum.Material.SmoothPlastic,
			"PIXEL PALACE"
		)
		Kit.part({
			Name = "NeonTrim",
			Size = Vector3.new(51, 1, 41),
			CFrame = body.CFrame * CFrame.new(0, 10, 0),
			Color = Color3.fromRGB(255, 60, 160),
			Material = Enum.Material.Neon,
			CanCollide = false,
			Parent = m,
			Tags = { "NightLight" },
		})
		storyProp(
			m,
			"clue_arcade_poster",
			p + Vector3.new(-18, 9, -21),
			Vector3.new(6, 8, 0.4),
			Color3.fromRGB(200, 180, 140),
			"Examine poster",
			"Faded poster"
		)
		storyProp(
			m,
			"arcade_cabinet",
			p + Vector3.new(15, 6.8, 8), -- inside the arcade
			Vector3.new(4, 7, 3),
			Color3.fromRGB(60, 220, 255),
			"Play Foundry Run",
			"Arcade cabinet",
			3
		)
	end
	do
		local p = L.ferris + Vector3.new(0, 2, 0)
		local m = Kit.model("HaloWheel", f("ferris"))
		m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		Kit.part({
			Name = "Support",
			Size = Vector3.new(4, 70, 4),
			CFrame = CFrame.new(p + Vector3.new(0, 35, 8)),
			Color = Color3.fromRGB(220, 220, 230),
			Material = Enum.Material.Metal,
			Parent = m,
		})
		local hub = Kit.part({
			Name = "Hub",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(4, 8, 8),
			CFrame = CFrame.new(p + Vector3.new(0, 70, 0)) * CFrame.Angles(0, math.rad(90), 0),
			Color = Color3.fromRGB(255, 255, 255),
			Parent = m,
			Tags = { "Spinner" },
		})
		hub:SetAttribute("SpinAxis", "Z")
		hub:SetAttribute("SpinSpeed", 0.15)
		for i = 0, 11 do
			local a = i * math.pi * 2 / 12
			Kit.part({
				Name = "Car",
				Size = Vector3.new(6, 6, 6),
				CFrame = CFrame.new(p + Vector3.new(math.cos(a) * 56, 70 + math.sin(a) * 56, 0)),
				Color = Color3.fromHSV(i / 12, 0.7, 1),
				Material = Enum.Material.Neon,
				CanCollide = false,
				Parent = hub,
				Tags = { "NightLight" },
			})
		end
	end
	do
		-- Velvet Lounge: a real hollow room. Entry is through the VipDoor prompt (VIP or
		-- Insider perk, checked on the server); the walls are closed so nobody walks in.
		local p = L.vip_lounge + Vector3.new(0, 2, 0)
		local m = Kit.model("VelvetLounge", f("vip_lounge"), true)
		local w, l, h = 40, 32, 16
		local wall = Color3.fromRGB(70, 20, 40)
		Kit.part({
			Name = "Floor",
			Size = Vector3.new(w, 1, l),
			CFrame = CFrame.new(p + Vector3.new(0, 0.5, 0)),
			Color = Color3.fromRGB(25, 12, 20),
			Material = Enum.Material.Marble,
			Parent = m,
		})
		Kit.part({
			Name = "Roof",
			Size = Vector3.new(w, 1, l),
			CFrame = CFrame.new(p + Vector3.new(0, h, 0)),
			Color = wall,
			Material = Enum.Material.Fabric,
			Parent = m,
		})
		for _, side in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local size = if side[1] ~= 0 then Vector3.new(1, h, l) else Vector3.new(w, h, 1)
			Kit.part({
				Name = "Wall",
				Size = size,
				CFrame = CFrame.new(p + Vector3.new(side[1] * w / 2, h / 2, side[2] * l / 2)),
				Color = wall,
				Material = Enum.Material.Fabric,
				Parent = m,
			})
		end
		local sign = Kit.part({
			Name = "Sign",
			Size = Vector3.new(26, 4, 0.6),
			CFrame = CFrame.new(p + Vector3.new(0, h + 2.5, -l / 2 - 0.4)),
			Color = Color3.fromRGB(16, 18, 26),
			Parent = m,
		})
		Kit.sign(sign, "VELVET LOUNGE", {
			face = Enum.NormalId.Front,
			color = Color3.fromRGB(255, 200, 120),
			background = Color3.fromRGB(16, 18, 26),
		})
		local bar = Kit.part({
			Name = "Bar",
			Size = Vector3.new(20, 4, 3),
			CFrame = CFrame.new(p + Vector3.new(0, 2.5, l / 2 - 4)),
			Color = Color3.fromRGB(200, 160, 60),
			Material = Enum.Material.Foil,
			Parent = m,
		})
		Kit.light(bar, Color3.fromRGB(255, 120, 180), 26, 1.2)
		Kit.part({
			Name = "NeonStrip",
			Size = Vector3.new(w - 2, 0.4, 0.4),
			CFrame = CFrame.new(p + Vector3.new(0, h - 1.5, l / 2 - 1)),
			Color = Color3.fromRGB(255, 60, 160),
			Material = Enum.Material.Neon,
			CanCollide = false,
			Parent = m,
			Tags = { "NightLight" },
		})
		for i = -1, 1, 2 do
			local sofa = Kit.part({
				Name = "Sofa",
				Size = Vector3.new(4, 2.4, 12),
				CFrame = CFrame.new(p + Vector3.new(i * (w / 2 - 4), 1.7, 0)),
				Color = Color3.fromRGB(120, 20, 60),
				Material = Enum.Material.Fabric,
				Parent = m,
			})
			local seat = Instance.new("Seat")
			seat.Size = Vector3.new(3, 1, 10)
			seat.CFrame = sofa.CFrame * CFrame.new(0, 1.4, 0)
			seat.Anchored = true
			seat.Transparency = 1
			seat.Parent = m
		end
		local vipDoor = Kit.part({
			Name = "VipDoor",
			Size = Vector3.new(6, 10, 0.6),
			CFrame = CFrame.new(p + Vector3.new(0, 5.8, -l / 2 - 0.4)),
			Color = Color3.fromRGB(200, 160, 60),
			Material = Enum.Material.Foil,
			Parent = m,
			Tags = { "VipDoor" },
		})
		Kit.prompt(vipDoor, "Enter", "Velvet Lounge (VIP & Insider)", 0, 10)
		local exit = Kit.part({
			Name = "VipExit",
			Size = Vector3.new(6, 10, 0.6),
			CFrame = CFrame.new(p + Vector3.new(0, 5.8, -l / 2 + 0.9)),
			Color = Color3.fromRGB(80, 50, 40),
			Material = Enum.Material.Wood,
			Parent = m,
			Tags = { "VipExit" },
		})
		Kit.prompt(exit, "Leave", "Neon Pier", 0, 10)
		L.vip_inside = p + Vector3.new(0, 2, 0)
		L.vip_outside = p + Vector3.new(0, 1, -l / 2 - 10)
	end
	do
		local p = L.stage + Vector3.new(0, 2, 0)
		local m = Kit.model("TidelineStage", f("stage"), true)
		Kit.part({
			Name = "Stage",
			Size = Vector3.new(50, 4, 26),
			CFrame = CFrame.new(p + Vector3.new(0, 2, 0)),
			Color = Color3.fromRGB(30, 30, 36),
			Parent = m,
			Tags = { "DanceFloor" },
		})
		Kit.part({
			Name = "Truss",
			Size = Vector3.new(54, 2, 2),
			CFrame = CFrame.new(p + Vector3.new(0, 22, 12)),
			Color = Color3.fromRGB(80, 80, 90),
			Material = Enum.Material.Metal,
			Parent = m,
		})
		for i = -2, 2 do
			local spot = Kit.part({
				Name = "Spot",
				Size = Vector3.new(2, 2, 2),
				CFrame = CFrame.new(p + Vector3.new(i * 10, 21, 12)),
				Color = Color3.fromHSV((i + 2) / 5, 0.8, 1),
				Material = Enum.Material.Neon,
				Parent = m,
				Tags = { "NightLight" },
			})
			Kit.light(spot, spot.Color, 30, 0, "SpotLight").Name = "StageLight"
		end
		screen(
			m,
			CFrame.new(p + Vector3.new(0, 18, 14)) * CFrame.Angles(0, math.rad(180), 0),
			Vector3.new(36, 14, 0.6),
			"NewsScreen"
		)
	end

	--------------------------------------------------------------- PROPERTY ENTRANCES
	door(f("door_ferry_loft"), { "ferry_loft" }, L.door_ferry_loft, "Ferry Loft")
	door(f("door_maple_cottage"), { "maple_cottage" }, L.door_maple_cottage, "Maple Row Cottages")
	door(f("door_bazaar_flat"), { "bazaar_flat" }, L.door_bazaar_flat, "Skylight Flats")
	door(f("door_coral_bungalow"), { "coral_bungalow" }, L.door_coral_bungalow, "Beach Bungalows")
	door(f("door_grid_condo"), { "grid_condo" }, L.door_grid_condo, "Glass Condos")
	door(f("door_crest_villa"), { "crest_villa" }, L.door_crest_villa, "Crestview Villas")
	door(f("door_sea_villa"), { "sea_villa" }, L.door_sea_villa, "Seaside Villa")

	--------------------------------------------------------------- FREE CAR STANDS
	-- A parked City Rental + sign + prompt. Anyone can take a free car here.
	local rentalDef
	for _, v in VehiclesConfig.List do
		if v.id == "rental_hatch" then
			rentalDef = v
		end
	end
	for _, spot in
		{
			{ "ferry_dock", Vector3.new(26, 0, -40) },
			{ "courier_hub", Vector3.new(24, 0, -38) },
			{ "city_hall", Vector3.new(30, 0, -40) },
			{ "maple_cafe", Vector3.new(22, 0, -38) },
			{ "fire_hq", Vector3.new(26, 0, -38) },
			{ "wire_newsroom", Vector3.new(26, 0, -38) },
			{ "boardwalk", Vector3.new(40, 0, 20) },
			{ "hospital", Vector3.new(30, 0, -40) },
		}
	do
		local at = L[spot[1]]
		if at then
			local base = at + spot[2]
			local stand = Kit.model("FreeCarStand", f(spot[1]), true)
			Kit.part({
				Name = "RentalPad",
				Size = Vector3.new(16, 0.3, 22),
				CFrame = CFrame.new(base + Vector3.new(0, 0.95, 0)),
				Color = Color3.fromRGB(70, 200, 120),
				Material = Enum.Material.SmoothPlastic,
				Transparency = 0.2,
				Parent = stand,
			})
			local post = Kit.part({
				Name = "RentalSign",
				Size = Vector3.new(10, 4, 0.6),
				CFrame = CFrame.new(base + Vector3.new(-11, 6, 0)) * CFrame.Angles(0, math.rad(90), 0),
				Color = Color3.fromRGB(20, 60, 40),
				Parent = stand,
				Tags = { "RentalStand" },
			})
			Kit.sign(
				post,
				"FREE CAR",
				{
					face = Enum.NormalId.Front,
					color = Color3.fromRGB(255, 255, 255),
					background = Color3.fromRGB(40, 170, 100),
				}
			)
			Kit.sign(
				post,
				"FREE CAR",
				{
					face = Enum.NormalId.Back,
					color = Color3.fromRGB(255, 255, 255),
					background = Color3.fromRGB(40, 170, 100),
				}
			)
			Kit.part({
				Name = "Pole",
				Size = Vector3.new(0.6, 4, 0.6),
				CFrame = CFrame.new(base + Vector3.new(-11, 2, 0)),
				Color = Color3.fromRGB(60, 60, 66),
				Material = Enum.Material.Metal,
				Parent = stand,
			})
			post:SetAttribute("SpawnX", base.X)
			post:SetAttribute("SpawnY", base.Y + 4)
			post:SetAttribute("SpawnZ", base.Z)
			Kit.prompt(post, "Get a free car", "City Rental", 0, 16)
			-- show-car so the stand reads as "cars here"
			if rentalDef then
				local car = VehicleFactory.build(
					rentalDef,
					{
						cframe = CFrame.new(base + Vector3.new(4, 3.4, 0)),
						ownerId = 0,
						wheelDirection = 1,
						plate = "RENT ME",
					}
				)
				for _, part in car:GetDescendants() do
					if part:IsA("BasePart") then
						part.Anchored = true
					elseif part:IsA("Seat") or part:IsA("VehicleSeat") or part:IsA("Constraint") then
						part:Destroy()
					end
				end
				car:RemoveTag("PlayerVehicle")
				car.Name = "ShowCar"
				car.Parent = stand
			end
			local anchor = Kit.part({
				Name = "LabelAnchor",
				Size = Vector3.one,
				CFrame = CFrame.new(base + Vector3.new(0, 2, 0)),
				Transparency = 1,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				Parent = stand,
			})
			landmarkLabel(anchor, "🚗", "FREE CAR", Color3.fromRGB(40, 170, 100), 12)
		end
	end

	--------------------------------------------------------------- OUTDOOR LANDMARK LABELS
	-- Buildings label themselves; these are the open-air landmarks and the home entrances.
	local outdoor = {
		{ "spire_lobby", "🗼", "Skyline Spire", { 90, 230, 255 }, 440 },
		{ "ashgrove_gate", "🏰", "Ashgrove Estate", { 200, 170, 90 }, 50 },
		{ "crest_lookout", "🔭", "Crest Lookout", { 120, 160, 120 }, 18 },
		{ "airstrip", "✈", "Old Airstrip", { 120, 130, 140 }, 40 },
		{ "boardwalk", "🍦", "Coral Boardwalk", { 255, 160, 120 }, 22 },
		{ "ferris", "🎡", "Halo Wheel", { 255, 60, 160 }, 140 },
		{ "vip_lounge", "🍸", "Velvet Lounge", { 160, 40, 90 }, 30 },
		{ "stage", "🎤", "Tideline Stage", { 150, 80, 255 }, 30 },
		{ "maple_park", "🌳", "Maple Commons", { 90, 160, 80 }, 24 },
		{ "door_ferry_loft", "🏠", "Ferry Loft (your first home)", { 110, 225, 150 }, 20 },
		{ "door_maple_cottage", "🏠", "Homes: Maple Cottages", { 110, 225, 150 }, 20 },
		{ "door_bazaar_flat", "🏠", "Homes: Skylight Flats", { 110, 225, 150 }, 20 },
		{ "door_coral_bungalow", "🏠", "Homes: Beach Bungalows", { 110, 225, 150 }, 20 },
		{ "door_grid_condo", "🏠", "Homes: Glass Condos", { 110, 225, 150 }, 20 },
		{ "door_crest_villa", "🏠", "Homes: Crestview Villas", { 110, 225, 150 }, 20 },
		{ "door_sea_villa", "🏠", "Seaside Villa", { 110, 225, 150 }, 20 },
	}
	for _, entry in outdoor do
		local at = L[entry[1]]
		if at then
			local anchor = Kit.part({
				Name = "LabelAnchor",
				Size = Vector3.one,
				CFrame = CFrame.new(at + Vector3.new(0, 2, 0)),
				Transparency = 1,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				Parent = f(entry[1]),
			})
			landmarkLabel(
				anchor,
				entry[2],
				entry[3],
				Color3.fromRGB(entry[4][1], entry[4][2], entry[4][3]),
				entry[5]
			)
			anchor:SetAttribute("LocationId", entry[1])
		end
	end

	--------------------------------------------------------------- SPONSOR SLOTS
	-- Empty frames for official Roblox ad units, if the owner enables them (docs/MONETIZATION.md).
	for _, locId in { "courier_hub", "boardwalk", "arcade" } do
		Kit.part({
			Name = "SponsorSlot",
			Size = Vector3.new(16, 9, 0.6),
			CFrame = CFrame.new(L[locId] + Vector3.new(30, 12, -30)),
			Color = Color3.fromRGB(20, 20, 24),
			Parent = f(locId),
			Tags = { "SponsorSlot" },
		})
	end
end

return Landmarks
