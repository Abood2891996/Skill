--!strict
-- The map: a full-screen city map (M / MAP button / Phone > Map), the Phone's map card and
-- the HUD minimap. Roads and land come from Shared/Domain/CityLayout - the same data the
-- server builds the city from - so the map is an exact picture of Halcyon Bay.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Districts = require(Shared.Config.Districts)
local MapIcons = require(Shared.Config.MapIcons)
local CityLayout = require(Shared.Domain.CityLayout)
local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)
local State = require(script.Parent.State)

local MapView = {}
local MIN_X, MAX_X, MIN_Z, MAX_Z = -1450, 1550, -1000, 1400
local WORLD_W, WORLD_H = MAX_X - MIN_X, MAX_Z - MIN_Z

local OCEAN = Color3.fromRGB(32, 92, 130)
local LAND = Color3.fromRGB(78, 98, 82)
local SAND = Color3.fromRGB(226, 205, 150)
local HILL = Color3.fromRGB(96, 128, 86)
local PIER = Color3.fromRGB(120, 92, 70)
local ROAD = Color3.fromRGB(205, 208, 214)
local AVENUE = Color3.fromRGB(245, 222, 160)

local hidden: { [string]: boolean } = {} -- legend filters
local setGps: (Vector3?) -> () = function(_pos) end
local getTarget: () -> Vector3? = function()
	return nil
end
local toast: (any) -> () = function(_note) end

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function rootCFrame(): CFrame?
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return root and root.CFrame
end

local function px(x: number, z: number, scale: number): UDim2
	return UDim2.fromOffset((x - MIN_X) * scale, (z - MIN_Z) * scale)
end

local function rect(
	parent: Instance,
	x: number,
	z: number,
	w: number,
	h: number,
	scale: number,
	color: Color3,
	transparency: number?,
	radius: number?,
	z_: number?
)
	return C.new("Frame", {
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = px(x, z, scale),
		Size = UDim2.fromOffset(math.max(1, w * scale), math.max(1, h * scale)),
		BackgroundColor3 = color,
		BackgroundTransparency = transparency or 0,
		BorderSizePixel = 0,
		ZIndex = z_ or 1,
	}, if radius then { C.corner(UDim.new(0, radius)) } else nil)
end

-- Draws land, districts, roads (and optionally names) into `canvas` at `scale` px/stud.
local function drawBase(canvas: Instance, scale: number, names: boolean)
	for _, l in CityLayout.land() do
		local color = if l.kind == "sand"
			then SAND
			elseif l.kind == "hill" then HILL
			elseif l.kind == "pier" then PIER
			else LAND
		rect(canvas, l.x, l.z, l.w, l.h, scale, color, 0, math.floor(10 * scale + 2), 1)
	end
	for _, d in Districts.List do
		if not d.hidden then
			local f = rect(
				canvas,
				d.center[1],
				d.center[2],
				d.size[1],
				d.size[2],
				scale,
				rgb(d.palette[1]),
				0.72,
				math.floor(14 * scale + 2),
				2
			)
			f.Name = "District_" .. d.id
			local v = State.prosperity[d.id] or 50
			C.stroke(Theme.Colors.Line:Lerp(Theme.Colors.Gold, math.clamp((v - 50) / 50, 0, 1)), 2, 0.2).Parent =
				f
		end
	end
	for _, seg in CityLayout.segments() do
		local horizontal = math.abs(seg.z1 - seg.z0) < 1
		local len = if horizontal then math.abs(seg.x1 - seg.x0) else math.abs(seg.z1 - seg.z0)
		local thick = if seg.kind == "avenue" or seg.kind == "boulevard" or seg.kind == "ramp" then 3 else 1.6
		local w = if horizontal then len else thick / scale
		local h = if horizontal then thick / scale else len
		local road = rect(
			canvas,
			(seg.x0 + seg.x1) / 2,
			(seg.z0 + seg.z1) / 2,
			w,
			h,
			scale,
			if thick > 2 then AVENUE else ROAD,
			0.1,
			nil,
			3
		)
		road.Name = "Road"
	end
	if names then
		for _, d in Districts.List do
			if not d.hidden then
				local label = C.label(d.name:upper(), {
					Parent = canvas,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = px(d.center[1], d.center[2] - d.size[2] * 0.32, scale),
					Size = UDim2.fromOffset(240, 20),
					Font = Theme.Fonts.Display,
					TextSize = 15,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextColor3 = Color3.new(1, 1, 1),
					TextStrokeTransparency = 0.35,
					TextWrapped = false,
					ZIndex = 8,
				})
				label.Name = "DistrictName"
			end
		end
	end
