--!strict
-- Player guidance, so nobody is ever lost:
--  * NEXT banner: always says the next step in plain words, with the distance.
--  * 3D guide arrow floating in front of you, pointing at the goal.
--  * 🚗 CAR button: brings your own car (or your free starter scooter) anywhere.
--  * Welcome screen with the controls for your device (shown once, reopen from Phone > Guide).
--  * Markers over people: yellow "!" = they're part of your mission, blue "?" = side mission.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)
local State = require(script.Parent.State)

local Guide = {}
local gui: ScreenGui
local banner: Frame
local bannerText: TextLabel
local bannerDist: TextLabel
local arrow: Model
local getObjective: () -> string? = function()
	return nil
end
local getTarget: () -> Vector3? = function()
	return nil
end
local welcome: Frame? = nil

local function isTouch(): boolean
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function root(): BasePart?
	local character = Players.LocalPlayer.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

function Guide.summonCar()
	local data = State.data
	local favourite = data and data.vehicles and data.vehicles.favourite or "scoot"
	local ok, err = Net.request("SpawnVehicle", favourite)
	if not ok and favourite ~= "scoot" then
		ok, err = Net.request("SpawnVehicle", "scoot")
	end
	State.Notify:Fire(
		if ok
			then {
				kind = "purchase",
				title = "Your ride is here",
				text = "Walk up to it and sit in the driver's seat.",
			}
			else { kind = "warn", title = "Car", text = tostring(err or "Try again on a road.") }
	)
end

------------------------------------------------------------------ welcome / controls
local CONTROLS_PC = {
	{ "W A S D", "Walk / drive" },
	{ "Space", "Jump · handbrake in a car" },
	{ "E (hold)", "Talk, enter, use things (when a prompt shows)" },
	{ "P", "Phone: missions, jobs, garage, homes, store" },
	{ "M", "Map" },
	{ "C", "Bring your car" },
	{ "K", "Photo mode" },
}
local CONTROLS_TOUCH = {
	{ "Left stick", "Walk / drive" },
	{ "Jump button", "Jump · handbrake in a car" },
	{ "Tap a prompt", "Talk, enter, use things" },
	{ "☰ PHONE", "Missions, jobs, garage, homes, store" },
	{ "M MAP", "Map (under the minimap)" },
	{ "🚗 CAR", "Bring your car" },
}

function Guide.showWelcome()
	if welcome then
		welcome:Destroy()
	end
	local overlay = C.new(
		"Frame",
		{
			Parent = gui,
			Name = "Welcome",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.4,
			ZIndex = 80,
		}
	)
	local panel = C.panel({
		Parent = overlay,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(560, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 81,
	})
	C.new("UISizeConstraint", { Parent = panel, MaxSize = Vector2.new(620, 900) })
	C.padding(20).Parent = panel
	C.list(Enum.FillDirection.Vertical, 8).Parent = panel
	C.label(
		"Welcome to Halcyon Bay!",
		{
			Parent = panel,
			Font = Theme.Fonts.Display,
			TextSize = 26,
			TextColor3 = Theme.Colors.Lumen,
			ZIndex = 82,
		}
	)
	C.label(
		"You just arrived on the last ferry with $500 and a mysterious postcard. Here's how to start:",
		{ Parent = panel, TextSize = 15, AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 82 }
	)
	for i, step in
		{
			"Follow the GOLD ARROW and the NEXT banner at the top - they always show your next step.",
			"People with a yellow ! have something for you. Walk up and press E to talk.",
			"Need wheels? Press 🚗 CAR, or take a FREE CAR at any green stand.",
			"Make money with jobs (Phone > Jobs). Buy cars, homes and style.",
		}
	do
		C.label(
			i .. ".  " .. step,
			{
				Parent = panel,
				TextSize = 15,
				AutomaticSize = Enum.AutomaticSize.Y,
				TextColor3 = Theme.Colors.Gold,
				ZIndex = 82,
			}
		)
	end
	C.label(
		"CONTROLS",
		{
			Parent = panel,
			Font = Theme.Fonts.Heading,
			TextSize = 14,
			TextColor3 = Theme.Colors.TextDim,
			ZIndex = 82,
		}
	)
	for _, row in (if isTouch() then CONTROLS_TOUCH else CONTROLS_PC) do
		local r = C.new(
			"Frame",
			{ Parent = panel, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), ZIndex = 82 }
		)
		C.label(
			row[1],
			{
				Parent = r,
				Size = UDim2.new(0.32, 0, 1, 0),
				Font = Theme.Fonts.Heading,
				TextSize = 14,
				TextColor3 = Theme.Colors.Lumen,
				ZIndex = 82,
				TextWrapped = false,
			}
		)
		C.label(
			row[2],
			{
				Parent = r,
				Position = UDim2.fromScale(0.34, 0),
				Size = UDim2.new(0.66, 0, 1, 0),
				TextSize = 14,
				ZIndex = 82,
			}
		)
	end
	C.button("Let's go!", function()
		overlay:Destroy()
		welcome = nil
		Net.request("GuideSeen")
	end, { Parent = panel, ZIndex = 82, Color = Theme.Colors.Lumen })
	welcome = overlay
