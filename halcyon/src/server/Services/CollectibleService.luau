--!strict
-- Lumen Shards: hidden collectibles that drive exploration and Chapter 5.
-- Each player sees only shards they haven't collected (filtered on the client); the server
-- validates every pickup (not already owned, night-only rule, prompt range).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Collectibles = require(ReplicatedStorage.Shared.Config.Collectibles)
local Kit = require(script.Parent.Parent.World.Kit)

local CollectibleService = {}
local S: any

local byId = {}
for _, s in Collectibles.Shards do
	byId[s.id] = s
end

function CollectibleService:Init(services)
	S = services
end

function CollectibleService:Start()
	local folder = Instance.new("Folder")
	folder.Name = "LumenShards"
	folder.Parent = Workspace
	for _, shard in Collectibles.Shards do
		local d = S.World.world.districtById[shard.district]
		local pos = Vector3.new(
			d.center[1] + shard.offset[1],
			d.elevation + shard.offset[2] + 2,
			d.center[2] + shard.offset[3]
		)
		local part = Kit.part({
			Name = shard.id,
			Size = Vector3.new(1.6, 3, 1.6),
			CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(45)),
			Color = Color3.fromRGB(100, 235, 255),
			Material = Enum.Material.Neon,
			CanCollide = false,
			Parent = folder,
			Tags = { "LumenShard", "Spinner" },
		})
		part:SetAttribute("ShardId", shard.id)
		part:SetAttribute("Hint", shard.hint)
		part:SetAttribute("NightOnly", shard.nightOnly == true)
		Kit.light(part, Color3.fromRGB(100, 235, 255), 12, 1.5)
		local prompt = Kit.prompt(part, "Collect", "Lumen Shard", 0.3, Collectibles.CollectRadius)
		prompt.Triggered:Connect(function(player)
			CollectibleService.collect(player, shard.id)
		end)
	end
end

function CollectibleService.collect(player: Player, shardId: string)
	local profile = S.Data.get(player)
	local shard = byId[shardId]
	if not profile or not shard then
		return
	end
	local d = profile.data
	if d.shards[shardId] then
		return
	end
	if shard.nightOnly and not S.World.isNight() then
		S.State.notify(
			player,
			{ kind = "info", title = "Too bright", text = "This shard only shows itself after dark." }
		)
		return
	end
	d.shards[shardId] = true
	d.stats.shards += 1
	S.Economy.applyReward(player, Collectibles.RewardPerShard, "collectible")
	for _, m in Collectibles.Milestones do
		if m.count == d.stats.shards then
			S.Economy.applyReward(player, m, "collectible")
			S.State.notify(
				player,
				{ kind = "milestone", title = m.count .. " shards!", text = "Milestone reward unlocked." }
			)
		end
	end
	S.State.notify(
		player,
		{ kind = "shard", title = "Lumen Shard " .. d.stats.shards .. "/30", text = shard.hint }
	)
	S.Quests.event(player, { type = "collect", district = shard.district })
	S.Quests.refresh(player)
	S.State.dirty(player)
end

return CollectibleService