end

local function icon(
	parent: Instance,
	entry,
	at: Vector3,
	scale: number,
	size: number,
	withTitle: boolean,
	onPick: ((string) -> ())?
)
	local cat = MapIcons.Categories[entry.category]
	local button = C.new("TextButton", {
		Parent = parent,
		Name = entry.location,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = px(at.X, at.Z, scale),
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = rgb(cat.color),
		Text = entry.icon,
		TextScaled = true,
		Font = Theme.Fonts.Heading,
		TextColor3 = Color3.new(1, 1, 1),
		AutoButtonColor = false,
		ZIndex = 10,
	}, { C.corner(UDim.new(1, 0)), C.stroke(Color3.new(1, 1, 1), 2) })
	if withTitle then
		C.label(entry.title, {
			Parent = button,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, 2),
			Size = UDim2.fromOffset(170, 16),
			TextSize = 12,
			Font = Theme.Fonts.Heading,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextStrokeTransparency = 0.3,
			TextWrapped = false,
			ZIndex = 11,
		})
	end
	if onPick then
		button.Activated:Connect(function()
			onPick(entry.location)
		end)
	end
	return button
end

local function pick(id: string)
	local p = State.locations[id]
	if not p then
		return
	end
	setGps(p)
	local title = id
	for _, e in MapIcons.Icons do
		if e.location == id then
			title = e.title
		end
	end
	toast({ kind = "info", title = "GPS set", text = title .. " - follow the gold arrow." })
end

------------------------------------------------------------------ full-screen map
local screen: Frame? = nil
local canvasRef: Frame? = nil
local zoomScale: UIScale? = nil
local overlayLayer: Frame? = nil
local BASE_SCALE = 0.28 -- px per stud at zoom 1
local zoom = 1
local pan = Vector2.new(0, 0)

local function applyView()
	if not canvasRef or not zoomScale or not screen then
		return
	end
	zoomScale.Scale = zoom
	canvasRef.Position = UDim2.fromOffset(pan.X, pan.Y)
end

local function centerOn(pos: Vector3)
	if not screen then
		return
	end
	local view = screen:FindFirstChild("Viewport") :: Frame
	local abs = view.AbsoluteSize
	local vw, vh = if abs then abs.X else 0, if abs then abs.Y else 0
	if vw == 0 then -- before the first layout pass
		vw, vh = 900, 560
	end
	pan = Vector2.new(
		vw / 2 - (pos.X - MIN_X) * BASE_SCALE * zoom,
		vh / 2 - (pos.Z - MIN_Z) * BASE_SCALE * zoom
	)
	applyView()
end

local function drawOverlay()
	-- live layer: player arrow, target, route line, event, free cars
	if not overlayLayer then
		return
	end
	C.clear(overlayLayer)
	local s = BASE_SCALE
	local ev = State.event
	if ev and ev.center then
		local e =
			rect(overlayLayer, ev.center.X, ev.center.Z, 60 / s, 60 / s, s, Theme.Colors.Coral, 0.15, 6, 12)
		e.Rotation = 45
		C.label(
			"LIVE: " .. ev.name,
			{
				Parent = e,
				Rotation = -45,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 1, 6),
				Size = UDim2.fromOffset(160, 16),
				TextSize = 12,
				Font = Theme.Fonts.Heading,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextColor3 = Theme.Colors.Coral,
				TextStrokeTransparency = 0.3,
				TextWrapped = false,
				ZIndex = 13,
			}
		)
	end
	if not hidden.shops then
		for _, id in MapIcons.FreeCars do
			local p = State.locations[id]
			if p then
				icon(
					overlayLayer,
					{ location = id, icon = "🆓", title = "Free car", category = "shops" },
					p + Vector3.new(26, 0, -40),
					s,
					18,
					false,
					pick
				)
			end
		end
	end
	local me = rootCFrame()
	local target = getTarget()
	if me and target then
		-- dashed route line from you to the target
		local a, b =
			Vector2.new((me.X - MIN_X) * s, (me.Z - MIN_Z) * s),
			Vector2.new((target.X - MIN_X) * s, (target.Z - MIN_Z) * s)
		local delta = b - a
		local steps = math.clamp(math.floor(delta.Magnitude / 12), 1, 120)
		for i = 0, steps, 2 do
			local p = a + delta * (i / steps)
			C.new(
				"Frame",
				{
					Parent = overlayLayer,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(p.X, p.Y),
					Size = UDim2.fromOffset(5, 5),
					BackgroundColor3 = Theme.Colors.Gold,
					BorderSizePixel = 0,
					ZIndex = 12,
				},
				{ C.corner(UDim.new(1, 0)) }
			)
		end
		local t = rect(overlayLayer, target.X, target.Z, 18 / s, 18 / s, s, Theme.Colors.Gold, 0, 3, 14)
		t.Rotation = 45
		t.Name = "Target"
	end
	if me then
		local arrow = C.label("▲", {
			Parent = overlayLayer,
			Name = "Me",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = px(me.X, me.Z, s),
			Size = UDim2.fromOffset(26, 26),
			TextSize = 24,
			Font = Theme.Fonts.Display,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = Theme.Colors.Lumen,
			TextStrokeTransparency = 0,
			TextWrapped = false,
			ZIndex = 15,
		})
		local look = me.LookVector
		arrow.Rotation = math.deg(math.atan2(look.X, -look.Z))
	end
