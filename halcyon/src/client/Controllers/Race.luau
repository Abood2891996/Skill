--!strict
-- Race HUD: lobby/countdown/timer panel and a glowing ring at the next checkpoint.
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)

local Race = {}
local panel: Frame
local title: TextLabel
local info: TextLabel
local big: TextLabel
local ring: BasePart
local state: any = nil
local receivedAt = 0

local function nextCheckpoint(): Vector3?
	if not state or not state.checkpoints then
		return nil
	end
	local c = state.checkpoints[math.min(state.cp + 1, #state.checkpoints)]
	if state.state ~= "running" then
		c = state.checkpoints[1]
	end
	return c and Vector3.new(c[1], c[2], c[3])
end

function Race.active(): boolean
	return state ~= nil
end

function Race.start(gui: ScreenGui)
	panel = C.panel({
		Name = "Race",
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 80),
		Size = UDim2.fromOffset(320, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
	})
	C.padding(12).Parent = panel
	C.list(Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Center).Parent = panel
	title = C.label(
		"",
		{
			Parent = panel,
			Font = Theme.Fonts.Heading,
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = Theme.Colors.Coral,
			LayoutOrder = 1,
		}
	)
	big = C.label(
		"",
		{
			Parent = panel,
			Font = Theme.Fonts.Display,
			TextSize = 40,
			Size = UDim2.new(1, 0, 0, 46),
			TextXAlignment = Enum.TextXAlignment.Center,
			LayoutOrder = 2,
		}
	)
	info = C.label(
		"",
		{
			Parent = panel,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = Theme.Colors.TextDim,
			LayoutOrder = 3,
		}
	)
	C.button(
		"Leave race",
		function()
			Net.request("LeaveRace")
		end,
		{
			Parent = panel,
			Size = UDim2.fromOffset(140, 36),
			Color = Theme.Colors.PanelSoft,
			TextColor3 = Theme.Colors.Text,
			LayoutOrder = 4,
		}
	)

	ring = C.new(
		"Part",
		{
			Name = "RaceCheckpoint",
			Shape = Enum.PartType.Cylinder,
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Material = Enum.Material.Neon,
			Color = Theme.Colors.Coral,
			Transparency = 1,
			Size = Vector3.new(1, 60, 60),
			CastShadow = false,
			Parent = Workspace,
		}
	)

	Net.on("RaceState", function(s)
		state = s
		receivedAt = os.clock()
		panel.Visible = s ~= nil
		if s and s.finishedTime then
			big.Text = string.format("%.2fs", s.finishedTime)
			info.Text = if s.place then "Finished #" .. s.place else "Finished!"
			task.delay(4, function()
				if state == s then
					state = nil
					panel.Visible = false
				end
			end)
		end
	end)

	RunService.RenderStepped:Connect(function()
		local target = nextCheckpoint()
		if target and state and not state.finishedTime then
			ring.Transparency = 0.45
			ring.CFrame = CFrame.new(target + Vector3.new(0, 14, 0)) * CFrame.Angles(0, 0, math.rad(90))
		else
			ring.Transparency = 1
		end
		if not state or state.finishedTime then
			return
		end
		local since = os.clock() - receivedAt
		title.Text = state.name
			.. "  ·  "
			.. state.racers
			.. " racer"
			.. (if state.racers == 1 then "" else "s")
		if state.state == "lobby" then
			big.Text = string.format("%d", math.ceil(math.max(0, (state.lobbyIn or 0) - since)))
			info.Text = "Waiting for racers... stay at the start line"
		elseif state.state == "countdown" then
			local left = math.max(0, (state.startIn or 0) - since)
			big.Text = if left > 0.05 then tostring(math.ceil(left)) else "GO!"
			info.Text = "Get ready!"
		elseif state.state == "running" then
			big.Text = string.format("%.1fs", (state.elapsed or 0) + since)
			info.Text = string.format("Checkpoint %d / %d", state.cp, state.total - 1)
		end
	end)
end

return Race
