--!strict
-- City map (Phone > Map) and the HUD minimap. Districts come from Config/Districts, so the
-- map always matches the generated city.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Districts = require(Shared.Config.Districts)
local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)
local State = require(script.Parent.State)

local MapView = {}
-- World bounds shown on the map (studs)
local MIN_X, MAX_X, MIN_Z, MAX_Z = -1400, 1500, -950, 1350
local LANDMARKS = {
	"ferry_dock",
	"spire_lobby",
	"wire_newsroom",
	"city_hall",
	"courier_hub",
	"dealership",
	"maple_cafe",
	"hospital",
	"ashgrove_gate",
	"fire_hq",
	"mechanic_bay",
	"foundry",
	"boardwalk",
	"resort",
	"arcade",
	"marina",
}

local function rootPos(): Vector3?
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return root and root.Position
end

local function heat(id: string): Color3
	local v = State.prosperity[id] or 50
	return Theme.Colors.Line:Lerp(Theme.Colors.Gold, math.clamp((v - 50) / 50, 0, 1))
end

-- Draws districts into `canvas` with `scale` px per stud; returns a function to map world -> px.
local function drawDistricts(canvas: Frame, scale: number, labels: boolean)
	for _, d in Districts.List do
		if not d.hidden then
			local c = d.palette[1]
			local f = C.new("Frame", {
				Parent = canvas,
				Name = d.id,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset((d.center[1] - MIN_X) * scale, (d.center[2] - MIN_Z) * scale),
				Size = UDim2.fromOffset(d.size[1] * scale, d.size[2] * scale),
				BackgroundColor3 = Color3.fromRGB(c[1], c[2], c[3]),
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
			}, { C.corner(UDim.new(0, 6)), C.stroke(heat(d.id), 2) })
			if labels then
				C.label(
					d.name,
					{
						Parent = f,
						Size = UDim2.fromScale(1, 1),
						TextXAlignment = Enum.TextXAlignment.Center,
						Font = Theme.Fonts.Heading,
						TextSize = 12,
						TextStrokeTransparency = 0.4,
					}
				)
			end
		end
	end
end

-- Full map for the Phone. onPick(locationId) when a landmark is tapped.
function MapView.render(parent: Instance, width: number, onPick: (string) -> ())
	local scale = width / (MAX_X - MIN_X)
	local height = (MAX_Z - MIN_Z) * scale
	local canvas = C.new(
		"Frame",
		{
			Parent = parent,
			Size = UDim2.fromOffset(width, height),
			BackgroundColor3 = Color3.fromRGB(28, 90, 120),
			BorderSizePixel = 0,
			ClipsDescendants = true,
		},
		{ C.corner(UDim.new(0, 10)) }
	)
	drawDistricts(canvas, scale, true)
	local event = State.event
	if event and event.center then
		C.new(
			"Frame",
			{
				Parent = canvas,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(
					(event.center.X - MIN_X) * scale,
					(event.center.Z - MIN_Z) * scale
				),
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = Theme.Colors.Coral,
				Rotation = 45,
			},
			{ C.corner(UDim.new(0, 4)) }
		)
	end
	for _, id in LANDMARKS do
		local p = State.locations[id]
		if p then
			local dot = C.new(
				"TextButton",
				{
					Parent = canvas,
					Name = id,
					Text = "",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset((p.X - MIN_X) * scale, (p.Z - MIN_Z) * scale),
					Size = UDim2.fromOffset(14, 14),
					BackgroundColor3 = Theme.Colors.Text,
					AutoButtonColor = false,
				},
				{ C.corner(UDim.new(1, 0)), C.stroke(Theme.Colors.Ink, 2) }
			)
			dot.Activated:Connect(function()
				onPick(id)
			end)
		end
	end
	local me = rootPos()
	if me then
		C.new(
			"Frame",
			{
				Parent = canvas,
				Name = "Me",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset((me.X - MIN_X) * scale, (me.Z - MIN_Z) * scale),
				Size = UDim2.fromOffset(16, 16),
				BackgroundColor3 = Theme.Colors.Lumen,
			},
			{ C.corner(UDim.new(1, 0)), C.stroke(Color3.new(1, 1, 1), 2) }
		)
	end
	return canvas
end

MapView.Landmarks = LANDMARKS

-- HUD minimap: a window onto the map that follows the player.
function MapView.startMinimap(gui: ScreenGui, getTarget: () -> Vector3?)
	local SIZE, SCALE = 170, 0.16
	local frame = C.panel({
		Name = "Minimap",
		Parent = gui,
		Position = UDim2.fromOffset(16, 140),
		Size = UDim2.fromOffset(SIZE, SIZE),
		ClipsDescendants = true,
		BackgroundColor3 = Color3.fromRGB(28, 90, 120),
		BackgroundTransparency = 0.15,
	})
	local canvas = C.new(
		"Frame",
		{
			Parent = frame,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset((MAX_X - MIN_X) * SCALE, (MAX_Z - MIN_Z) * SCALE),
		}
	)
	drawDistricts(canvas, SCALE, false)
	local target = C.new(
		"Frame",
		{
			Parent = canvas,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(10, 10),
			BackgroundColor3 = Theme.Colors.Gold,
			Rotation = 45,
			Visible = false,
		}
	)
	C.new(
		"Frame",
		{
			Parent = frame,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = Theme.Colors.Lumen,
			ZIndex = 3,
		},
		{ C.corner(UDim.new(1, 0)), C.stroke(Color3.new(1, 1, 1), 2) }
	)
	local accum = 0
	RunService.RenderStepped:Connect(function(dt)
		accum += dt
		if accum < 0.1 then
			return
		end
		accum = 0
		local me = rootPos()
		if not me then
			return
		end
		frame.Visible = me.Y < 1000 -- hide inside homes (they're far above the city)
		canvas.Position =
			UDim2.fromOffset(SIZE / 2 - (me.X - MIN_X) * SCALE, SIZE / 2 - (me.Z - MIN_Z) * SCALE)
		local t = getTarget()
		target.Visible = t ~= nil
		if t then
			target.Position = UDim2.fromOffset((t.X - MIN_X) * SCALE, (t.Z - MIN_Z) * SCALE)
		end
	end)
	return frame
end

return MapView