end

function MapView.isOpen(): boolean
	return screen ~= nil
end

function MapView.close()
	if screen then
		screen:Destroy()
		screen = nil
		canvasRef = nil
		zoomScale = nil
		overlayLayer = nil
	end
end

function MapView.open(gui: ScreenGui)
	MapView.close()
	local root = C.new(
		"Frame",
		{
			Parent = gui,
			Name = "MapScreen",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(8, 12, 20),
			BackgroundTransparency = 0.05,
			ZIndex = 60,
		}
	)
	screen = root
	local viewport = C.new(
		"Frame",
		{
			Parent = root,
			Name = "Viewport",
			Position = UDim2.fromOffset(16, 64),
			Size = UDim2.new(1, -252, 1, -80),
			BackgroundColor3 = OCEAN,
			ClipsDescendants = true,
			ZIndex = 60,
		},
		{ C.corner(UDim.new(0, 12)) }
	)
	local canvas = C.new(
		"Frame",
		{
			Parent = viewport,
			Name = "Canvas",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(WORLD_W * BASE_SCALE, WORLD_H * BASE_SCALE),
			ZIndex = 61,
		}
	)
	zoomScale = C.new("UIScale", { Parent = canvas, Scale = zoom })
	canvasRef = canvas
	drawBase(canvas, BASE_SCALE, true)
	for _, entry in MapIcons.Icons do
		local at = State.locations[entry.location]
		if at and not hidden[entry.category] then
			icon(canvas, entry, at, BASE_SCALE, 26, true, function(id)
				pick(id)
				MapView.close()
			end)
		end
	end
	overlayLayer = C.new(
		"Frame",
		{
			Parent = canvas,
			Name = "Live",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 62,
		}
	)

	-- header
	C.label(
		"HALCYON BAY",
		{
			Parent = root,
			Position = UDim2.fromOffset(20, 14),
			Size = UDim2.fromOffset(400, 36),
			Font = Theme.Fonts.Display,
			TextSize = 30,
			TextColor3 = Theme.Colors.Lumen,
			ZIndex = 61,
		}
	)
	C.label(
		"Tap a place to set your GPS · drag to move · + / - to zoom",
		{
			Parent = root,
			Position = UDim2.fromOffset(280, 22),
			Size = UDim2.fromOffset(500, 20),
			TextSize = 13,
			TextColor3 = Theme.Colors.TextDim,
			ZIndex = 61,
			TextWrapped = false,
		}
	)
	C.button(
		"✕  Close",
		MapView.close,
		{
			Parent = root,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, 12),
			Size = UDim2.fromOffset(120, 42),
			Color = Theme.Colors.PanelSoft,
			TextColor3 = Theme.Colors.Text,
			ZIndex = 62,
		}
	)

	-- side panel: zoom, legend, district cup
	local side = C.panel({
		Parent = root,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 64),
		Size = UDim2.new(0, 220, 1, -80),
		ZIndex = 61,
	})
	C.padding(10).Parent = side
	C.list(Enum.FillDirection.Vertical, 6).Parent = side
	local zoomRow = C.new(
		"Frame",
		{ Parent = side, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), ZIndex = 62 },
		{ C.list(Enum.FillDirection.Horizontal, 6) }
	)
	C.button("+", function()
		zoom = math.min(3, zoom * 1.4)
		local me = rootCFrame()
		if me then
			centerOn(me.Position)
		end
	end, { Parent = zoomRow, Size = UDim2.fromOffset(44, 40), ZIndex = 62 })
	C.button("-", function()
		zoom = math.max(0.6, zoom / 1.4)
		local me = rootCFrame()
		if me then
			centerOn(me.Position)
		end
	end, { Parent = zoomRow, Size = UDim2.fromOffset(44, 40), ZIndex = 62 })
	C.button(
		"◎ Me",
		function()
			local me = rootCFrame()
			if me then
				centerOn(me.Position)
			end
		end,
		{
			Parent = zoomRow,
			Size = UDim2.fromOffset(100, 40),
			ZIndex = 62,
			Color = Theme.Colors.PanelSoft,
			TextColor3 = Theme.Colors.Text,
		}
	)
	C.label(
		"LEGEND (tap to show/hide)",
		{
			Parent = side,
			TextSize = 12,
			Font = Theme.Fonts.Heading,
			TextColor3 = Theme.Colors.TextDim,
			ZIndex = 62,
		}
	)
	for key, cat in MapIcons.Categories do
		C.button(
			(if hidden[key] then "○  " else "●  ") .. cat.name,
			function()
				hidden[key] = not hidden[key] or nil
				MapView.open(gui)
			end,
			{
				Parent = side,
				Size = UDim2.new(1, 0, 0, 34),
				TextSize = 13,
				Color = if hidden[key] then Theme.Colors.PanelSoft else rgb(cat.color),
				TextColor3 = Theme.Colors.Ink,
				ZIndex = 62,
			}
		)
	end
	local cupLines = {}
	for i, s in State.cup or {} do
		if i <= 4 then
			local name = s.district
			for _, d in Districts.List do
				if d.id == s.district then
					name = d.name
				end
			end
			table.insert(cupLines, string.format("%d. %s  %d", i, name, s.points))
		end
	end
	C.label(
		"DISTRICT CUP\n"
			.. (if #cupLines > 0 then table.concat(cupLines, "\n") else "No points yet this week"),
		{
			Parent = side,
			TextSize = 12,
			AutomaticSize = Enum.AutomaticSize.Y,
			TextColor3 = Theme.Colors.Gold,
			ZIndex = 62,
		}
	)
	C.label(
		"🟨 gold outline = booming district\n🆓 = free car stand\n▲ = you",
		{
			Parent = side,
			TextSize = 12,
			AutomaticSize = Enum.AutomaticSize.Y,
			TextColor3 = Theme.Colors.TextDim,
			ZIndex = 62,
		}
	)

	-- drag to pan (mouse and touch)
	local dragging, last = false, Vector2.zero
	viewport.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			last = Vector2.new(input.Position.X, input.Position.Y)
		end
	end)
	viewport.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = false
		end
	end)
	viewport.InputChanged:Connect(function(input)
		if
			dragging
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			local p = Vector2.new(input.Position.X, input.Position.Y)
			pan += p - last
			last = p
			applyView()
		elseif input.UserInputType == Enum.UserInputType.MouseWheel then
			zoom = math.clamp(zoom * (if input.Position.Z > 0 then 1.15 else 1 / 1.15), 0.6, 3)
			applyView()
		end
	end)
	local me = rootCFrame()
	centerOn(if me then me.Position else Vector3.new(0, 0, 0))
	drawOverlay()
