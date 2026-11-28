--!strict
-- Drives the car you're sitting in. The driver's client owns the vehicle's physics, so this
-- runs locally for zero input lag. Input comes from the VehicleSeat (keyboard WASD/arrows,
-- mobile thumbstick and gamepad triggers/stick all work). Space = handbrake. H = horn.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)
local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)

local Vehicle = {}
local player = Players.LocalPlayer
local speedo: Frame
local speedLabel: TextLabel
local engineSound: Sound?

local function currentVehicle(): (Model?, VehicleSeat?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	if seat and seat:IsA("VehicleSeat") then
		local model = seat:FindFirstAncestorOfClass("Model")
		if model and model:GetAttribute("VehicleId") then
			return model, seat
		end
	end
	return nil, nil
end

local function setupSound(model: Model)
	if engineSound then
		engineSound:Destroy()
		engineSound = nil
	end
	local id = Sounds.Engines[model:GetAttribute("Engine") :: string] or Sounds.Engines.default
	if id and id ~= "" then
		local s = Instance.new("Sound")
		s.SoundId = id
		s.Looped = true
		s.Volume = 0.35
		s.Parent = model.PrimaryPart
		s:Play()
		engineSound = s
	end
end

function Vehicle.start(gui: ScreenGui)
	speedo = C.panel({
		Parent = gui,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -24, 1, -24),
		Size = UDim2.fromOffset(150, 78),
		Visible = false,
	})
	speedLabel = C.label(
		"0",
		{
			Parent = speedo,
			Size = UDim2.new(1, 0, 0, 50),
			Font = Theme.Fonts.Display,
			TextSize = 44,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = Theme.Colors.Lumen,
		}
	)
	C.label(
		"MPH",
		{
			Parent = speedo,
			Position = UDim2.fromOffset(0, 48),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = Theme.Colors.TextDim,
			TextSize = 13,
		}
	)

	local lastModel: Model? = nil
	RunService.Heartbeat:Connect(function()
		local model, seat = currentVehicle()
		speedo.Visible = model ~= nil
		if model ~= lastModel then
			lastModel = model
			if model then
				setupSound(model)
			elseif engineSound then
				engineSound:Destroy()
				engineSound = nil
			end
		end
		if not model or not seat then
			return
		end
		local chassis = model.PrimaryPart :: BasePart
		local topSpeed = model:GetAttribute("TopSpeed") :: number
		local torque = model:GetAttribute("Torque") :: number
		local steerMax = model:GetAttribute("Steer") :: number
		local direction = (model:GetAttribute("WheelDirection") :: number?) or 1
		local throttle = seat.ThrottleFloat
		local steer = seat.SteerFloat
		local velocity = chassis.AssemblyLinearVelocity
		local speed = velocity.Magnitude
		speedLabel.Text = tostring(math.floor(speed * 0.62))
		if engineSound then
			engineSound.PlaybackSpeed = 0.7 + math.clamp(speed / topSpeed, 0, 1) * 0.9
		end

		if model:GetAttribute("Class") == "boat" then
			local thrust = chassis:FindFirstChild("Thrust") :: LinearVelocity?
			local yaw = chassis:FindFirstChild("Yaw") :: AngularVelocity?
			if thrust and yaw then
				thrust.PlaneVelocity = Vector2.new(-throttle * topSpeed, 0)
				yaw.AngularVelocity = Vector3.new(0, -steer * 0.9, 0)
			end
			return
		end

		local handbrake = UserInputService:IsKeyDown(Enum.KeyCode.Space)
			or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonB)
		for _, motor in model:GetDescendants() do
			if motor:IsA("HingeConstraint") then
				if motor.Name == "Motor" then
					local radius = (motor:GetAttribute("Radius") :: number?) or 2
					if handbrake then
						motor.AngularVelocity = 0
						motor.MotorMaxTorque = torque * 3
					elseif math.abs(throttle) > 0.05 then
						motor.AngularVelocity = -throttle * (topSpeed / radius) * direction
						motor.MotorMaxTorque = torque
					else
						-- coast with light engine braking
						motor.AngularVelocity = 0
						motor.MotorMaxTorque = torque * 0.08
					end
				elseif motor.Name == "Steering" then
					-- Less steering angle at speed keeps fast cars controllable.
					local factor = 1 - 0.55 * math.clamp(speed / topSpeed, 0, 1)
					motor.TargetAngle = -steer * steerMax * factor
				end
			end
		end
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.H or input.KeyCode == Enum.KeyCode.ButtonL3 then
			local model = currentVehicle()
			local horn = model and Sounds.Horns[model:GetAttribute("Horn") :: string]
			if model and horn and horn ~= "" then
				local s = Instance.new("Sound")
				s.SoundId = horn
				s.Parent = model.PrimaryPart
				s:Play()
				s.Ended:Once(function()
					s:Destroy()
				end)
			end
		end
	end)
end

return Vehicle
