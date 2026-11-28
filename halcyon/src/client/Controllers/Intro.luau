--!strict
-- First-time cinematic: the last ferry arrives in Halcyon Bay. Skippable at any time.
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)
local State = require(script.Parent.State)

local Intro = {}

function Intro.play(gui: ScreenGui)
	local camera = Workspace.CurrentCamera
	local L = State.locations
	if not (L.ferry_dock and L.spire_lobby) then
		return
	end
	local skipped = false
	local overlay = C.new(
		"Frame",
		{
			Parent = gui,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0,
			ZIndex = 100,
		}
	)
	local title = C.label(
		"HALCYON",
		{
			Parent = overlay,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.42),
			Size = UDim2.fromOffset(800, 110),
			Font = Theme.Fonts.Display,
			TextSize = 96,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = Theme.Colors.Lumen,
			TextTransparency = 1,
			ZIndex = 101,
		}
	)
	local sub = C.label(
		"CITY OF FORTUNES",
		{
			Parent = overlay,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.52),
			Size = UDim2.fromOffset(800, 30),
			Font = Theme.Fonts.Heading,
			TextSize = 22,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = Theme.Colors.Gold,
			TextTransparency = 1,
			ZIndex = 101,
		}
	)
	local caption = C.label(
		"",
		{
			Parent = overlay,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -60),
			Size = UDim2.fromOffset(800, 60),
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTransparency = 1,
			ZIndex = 101,
		}
	)
	C.button(
		"Skip intro",
		function()
			skipped = true
		end,
		{
			Parent = overlay,
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -20, 1, -20),
			Size = UDim2.fromOffset(140, 44),
			Color = Theme.Colors.PanelSoft,
			TextColor3 = Theme.Colors.Text,
			ZIndex = 102,
		}
	)
	camera.CameraType = Enum.CameraType.Scriptable

	local shots = {
		{
			from = L.ferry_dock + Vector3.new(-400, 40, 300),
			to = L.ferry_dock + Vector3.new(-120, 25, 60),
			look = L.ferry_dock,
			text = "Ten years ago, the night the lights went out, Iris Vale vanished.",
		},
		{
			from = L.spire_lobby + Vector3.new(300, 80, 300),
			to = L.spire_lobby + Vector3.new(120, 380, 120),
			look = L.spire_lobby + Vector3.new(0, 420, 0),
			text = "The Skyline Spire has been dark ever since.",
		},
		{
			from = L.ferry_dock + Vector3.new(-60, 30, -80),
			to = L.ferry_dock + Vector3.new(-20, 10, -50),
			look = L.ferry_dock,
			text = "Tonight, the last ferry brings one more passenger. With a postcard signed 'I.V.'",
		},
	}
	TweenService:Create(overlay, TweenInfo.new(1.2), { BackgroundTransparency = 0.35 }):Play()
	TweenService:Create(title, TweenInfo.new(1.4), { TextTransparency = 0 }):Play()
	TweenService:Create(sub, TweenInfo.new(1.8), { TextTransparency = 0 }):Play()
	task.wait(2.2)
	TweenService:Create(title, TweenInfo.new(0.8), { TextTransparency = 1 }):Play()
	TweenService:Create(sub, TweenInfo.new(0.8), { TextTransparency = 1 }):Play()
	TweenService:Create(overlay, TweenInfo.new(0.8), { BackgroundTransparency = 1 }):Play()
	for _, shot in shots do
		if skipped then
			break
		end
		camera.CFrame = CFrame.lookAt(shot.from, shot.look)
		TweenService:Create(
			camera,
			TweenInfo.new(5, Enum.EasingStyle.Sine),
			{ CFrame = CFrame.lookAt(shot.to, shot.look) }
		):Play()
		caption.Text = shot.text
		caption.TextTransparency = 1
		TweenService:Create(caption, TweenInfo.new(0.8), { TextTransparency = 0 }):Play()
		local t = os.clock()
		while os.clock() - t < 5 and not skipped do
			task.wait(0.1)
		end
	end
	camera.CameraType = Enum.CameraType.Custom
	overlay:Destroy()
	Net.request("IntroSeen")
end

return Intro
