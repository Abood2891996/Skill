--!strict
-- Car radio. Stations come from Config/Sounds.Radio. Roblox audio must be licensed for
-- your experience, so stations without a track id are listed as "not configured" and
-- stay silent - nothing breaks.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)
local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)

local Radio = {}
local index = 0 -- 0 = off
local sound: Sound? = nil
local button: TextButton

local function inVehicle(): boolean
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	return seat ~= nil and seat:IsA("VehicleSeat")
end

local function apply()
	if sound then
		sound:Destroy()
		sound = nil
	end
	local station = Sounds.Radio[index]
	if not station then
		button.Text = "📻  Radio: Off"
		return
	end
	if station.id == "" then
		button.Text = "📻  " .. station.name .. " (not configured)"
		return
	end
	button.Text = "📻  " .. station.name
	local s = Instance.new("Sound")
	s.SoundId = station.id
	s.Looped = true
	s.Volume = 0.4
	s.Parent = SoundService
	s:Play()
	sound = s
end

function Radio.station(): number
	return index
end

function Radio.start(gui: ScreenGui)
	button = C.button(
		"📻  Radio: Off",
		function()
			index = (index + 1) % (#Sounds.Radio + 1)
			apply()
		end,
		{
			Parent = gui,
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -24, 1, -112),
			Size = UDim2.fromOffset(230, 40),
			TextSize = 13,
			Color = Theme.Colors.PanelSoft,
			TextColor3 = Theme.Colors.Text,
			Visible = false,
		}
	)
	local was = false
	RunService.Heartbeat:Connect(function()
		local now = inVehicle()
		if now ~= was then
			was = now
			button.Visible = now
			if not now and sound then
				sound:Destroy()
				sound = nil
				index = 0
				button.Text = "📻  Radio: Off"
			end
		end
	end)
end

return Radio
