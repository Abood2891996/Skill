--!strict
-- HALCYON client bootstrap.
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local Controllers = script.Controllers
local State = require(Controllers.State)
local HUD = require(Controllers.HUD)
local Phone = require(Controllers.Phone)
local Dialogue = require(Controllers.Dialogue)
local Vehicle = require(Controllers.Vehicle)
local WorldFX = require(Controllers.WorldFX)
local Intro = require(Controllers.Intro)
local Race = require(Controllers.Race)
local Trade = require(Controllers.Trade)
local MapView = require(Controllers.MapView)
local PhotoMode = require(Controllers.PhotoMode)
local Radio = require(Controllers.Radio)
local Guide = require(Controllers.Guide)

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "HalcyonUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
gui.Parent = player:WaitForChild("PlayerGui")

-- Scale the whole UI for small and large screens.
local scale = Instance.new("UIScale")
scale.Parent = gui
local function rescale()
	local size = workspace.CurrentCamera.ViewportSize
	scale.Scale = math.clamp(math.min(size.X / 1280, size.Y / 760), 0.62, 1.25)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
rescale()

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
end)

State.start()
HUD.start(gui)
Phone.start(gui, HUD.toast, HUD.setGps)
Dialogue.start(gui)
Vehicle.start(gui)
WorldFX.start(gui)
Race.start(gui)
Trade.start(gui)
MapView.startMinimap(gui, HUD.target, HUD.setGps, HUD.toast)
PhotoMode.start(gui)
Radio.start(gui)
Guide.start(gui, HUD.objective, HUD.target)

-- Play the intro once, after our first state arrives.
local played = false
State.Changed:Connect(function(view)
	if view and not played and next(State.locations) ~= nil then
		played = true
		if not view.tutorial.introSeen then
			task.spawn(Intro.play, gui)
		end
	end
end)
