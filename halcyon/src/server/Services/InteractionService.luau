--!strict
-- Story props, the Spire elevators, the Undercity hatch, the telescope and other world
-- interactions. Prompts are server-side, so `Triggered` is trustworthy (the engine checks
-- distance), but we still check story progress before allowing gated moves.
local CollectionService = game:GetService("CollectionService")

local InteractionService = {}
local S: any

local function teleport(player: Player, pos: Vector3)
	-- With StreamingEnabled, load the destination first so the player never falls through.
	pcall(function()
		player:RequestStreamAroundAsync(pos, 6)
	end)
	local character = player.Character
	if character and character.PrimaryPart then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.SeatPart then
			humanoid.Sit = false
			task.wait()
		end
		character:PivotTo(CFrame.new(pos + Vector3.new(0, 4, 0)))
	end
end
InteractionService.teleport = teleport

local function storyReady(player: Player, questId: string, stage: number?): boolean
	local profile = S.Data.get(player)
	if not profile then
		return false
	end
	local q = profile.data.quests
	if q.completed[questId] then
		return true
	end
	local active = q.active[questId]
	return active ~= nil and (stage == nil or active.stage >= stage)
end

local function bind(tag: string, fn: (Player, Instance) -> ())
	local function hook(part: Instance)
		local prompt = part:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.Triggered:Connect(function(player)
				fn(player, part)
			end)
		end
	end
	for _, p in CollectionService:GetTagged(tag) do
		hook(p)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(hook)
end

function InteractionService:Init(services)
	S = services
end

function InteractionService:Start()
	bind("StoryProp", function(player, part)
		local id = part:GetAttribute("PropId")
		if id == "undercity_hatch" then
			if not storyReady(player, "ch4_hatch", 2) then
				S.State.notify(player, {
					kind = "info",
					title = "Sealed",
					text = "Rusted shut. Someone must know where the key is.",
				})
				return
			end
			S.Quests.event(player, { type = "interact", target = id })
			teleport(player, S.World.location("undercity_arrival"))
			S.State.notify(
				player,
				{ kind = "story", title = "The Undercity", text = "What the Blackout buried." }
			)
			return
		end
		if id == "ledger_book" then
			S.Net.push(player, "Cutscene", "ledger")
		elseif id == "second_ledger" then
			S.Net.push(player, "Cutscene", "second_ledger")
		end
		S.Quests.event(player, { type = "interact", target = id })
	end)

	bind("UndercityExit", function(player)
		teleport(player, S.World.location("undercity_gate") + Vector3.new(12, 0, 0))
	end)

	bind("SpireElevator", function(player)
		if not storyReady(player, "ch5_ascent") then
			S.State.notify(player, {
				kind = "info",
				title = "Restricted",
				text = "The rooftop is closed. (Unlocks in Chapter 5.)",
			})
			return
		end
		teleport(player, S.World.location("spire_roof"))
	end)
	bind("SpireElevatorDown", function(player)
		teleport(player, S.World.location("spire_lobby") + Vector3.new(0, 0, -40))
	end)

	-- Velvet Lounge: VIP pass or Halcyon Insider subscription (perk "vip_lounge").
	bind("VipDoor", function(player)
		if S.Monetization.hasPerk(player, "vip_lounge") then
			teleport(player, S.World.location("vip_inside"))
			S.State.notify(
				player,
				{ kind = "social", title = "Velvet Lounge", text = "Welcome in. The good sofas are yours." }
			)
		else
			S.State.notify(
				player,
				{
					kind = "info",
					title = "Members only",
					text = "The Velvet Lounge is for Halcyon VIP and Insider members.",
				}
			)
			S.Net.push(player, "OpenPhone", "store")
		end
	end)
	bind("VipExit", function(player)
		teleport(player, S.World.location("vip_outside"))
	end)

	bind("Telescope", function(player)
		S.Net.push(player, "Telescope", S.World.location("spire_lobby"))
	end)

	bind("DealershipKiosk", function(player)
		S.Net.push(player, "OpenPhone", "garage")
	end)
	bind("PaintBooth", function(player)
		S.Net.push(player, "OpenPhone", "garage")
	end)
end

return InteractionService
