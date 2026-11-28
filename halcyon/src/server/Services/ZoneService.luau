--!strict
-- Server-side position tracking. Twice a second it checks which district each player is in
-- and which named locations they are standing at, then tells quests, events and the HUD.
-- Positions are read on the server, never reported by the client.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Shared.Util.Signal)

local ZoneService = {}
ZoneService.DistrictEntered = Signal.new() -- (player, districtId)
ZoneService.LocationEntered = Signal.new() -- (player, locationId)

local S: any
local REACH_RADIUS = 34
local current: { [Player]: { district: string?, at: { [string]: boolean } } } = {}

function ZoneService:Init(services)
	S = services
end

function ZoneService.rootPosition(player: Player): Vector3?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return root and root.Position
end

function ZoneService.district(player: Player): string?
	local c = current[player]
	return c and c.district
end

function ZoneService:Start()
	-- Clients need resolved location positions for waypoints and the map.
	S.Data.ProfileLoaded:Connect(function(player)
		S.Net.push(player, "Locations", S.World.world.locations)
	end)
	Players.PlayerRemoving:Connect(function(p)
		current[p] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(0.5)
			local locations = S.World.world.locations
			for _, player in Players:GetPlayers() do
				local pos = ZoneService.rootPosition(player)
				if pos and S.Data.get(player) then
					local state = current[player]
					if not state then
						state = { district = nil, at = {} }
						current[player] = state
					end
					local district = S.World.districtAt(pos)
					if district ~= state.district then
						state.district = district
						if district then
							ZoneService.DistrictEntered:Fire(player, district)
							S.Net.push(player, "District", district)
						end
					end
					for id, lp in locations do
						local inside = (lp - pos).Magnitude <= REACH_RADIUS
						if inside and not state.at[id] then
							state.at[id] = true
							ZoneService.LocationEntered:Fire(player, id)
						elseif not inside and state.at[id] then
							state.at[id] = nil
						end
					end
				end
			end
		end
	end)
end

return ZoneService
