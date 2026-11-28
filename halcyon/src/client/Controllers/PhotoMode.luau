--!strict
-- Photo mode: hides the interface, adds depth of field and colour filters, and lets you
-- zoom. Take the picture with your device's normal screenshot. K / Phone > Me to toggle.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local ContextActionService = game:GetService("ContextActionService")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)

local PhotoMode = {}
local mainGui: ScreenGui
local bar: ScreenGui? = nil
local dof: DepthOfFieldEffect? = nil
local filter: ColorCorrectionEffect? = nil
local savedFov = 70

local FILTERS = {
	{ name = "Natural", saturation = 0, contrast = 0, tint = { 255, 255, 255 } },
	{ name = "Noir", saturation = -1, contrast = 0.25, tint = { 255, 255, 255 } },
	{ name = "Golden", saturation = 0.15, contrast = 0.05, tint = { 255, 225, 190 } },
	{ name = "Harbor", saturation = -0.1, contrast = 0.1, tint = { 200, 225, 255 } },
	{ name = "Neon", saturation = 0.45, contrast = 0.15, tint = { 255, 220, 255 } },
}

function PhotoMode.active(): boolean
	return bar ~= nil
end

function PhotoMode.exit()
	if not bar then
		return
	end
	bar:Destroy()
	bar = nil
	if dof then
		dof:Destroy()
		dof = nil
	end
	if filter then
		filter:Destroy()
		filter = nil
	end
	Workspace.CurrentCamera.FieldOfView = savedFov
	mainGui.Enabled = true
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
	end)
end

function PhotoMode.enter()
	if bar then
		return
	end
	mainGui.Enabled = false
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	end)
	savedFov = Workspace.CurrentCamera.FieldOfView
	dof = C.new(
		"DepthOfFieldEffect",
		{
			Name = "PhotoDOF",
			FarIntensity = 0.35,
			FocusDistance = 30,
			InFocusRadius = 25,
			NearIntensity = 0.2,
			Parent = Lighting,
		}
	)
	filter = C.new("ColorCorrectionEffect", { Name = "PhotoFilter", Parent = Lighting })
	local g = C.new(
		"ScreenGui",
		{ Name = "PhotoBar", ResetOnSpawn = false, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") }
	)
	local panel = C.panel({
		Parent = g,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.fromOffset(640, 56),
		BackgroundTransparency = 0.35,
	})
	C.padding(6).Parent = panel
	C.list(Enum.FillDirection.Horizontal, 6).Parent = panel
	for _, f in FILTERS do
		C.button(f.name, function()
			if filter then
				filter.Saturation = f.saturation
				filter.Contrast = f.contrast
				filter.TintColor = Color3.fromRGB(f.tint[1], f.tint[2], f.tint[3])
			end
		end, { Parent = panel, Size = UDim2.fromOffset(76, 44), TextSize = 13 })
	end
	C.button(
		"Zoom +",
		function()
			local cam = Workspace.CurrentCamera
			cam.FieldOfView = math.max(20, cam.FieldOfView - 10)
		end,
		{
			Parent = panel,
			Size = UDim2.fromOffset(64, 44),
			TextSize = 13,
			Color = Theme.Colors.PanelSoft,
			TextColor3 = Theme.Colors.Text,
		}
	)
	C.button(
		"Zoom -",
		function()
			local cam = Workspace.CurrentCamera
			cam.FieldOfView = math.min(100, cam.FieldOfView + 10)
		end,
		{
			Parent = panel,
			Size = UDim2.fromOffset(64, 44),
			TextSize = 13,
			Color = Theme.Colors.PanelSoft,
			TextColor3 = Theme.Colors.Text,
		}
	)
	C.button(
		"Exit",
		PhotoMode.exit,
		{ Parent = panel, Size = UDim2.fromOffset(64, 44), TextSize = 13, Color = Theme.Colors.Coral }
	)
	bar = g
end

function PhotoMode.toggle()
	if bar then
		PhotoMode.exit()
	else
		PhotoMode.enter()
	end
end

function PhotoMode.start(gui: ScreenGui)
	mainGui = gui
	ContextActionService:BindAction("HalcyonPhoto", function(_, inputState)
		if inputState == Enum.UserInputState.Begin then
			PhotoMode.toggle()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.K)
end

return PhotoMode