end

function MapView.toggle(gui: ScreenGui)
	if screen then
		MapView.close()
	else
		MapView.open(gui)
	end
end

------------------------------------------------------------------ Phone card
function MapView.render(parent: Instance, width: number, onPick: (string) -> ())
	local scale = width / WORLD_W
	local holder = C.new(
		"Frame",
		{
			Parent = parent,
			Size = UDim2.fromOffset(width, WORLD_H * scale),
			BackgroundColor3 = OCEAN,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		},
		{ C.corner(UDim.new(0, 10)) }
	)
	drawBase(holder, scale, true)
	for _, entry in MapIcons.Icons do
		local at = State.locations[entry.location]
		if at then
			icon(holder, entry, at, scale, 18, false, onPick)
		end
	end
	local me = rootCFrame()
	if me then
		C.label(
			"▲",
			{
				Parent = holder,
				Name = "Me",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = px(me.X, me.Z, scale),
				Size = UDim2.fromOffset(20, 20),
				TextSize = 18,
				Font = Theme.Fonts.Display,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextColor3 = Theme.Colors.Lumen,
				TextStrokeTransparency = 0,
				ZIndex = 15,
			}
		)
	end
	return holder
end

MapView.Landmarks = MapIcons.Icons

------------------------------------------------------------------ minimap
function MapView.startMinimap(
	gui: ScreenGui,
	target: () -> Vector3?,
	gps: ((Vector3?) -> ())?,
	toastFn: ((any) -> ())?
)
	getTarget = target
	if gps then
		setGps = gps
	end
	if toastFn then
		toast = toastFn
	end
	local SIZE, SCALE = 180, 0.2
	local frame = C.panel({
		Name = "Minimap",
		Parent = gui,
		Position = UDim2.fromOffset(16, 140),
		Size = UDim2.fromOffset(SIZE, SIZE),
		ClipsDescendants = true,
		BackgroundColor3 = OCEAN,
		BackgroundTransparency = 0,
	})
	local canvas = C.new(
		"Frame",
		{
			Parent = frame,
			Name = "Canvas",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(WORLD_W * SCALE, WORLD_H * SCALE),
		}
	)
	drawBase(canvas, SCALE, false)
	for _, entry in MapIcons.Icons do
		local at = State.locations[entry.location]
		if at then
			icon(canvas, entry, at, SCALE, 14, false, nil)
		end
	end
	local targetDot = C.new(
		"Frame",
		{
			Parent = canvas,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = Theme.Colors.Gold,
			Rotation = 45,
			Visible = false,
			ZIndex = 20,
		}
	)
	local me = C.label(
		"▲",
		{
			Parent = frame,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(22, 22),
			TextSize = 20,
			Font = Theme.Fonts.Display,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = Theme.Colors.Lumen,
			TextStrokeTransparency = 0,
			ZIndex = 30,
		}
	)
	local edge = C.label(
		"➤",
		{
			Parent = frame,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(20, 20),
			TextSize = 18,
			Font = Theme.Fonts.Display,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = Theme.Colors.Gold,
			TextStrokeTransparency = 0,
			Visible = false,
			ZIndex = 31,
		}
	)
	C.button(
		"M  MAP",
		function()
			MapView.toggle(gui)
		end,
		{
			Parent = gui,
			Name = "MapButton",
			Position = UDim2.fromOffset(16, 140 + SIZE + 6),
			Size = UDim2.fromOffset(SIZE, 34),
			TextSize = 13,
			Color = Theme.Colors.PanelSoft,
			TextColor3 = Theme.Colors.Text,
		}
	)
	-- the minimap's icons may load before locations: rebuild once locations arrive
	local built = next(State.locations) ~= nil
	State.Changed:Connect(function()
		if not built and next(State.locations) ~= nil then
			built = true
			for _, entry in MapIcons.Icons do
				local at = State.locations[entry.location]
				if at then
					icon(canvas, entry, at, SCALE, 14, false, nil)
				end
			end
		end
	end)
	local accum, overlayAccum = 0, 0
	RunService.RenderStepped:Connect(function(dt)
		accum += dt
		overlayAccum += dt
		if screen and overlayAccum > 0.5 then
			overlayAccum = 0
			drawOverlay()
		end
		if accum < 0.08 then
			return
		end
		accum = 0
		local cf = rootCFrame()
		if not cf then
			return
		end
		local pos = cf.Position
		frame.Visible = pos.Y < 1000 -- hide inside homes (they're far above the city)
		canvas.Position =
			UDim2.fromOffset(SIZE / 2 - (pos.X - MIN_X) * SCALE, SIZE / 2 - (pos.Z - MIN_Z) * SCALE)
		local look = cf.LookVector
		me.Rotation = math.deg(math.atan2(look.X, -look.Z))
		local t = getTarget()
		targetDot.Visible = t ~= nil
		edge.Visible = false
		if t then
			targetDot.Position = px(t.X, t.Z, SCALE)
			local dx, dz = (t.X - pos.X) * SCALE, (t.Z - pos.Z) * SCALE
			local half = SIZE / 2 - 12
			if math.abs(dx) > half or math.abs(dz) > half then
				local k = half / math.max(math.abs(dx), math.abs(dz))
				edge.Visible = true
				edge.Position = UDim2.fromOffset(SIZE / 2 + dx * k, SIZE / 2 + dz * k)
				edge.Rotation = math.deg(math.atan2(dz, dx))
			end
		end
	end)
	ContextActionService:BindAction("HalcyonMap", function(_, inputState)
		if inputState == Enum.UserInputState.Begin then
			MapView.toggle(gui)
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.M, Enum.KeyCode.ButtonSelect)
	return frame
end

return MapView
