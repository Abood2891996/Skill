--!strict
-- Story characters and ambient townsfolk.
--  * Story NPCs stand at their locations with a Talk prompt -> QuestService dialogue.
--  * Townsfolk walk the sidewalks near players and greet them based on reputation.
--  Ambient walkers only move when a player is within range, so empty areas cost nothing.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Characters = require(ReplicatedStorage.Shared.Config.Story.Characters)
local Standing = require(ReplicatedStorage.Shared.Domain.Standing)
local Kit = require(script.Parent.Parent.World.Kit)

local NPCService = {}
local S: any
local folder: Folder
local AMBIENT_COUNT = 18
local ACTIVE_RANGE = 350

local function rig(name: string, outfit): Model
	local ok, model = pcall(function()
		local desc = Instance.new("HumanoidDescription")
		local body = Color3.fromRGB(outfit.body[1], outfit.body[2], outfit.body[3])
		desc.HeadColor = body
		desc.LeftArmColor = body
		desc.RightArmColor = body
		desc.TorsoColor = Color3.fromRGB(outfit.shirt[1], outfit.shirt[2], outfit.shirt[3])
		desc.LeftLegColor = Color3.fromRGB(outfit.pants[1], outfit.pants[2], outfit.pants[3])
		desc.RightLegColor = desc.LeftLegColor
		-- Varied proportions so crowds don't look cloned (HumanoidDescription scales).
		if outfit.scale then
			desc.HeightScale = outfit.scale.height
			desc.WidthScale = outfit.scale.width
			desc.DepthScale = outfit.scale.width
			desc.HeadScale = outfit.scale.head
			desc.BodyTypeScale = outfit.scale.bodyType
			desc.ProportionScale = outfit.scale.proportion
		end
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if ok and model then
		model.Name = name
		return model
	end
	-- Fallback: simple figure (should only happen if the engine call fails)
	local m = Instance.new("Model")
	m.Name = name
	local root =
		Kit.part({ Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), Transparency = 1, Parent = m })
	Kit.part({
		Name = "Torso",
		Size = Vector3.new(2, 3, 1),
		CFrame = root.CFrame,
		Color = Color3.fromRGB(outfit.shirt[1], outfit.shirt[2], outfit.shirt[3]),
		Parent = m,
	})
	Kit.part({
		Name = "Head",
		Size = Vector3.new(1.4, 1.4, 1.4),
		CFrame = root.CFrame * CFrame.new(0, 2.2, 0),
		Color = Color3.fromRGB(outfit.body[1], outfit.body[2], outfit.body[3]),
		Parent = m,
	})
	Instance.new("Humanoid").Parent = m
	m.PrimaryPart = root
	return m
end

local function nameplate(model: Model, title: string, subtitle: string)
	local head = model:FindFirstChild("Head") :: BasePart?
	if not head then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(200, 46)
	gui.StudsOffset = Vector3.new(0, 2.6, 0)
	gui.MaxDistance = 60
	gui.AlwaysOnTop = false
	local name = Instance.new("TextLabel")
	name.Size = UDim2.new(1, 0, 0.55, 0)
	name.BackgroundTransparency = 1
	name.Text = title
	name.Font = Enum.Font.GothamBold
	name.TextScaled = true
	name.TextColor3 = Color3.fromRGB(255, 230, 160)
	name.TextStrokeTransparency = 0.4
	name.Parent = gui
	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, 0, 0.4, 0)
	sub.Position = UDim2.fromScale(0, 0.58)
	sub.BackgroundTransparency = 1
	sub.Text = subtitle
	sub.Font = Enum.Font.Gotham
	sub.TextScaled = true
	sub.TextColor3 = Color3.fromRGB(220, 225, 235)
	sub.TextStrokeTransparency = 0.5
	sub.Parent = gui
	gui.Parent = head
end

local function say(model: Model, text: string)
	local head = model:FindFirstChild("Head") :: BasePart?
	if not head then
		return
	end
	local old = head:FindFirstChild("Speech")
	if old then
		old:Destroy()
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "Speech"
	gui.Size = UDim2.fromOffset(240, 60)
	gui.StudsOffset = Vector3.new(0, 4.6, 0)
	gui.MaxDistance = 50
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	label.TextColor3 = Color3.fromRGB(20, 22, 30)
	label.Font = Enum.Font.GothamMedium
	label.TextScaled = true
	label.Text = text
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = label
	label.Parent = gui
	gui.Parent = head
	task.delay(4, function()
		if gui.Parent then
			gui:Destroy()
		end
	end)
end