end

------------------------------------------------------------------ NPC markers
local function updateMarkers()
	local data = State.data
	local folder = Workspace:FindFirstChild("NPCs")
	if not data or not folder then
		return
	end
	local wanted: { [string]: string } = {}
	for _, q in data.quests and data.quests.active or {} do
		for _, o in q.objectives do
			if o.type == "talk" and o.npc and o.progress < o.target then
				wanted[o.npc] = "!"
			end
		end
	end
	for _, id in data.offers or {} do
		if not wanted[id] then
			wanted[id] = "?"
		end
	end
	for _, model in folder:GetChildren() do
		local id = model:GetAttribute("NPC")
		local head = model:FindFirstChild("Head")
		if id and head then
			local mark = wanted[id]
			local gui_ = head:FindFirstChild("QuestMarker") :: BillboardGui?
			if mark and not gui_ then
				local bb = C.new(
					"BillboardGui",
					{
						Name = "QuestMarker",
						Parent = head,
						Size = UDim2.fromOffset(46, 56),
						StudsOffset = Vector3.new(0, 5.2, 0),
						AlwaysOnTop = true,
						MaxDistance = 400,
						LightInfluence = 0,
					}
				)
				C.label(
					mark,
					{
						Parent = bb,
						Name = "Mark",
						Size = UDim2.fromScale(1, 1),
						Font = Theme.Fonts.Display,
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Center,
						TextStrokeTransparency = 0,
						TextColor3 = if mark == "!" then Theme.Colors.Gold else Theme.Colors.Lumen,
					}
				)
			elseif mark and gui_ then
				local label = gui_:FindFirstChild("Mark") :: TextLabel?
				if label then
					label.Text = mark
					label.TextColor3 = if mark == "!" then Theme.Colors.Gold else Theme.Colors.Lumen
				end
			elseif not mark and gui_ then
				gui_:Destroy()
			end
		end
	end
end

------------------------------------------------------------------ 3D arrow
local function buildArrow(): Model
	local m = Instance.new("Model")
	m.Name = "GuideArrow"
	local shaft = C.new(
		"Part",
		{
			Name = "Shaft",
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Material = Enum.Material.Neon,
			Color = Theme.Colors.Gold,
			Size = Vector3.new(0.7, 0.4, 3.2),
			Transparency = 1,
			Parent = m,
		}
	)
	-- chevron head: two bars meeting at the tip
	for _, name in { "ArmL", "ArmR" } do
		C.new(
			"Part",
			{
				Name = name,
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				CastShadow = false,
				Material = Enum.Material.Neon,
				Color = Theme.Colors.Gold,
				Size = Vector3.new(0.7, 0.4, 2.2),
				Transparency = 1,
				Parent = m,
			}
		)
	end
	m.PrimaryPart = shaft
	m.Parent = Workspace
	return m
end

