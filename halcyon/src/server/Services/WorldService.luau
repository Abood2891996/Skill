--!strict
-- Builds the city, owns the day/night cycle and the atmosphere, and answers "where is X?".
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local EventsConfig = require(ReplicatedStorage.Shared.Config.Events)
local CityBuilder = require(script.Parent.Parent.World.CityBuilder)
local Rng = require(ReplicatedStorage.Shared.Util.Rng)

local WorldService = {}
WorldService.world = nil :: any
local rng = Rng.new(os.time())
local isNight = false
local lightsForcedOff = false

local function atmosphere()
	for _, child in Lighting:GetChildren() do
		if child:IsA("PostEffect") or child:IsA("Atmosphere") or child:IsA("Sky") then
			child:Destroy()
		end
	end
	local atmo = Instance.new("Atmosphere")
	atmo.Density = 0.32
	atmo.Offset = 0.2
	atmo.Color = Color3.fromRGB(200, 215, 230)
	atmo.Decay = Color3.fromRGB(110, 120, 150)
	atmo.Glare = 0.4
	atmo.Haze = 1.6
	atmo.Parent = Lighting
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "Grade"
	cc.Saturation = 0.12
	cc.Contrast = 0.08
	cc.TintColor = Color3.fromRGB(255, 248, 240)
	cc.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.6
	bloom.Size = 28
	bloom.Threshold = 1.6
	bloom.Parent = Lighting
	local rays = Instance.new("SunRaysEffect")
	rays.Intensity = 0.06
	rays.Spread = 0.6
	rays.Parent = Lighting
	Lighting.OutdoorAmbient = Color3.fromRGB(120, 125, 140)
	Lighting.Ambient = Color3.fromRGB(40, 42, 50)
end

local function setNightLights(on: boolean)
	local enabled = on and not lightsForcedOff
	for _, part in CollectionService:GetTagged("NightLight") do
		(part :: BasePart).Material = if enabled then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	for _, light in CollectionService:GetTagged("NightLightSource") do
		(light :: PointLight).Brightness = if enabled then 1.6 else 0
	end
	for _, band in CollectionService:GetTagged("WindowBand") do
		local b = band :: BasePart
		if enabled and rng:next() < 0.7 then
			b.Material = Enum.Material.Neon
			b.Color = Color3.fromRGB(255, 225, 160)
			b.Transparency = 0.25
		else
			b.Material = Enum.Material.Glass
			b.Color = Color3.fromRGB(120, 150, 180)
			b.Transparency = 0.1
		end
	end
end

function WorldService:Init()
	local started = os.clock()
	WorldService.world = CityBuilder.build()
	local parts = 0
	for _, d in WorldService.world.folder:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
		end
	end
	print(string.format("[World] Halcyon Bay built: %d parts in %.2fs", parts, os.clock() - started))
	Workspace:SetAttribute("CityParts", parts)
	atmosphere()
end

function WorldService:Start()
	-- One in-game day = DayLengthMinutes real minutes. 06:00 -> 18:00 is day.
	local minutesPerSecond = 24 * 60 / (EventsConfig.DayLengthMinutes * 60)
	Lighting.ClockTime = 9
	task.spawn(function()
		while true do
			local dt = task.wait(1)
			Lighting:SetMinutesAfterMidnight(
				(Lighting:GetMinutesAfterMidnight() + dt * minutesPerSecond) % 1440
			)
			local night = Lighting.ClockTime < 6.2 or Lighting.ClockTime > 18.3
			if night ~= isNight then
				isNight = night
				setNightLights(night)
				Workspace:SetAttribute("IsNight", night)
			end
		end
	end)
end

function WorldService.isNight(): boolean
	return isNight
end

-- Used by the "Blackout Echo" event.
function WorldService.setBlackout(active: boolean)
	lightsForcedOff = active
	setNightLights(isNight)
	for _, ring in CollectionService:GetTagged("SpireRing") do
		(ring :: BasePart).Material = if active then Enum.Material.SmoothPlastic else Enum.Material.Neon
	end
end

-- Location id -> position (Vector3) or nil.
function WorldService.location(id: string): Vector3?
	return WorldService.world.locations[id]
end

function WorldService.districtAt(pos: Vector3): string?
	return WorldService.world.districtAt(pos)
end

function WorldService.randomAddress(districtId: string?): Vector3
	local w = WorldService.world
	local list = if districtId and #w.addresses[districtId] > 0
		then w.addresses[districtId]
		else w.allAddresses
	return list[rng:range(1, #list)]
end

function WorldService.rng()
	return rng
end

return WorldService
