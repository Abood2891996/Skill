--!strict
-- Dresses the city for the current season (lantern strings in the season's colour at the
-- big gathering spots) and tells players which season it is.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Season = require(ReplicatedStorage.Shared.Domain.Season)
local Kit = require(script.Parent.Parent.World.Kit)

local SeasonService = {}
local S: any
local current: any = nil
local SPOTS = { "spire_lobby", "boardwalk", "maple_park", "fire_hq", "stage", "courier_hub" }

local function decorate(season)
	local old = Workspace:FindFirstChild("SeasonDecor")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "SeasonDecor"
	folder.Parent = Workspace
	local color = Color3.fromRGB(season.color[1], season.color[2], season.color[3])
	for _, spot in SPOTS do
		local center = S.World.location(spot)
		if center then
			-- a ring of lantern posts with glowing lanterns
			for i = 0, 5 do
				local a = i * math.pi * 2 / 6
				local base = center + Vector3.new(math.cos(a) * 46, 0, math.sin(a) * 46)
				Kit.part({
					Name = "LanternPost",
					Size = Vector3.new(0.6, 10, 0.6),
					CFrame = CFrame.new(base + Vector3.new(0, 5.8, 0)),
					Color = Color3.fromRGB(60, 50, 40),
					Material = Enum.Material.Wood,
					Parent = folder,
				})
				local lantern = Kit.part({
					Name = "Lantern",
					Size = Vector3.new(1.6, 2, 1.6),
					CFrame = CFrame.new(base + Vector3.new(0, 11.6, 0)),
					Color = color,
					Material = Enum.Material.Neon,
					CanCollide = false,
					Parent = folder,
					Tags = { "SeasonLantern" },
				})
				Kit.light(lantern, color, 14, 0.8)
			end
		end
	end
end

function SeasonService.current()
	return current
end

function SeasonService:Init(services)
	S = services
end

function SeasonService:Start()
	local season = Season.at(os.time())
	current = season
	decorate(season)
	Workspace:SetAttribute("Season", season.id)
	S.News.post(string.format("%s HAS ARRIVED · %s", season.name:upper(), season.description), "city")
	S.Data.ProfileLoaded:Connect(function(player)
		S.Net.push(
			player,
			"Season",
			{ id = season.id, name = season.name, description = season.description, color = season.color }
		)
	end)
	-- Servers can run for days: re-check the season every 10 minutes.
	task.spawn(function()
		while true do
			task.wait(600)
			local now = Season.at(os.time())
			if now.id ~= current.id then
				current = now
				decorate(now)
				Workspace:SetAttribute("Season", now.id)
				S.Net.broadcast(
					"Season",
					{ id = now.id, name = now.name, description = now.description, color = now.color }
				)
			end
		end
	end)
end

return SeasonService