local function placeStoryNPCs()
	for id, npc in Characters.NPCs do
		local at = S.World.location(npc.location)
		if at then
			local model = rig(npc.name, npc.outfit)
			local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
			local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			-- Stand at their spot (inside their building), facing the doorway (-Z).
			local spot = npc.spot or { 0, -26 }
			local stand = at + Vector3.new(spot[1], 4.3 + (spot[3] or 0), spot[2])
			model:PivotTo(CFrame.lookAt(stand, stand + Vector3.new(0, 0, -10)))
			root.Anchored = true
			model:SetAttribute("NPC", id)
			model:AddTag("StoryNPC")
			nameplate(model, npc.name, npc.role)
			local prompt = Kit.prompt(root, "Talk", npc.name, 0, 12)
			prompt.Triggered:Connect(function(player)
				local dialogue = S.Quests.talk(player, id)
				if dialogue then
					S.Net.push(player, "Dialogue", dialogue)
					S.Quests.event(player, { type = "talk", npc = id })
				end
			end)
			model.Parent = folder
		end
	end
end

local function spawnAmbient()
	local nodes = S.World.world.sidewalkNodes
	local rng = S.World.rng()
	local palette =
		{ { 255, 220, 190 }, { 200, 150, 110 }, { 140, 95, 65 }, { 90, 60, 40 }, { 240, 200, 170 } }
	for i = 1, AMBIENT_COUNT do
		local body = palette[rng:range(1, #palette)]
		local outfit = {
			body = body,
			shirt = { rng:range(40, 250), rng:range(40, 250), rng:range(40, 250) },
			pants = { rng:range(20, 120), rng:range(20, 120), rng:range(40, 140) },
			scale = {
				height = 0.9 + rng:next() * 0.15,
				width = 0.85 + rng:next() * 0.2,
				head = 0.95 + rng:next() * 0.1,
				bodyType = rng:next() * 0.4,
				proportion = rng:next() * 0.5,
			},
		}
		local model = rig("Townsperson", outfit)
		local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
		humanoid.WalkSpeed = 7
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		model:PivotTo(CFrame.new(nodes[rng:range(1, #nodes)] + Vector3.new(0, 4, 0)))
		model.Parent = folder
		local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
		local prompt = Kit.prompt(root, "Say hi", "Townsperson", 0, 10)
		prompt.Triggered:Connect(function(player)
			local profile = S.Data.get(player)
			local tier = profile and Standing.repTier(profile.data.rep) or "Unknown"
			local lines = Characters.Ambient[tier] or Characters.Ambient.Unknown
			local line = lines[rng:range(1, #lines)]:gsub("{name}", player.DisplayName)
			say(model, line)
		end)
		model:SetAttribute("Ambient", i)
	end
end

function NPCService:Init(services)
	S = services
	folder = Instance.new("Folder")
	folder.Name = "NPCs"
	folder.Parent = Workspace
end

function NPCService:Start()
	placeStoryNPCs()
	spawnAmbient()
	local nodes = S.World.world.sidewalkNodes
	local rng = S.World.rng()
	task.spawn(function()
		while true do
			task.wait(3)
			local positions = {}
			for _, p in Players:GetPlayers() do
				local pos = S.Zone.rootPosition(p)
				if pos then
					table.insert(positions, pos)
				end
			end
			for _, model in folder:GetChildren() do
				if model:GetAttribute("Ambient") and model:IsA("Model") then
					local root = model.PrimaryPart
					local humanoid = model:FindFirstChildOfClass("Humanoid")
					if root and humanoid then
						local near = false
						for _, pos in positions do
							if (pos - root.Position).Magnitude < ACTIVE_RANGE then
								near = true
								break
							end
						end
						if near and humanoid.MoveDirection.Magnitude < 0.1 then
							-- stroll to a nearby sidewalk corner
							local best = nodes[rng:range(1, #nodes)]
							for _ = 1, 8 do
								local candidate = nodes[rng:range(1, #nodes)]
								if (candidate - root.Position).Magnitude < 180 then
									best = candidate
									break
								end
							end
							humanoid:MoveTo(best)
						elseif not near and #positions > 0 then
							-- Nobody around: reappear out of sight near a random player.
							local anchor = positions[rng:range(1, #positions)]
							for _ = 1, 10 do
								local candidate = nodes[rng:range(1, #nodes)]
								local d = (candidate - anchor).Magnitude
								if d > 120 and d < 260 then
									model:PivotTo(CFrame.new(candidate + Vector3.new(0, 4, 0)))
									break
								end
							end
						end
					end
				end
			end
		end
	end)
end

return NPCService