function Guide.start(parent: ScreenGui, objective: () -> string?, target: () -> Vector3?)
	gui = parent
	getObjective = objective
	getTarget = target

	-- NEXT banner
	banner = C.panel({
		Name = "NextBanner",
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 76),
		Size = UDim2.fromOffset(520, 46),
		BackgroundColor3 = Color3.fromRGB(30, 26, 12),
		BackgroundTransparency = 0.1,
	})
	C.stroke(Theme.Colors.Gold, 2, 0.1).Parent = banner
	C.padding(8).Parent = banner
	C.label(
		"NEXT",
		{
			Parent = banner,
			Size = UDim2.fromOffset(52, 30),
			Font = Theme.Fonts.Display,
			TextSize = 16,
			TextColor3 = Theme.Colors.Ink,
			BackgroundTransparency = 0,
			BackgroundColor3 = Theme.Colors.Gold,
			TextXAlignment = Enum.TextXAlignment.Center,
		}
	)
	bannerText = C.label(
		"",
		{
			Parent = banner,
			Position = UDim2.fromOffset(60, 0),
			Size = UDim2.new(1, -140, 1, 0),
			Font = Theme.Fonts.Heading,
			TextSize = 15,
			TextColor3 = Theme.Colors.Text,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextWrapped = false,
		}
	)
	bannerDist = C.label(
		"",
		{
			Parent = banner,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.new(0, 72, 1, 0),
			Font = Theme.Fonts.Display,
			TextSize = 16,
			TextColor3 = Theme.Colors.Gold,
			TextXAlignment = Enum.TextXAlignment.Right,
		}
	)

	-- 🚗 CAR button (next to the Phone button)
	C.button(
		"🚗  CAR",
		Guide.summonCar,
		{
			Parent = gui,
			Name = "CarButton",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -152, 0, 16),
			Size = UDim2.fromOffset(110, 48),
			Color = Theme.Colors.Good,
		}
	)
	ContextActionService:BindAction("HalcyonCar", function(_, inputState)
		if inputState == Enum.UserInputState.Begin then
			Guide.summonCar()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.C, Enum.KeyCode.ButtonX)

	arrow = buildArrow()
	RunService.RenderStepped:Connect(function()
		local r = root()
		local text = getObjective()
		local t = getTarget()
		bannerText.Text = text or "Explore Halcyon Bay"
		banner.Visible = welcome == nil
		local shaft = arrow.PrimaryPart :: BasePart
		local armL = arrow:FindFirstChild("ArmL") :: BasePart
		local armR = arrow:FindFirstChild("ArmR") :: BasePart
		local function show(visible: boolean)
			local tr = if visible then 0.15 else 1
			shaft.Transparency = tr
			armL.Transparency = tr
			armR.Transparency = tr
		end
		if not r or not t or r.Position.Y > 1000 then
			bannerDist.Text = ""
			show(false)
			return
		end
		local flat = Vector3.new(t.X - r.Position.X, 0, t.Z - r.Position.Z)
		local d = flat.Magnitude
		bannerDist.Text = string.format("%dm", math.floor(d * 0.28))
		if d < 30 then
			show(false)
			return
		end
		local dir = flat.Unit
		local origin = r.Position + Vector3.new(0, 4.5, 0) + dir * 6
		local cf = CFrame.lookAt(origin, origin + dir)
		shaft.CFrame = cf
		local tip = cf * CFrame.new(0, 0, -2.4)
		armL.CFrame = tip * CFrame.Angles(0, math.rad(35), 0) * CFrame.new(0, 0, 1.1)
		armR.CFrame = tip * CFrame.Angles(0, math.rad(-35), 0) * CFrame.new(0, 0, 1.1)
		show(true)
	end)

	-- markers refresh with state and as NPCs stream in
	State.Changed:Connect(updateMarkers)
	task.spawn(function()
		while true do
			task.wait(2)
			updateMarkers()
		end
	end)

	-- Welcome screen once (after the intro has played)
	local shown = false
	State.Changed:Connect(function(view)
		if
			view
			and not shown
			and view.tutorial
			and view.tutorial.introSeen
			and not view.tutorial.guideSeen
		then
			shown = true
			Guide.showWelcome()
		end
	end)
end

return Guide
