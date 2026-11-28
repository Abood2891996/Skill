--!strict
-- Always-on HUD: status card (cash, level, class, reputation), quest tracker, job panel,
-- toast notifications, district banner, live event banner and a waypoint beacon.
-- Layout adapts to touch screens (bigger targets, tracker moves above thumbsticks).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Util.Format)
local Districts = require(Shared.Config.Districts)
local Net = require(Shared.Net)
local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)
local State = require(script.Parent.State)

local HUD = {}
local player = Players.LocalPlayer
local gui: ScreenGui
local refs: { [string]: any } = {}
local trackedTarget: Vector3? = nil
local gpsOverride: Vector3? = nil -- set from the Phone ("GPS to start" etc.)
local objectiveText: string? = nil -- what the "NEXT" banner says
local districtName = {}
for _, d in Districts.List do
	districtName[d.id] = d
end

local function isTouch(): boolean
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function statusCard()
	local card = C.panel({
		Name = "Status",
		Parent = gui,
		Position = UDim2.fromOffset(16, 16),
		Size = UDim2.fromOffset(270, 112),
	})
	C.padding(12).Parent = card
	refs.cash = C.label("$0", {
		Parent = card,
		Font = Theme.Fonts.Display,
		TextSize = 28,
		TextColor3 = Theme.Colors.Gold,
		Size = UDim2.new(1, 0, 0, 32),
	})
	refs.tier = C.label(
		"Newcomer",
		{ Parent = card, Position = UDim2.fromOffset(0, 34), Font = Theme.Fonts.Heading, TextSize = 14 }
	)
	refs.rep = C.label("Unknown · 0 rep", {
		Parent = card,
		Position = UDim2.fromOffset(0, 52),
		TextSize = 13,
		TextColor3 = Theme.Colors.TextDim,
	})
	local bar = C.new("Frame", {
		Parent = card,
		Position = UDim2.fromOffset(0, 76),
		Size = UDim2.new(1, 0, 0, 10),
		BackgroundColor3 = Theme.Colors.Ink,
		BorderSizePixel = 0,
	}, { C.corner(UDim.new(1, 0)) })
	refs.xpFill = C.new("Frame", {
		Parent = bar,
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.Colors.Lumen,
		BorderSizePixel = 0,
	}, { C.corner(UDim.new(1, 0)) })
	refs.level = C.label("LVL 1", {
		Parent = card,
		Position = UDim2.new(0, 0, 0, 86),
		TextSize = 12,
		Font = Theme.Fonts.Heading,
		TextColor3 = Theme.Colors.Lumen,
	})
end

local function trackerPanel()
	local tracker = C.panel({
		Name = "Tracker",
		Parent = gui,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 120),
		Size = UDim2.fromOffset(300, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.2,
	})
	C.padding(12).Parent = tracker
	C.list(Enum.FillDirection.Vertical, 4).Parent = tracker
	refs.trackerTitle = C.label("", {
		Parent = tracker,
		Font = Theme.Fonts.Heading,
		TextSize = 15,
		TextColor3 = Theme.Colors.Gold,
		LayoutOrder = 1,
	})
	refs.trackerText = C.label(
		"",
		{ Parent = tracker, TextSize = 14, LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.Y }
	)
	refs.trackerObjectives = C.label("", {
		Parent = tracker,
		TextSize = 13,
		TextColor3 = Theme.Colors.TextDim,
		LayoutOrder = 3,
		AutomaticSize = Enum.AutomaticSize.Y,
		RichText = true,
	})
	refs.tracker = tracker
end

local function jobPanel()
	local panel = C.panel({
		Name = "Job",
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -110),
		Size = UDim2.fromOffset(420, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
	})
	C.padding(12).Parent = panel
	C.list(Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center).Parent = panel
	refs.jobTitle = C.label("", {
		Parent = panel,
		Font = Theme.Fonts.Heading,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = Theme.Colors.Lumen,
		LayoutOrder = 1,
	})
	refs.jobText = C.label("", {
		Parent = panel,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	refs.jobButtons = C.new("Frame", {
		Parent = panel,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 3,
	}, {
		C.new("UIGridLayout", {
			CellSize = UDim2.fromOffset(120, 44),
			CellPadding = UDim2.fromOffset(8, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
	})
	C.button("End shift", function()
		Net.request("EndShift")
	end, {
		Parent = panel,
		Size = UDim2.fromOffset(140, 36),
		Color = Theme.Colors.PanelSoft,
		TextColor3 = Theme.Colors.Text,
		LayoutOrder = 4,
	})
	refs.job = panel
end

local toastQueue = {}
local toastBusy = false
local KIND_COLOR = {
	pay = Theme.Colors.Gold,
	quest = Theme.Colors.Lumen,
	objective = Theme.Colors.Lumen,
	levelup = Theme.Colors.Gold,
	warn = Theme.Colors.Bad,
	purchase = Theme.Colors.Robux,
	shard = Theme.Colors.Lumen,
	event = Theme.Colors.Coral,
	news = Theme.Colors.Coral,
	social = Theme.Colors.Coral,
	stamp = Theme.Colors.Gold,
}

local function showNextToast()
	if toastBusy or #toastQueue == 0 then
		return
	end
	toastBusy = true
	local note = table.remove(toastQueue, 1)
	local accent = KIND_COLOR[note.kind] or Theme.Colors.Text
	local toast = C.panel({
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, -90),
		Size = UDim2.fromOffset(380, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	C.padding(12).Parent = toast
	C.list(Enum.FillDirection.Vertical, 2).Parent = toast
	C.new(
		"Frame",
		{ Parent = toast, Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = accent, BorderSizePixel = 0 }
	)
	C.label(
		tostring(note.title or ""),
		{ Parent = toast, Font = Theme.Fonts.Heading, TextSize = 17, TextColor3 = accent }
	)
	if note.text then
		C.label(tostring(note.text), { Parent = toast, TextSize = 14, AutomaticSize = Enum.AutomaticSize.Y })
	end
	C.tween(toast, { Position = UDim2.new(0.5, 0, 0, 16) })
	task.delay(if note.kind == "news" then 3.2 else 2.6, function()
		C.tween(toast, { Position = UDim2.new(0.5, 0, 0, -120) }).Completed:Wait()
		toast:Destroy()
		toastBusy = false
		showNextToast()
	end)
end

function HUD.objective(): string?
	if gpsOverride then
		return "Follow the GPS marker"
	end
	return objectiveText
end

function HUD.target(): Vector3?
	return gpsOverride or trackedTarget
end

function HUD.setGps(pos: Vector3?)
	gpsOverride = pos
end

function HUD.toast(note)
	if #toastQueue > 6 then
		table.remove(toastQueue, 1) -- never let toasts pile up into spam
	end
	table.insert(toastQueue, note)
	showNextToast()
end

local function banner(text: string, sub: string, color: Color3)
	local b = C.label(text, {
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.28),
		Size = UDim2.fromOffset(700, 60),
		Font = Theme.Fonts.Display,
		TextSize = 46,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = color,
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})
	local s = C.label(sub, {
		Parent = b,
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 24),
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = Theme.Colors.Text,
		TextTransparency = 1,
	})
	C.tween(b, { TextTransparency = 0, TextStrokeTransparency = 0.6 }, Theme.TweenSlow)
	C.tween(s, { TextTransparency = 0 }, Theme.TweenSlow)
	task.delay(2.6, function()
		C.tween(b, { TextTransparency = 1, TextStrokeTransparency = 1 }, Theme.TweenSlow)
		C.tween(s, { TextTransparency = 1 }, Theme.TweenSlow).Completed:Wait()
		b:Destroy()
	end)
end

local function eventBanner(e)
	if refs.event then
		refs.event:Destroy()
		refs.event = nil
	end
	if not e then
		return
	end
	local panel = C.panel({
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.fromOffset(360, 54),
		BackgroundColor3 = Color3.fromRGB(60, 20, 40),
	})
	C.padding(8).Parent = panel
	C.label(
		"LIVE · " .. e.name .. " · " .. (e.districtName or ""),
		{ Parent = panel, Font = Theme.Fonts.Heading, TextSize = 14, TextColor3 = Theme.Colors.Coral }
	)
	local timer = C.label("", {
		Parent = panel,
		Position = UDim2.fromOffset(0, 20),
		TextSize = 13,
		TextColor3 = Theme.Colors.TextDim,
	})
	refs.event = panel
	task.spawn(function()
		while refs.event == panel do
			timer.Text = e.description .. "  ·  " .. Format.duration(e.endsAt - Workspace:GetServerTimeNow())
			task.wait(1)
		end
	end)
	banner(e.name, e.description, Theme.Colors.Coral)
end

local function waypoint()
	local beacon = C.new("Part", {
		Name = "HalcyonWaypoint",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.one,
		Parent = Workspace,
	})
	local bb = C.new(
		"BillboardGui",
		{ Parent = beacon, Size = UDim2.fromOffset(120, 54), AlwaysOnTop = true, LightInfluence = 0 }
	)
	local icon = C.new("Frame", {
		Parent = bb,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = Theme.Colors.Gold,
		Rotation = 45,
	}, { C.corner(UDim.new(0, 4)), C.stroke(Theme.Colors.Ink, 2) })
	local dist = C.label("", {
		Parent = bb,
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 0, 22),
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Theme.Fonts.Heading,
		TextSize = 16,
		TextStrokeTransparency = 0.3,
	})
	-- Light pillar so targets are visible across the city
	local pillar = C.new("Part", {
		Name = "Pillar",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Material = Enum.Material.Neon,
		Color = Theme.Colors.Gold,
		Transparency = 0.65,
		Size = Vector3.new(2, 300, 2),
		Parent = beacon,
		CastShadow = false,
	})
	RunService.RenderStepped:Connect(function()
		local target = gpsOverride or trackedTarget
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not target or not root then
			bb.Enabled = false
			pillar.Transparency = 1
			return
		end
		bb.Enabled = true
		beacon.Position = target + Vector3.new(0, 6, 0)
		pillar.Position = target + Vector3.new(0, 150, 0)
		local d = (root.Position - target).Magnitude
		if gpsOverride and d < 40 then
			gpsOverride = nil
		end
		pillar.Transparency = if d < 60 then 1 else 0.7
		dist.Text = string.format("%dm", math.floor(d * 0.28))
		icon.BackgroundColor3 = if State.data
				and State.data.job
				and not State.data.job.waiting
			then Theme.Colors.Lumen
			else Theme.Colors.Gold
	end)
end

local function vec(p): Vector3?
	if typeof(p) == "Vector3" then
		return p
	elseif type(p) == "table" and p.x then
		return Vector3.new(p.x, p.y, p.z)
	end
	return nil
end

local function npcPosition(npcId: string): Vector3?
	local folder = Workspace:FindFirstChild("NPCs")
	if not folder then
		return nil
	end
	for _, m in folder:GetChildren() do
		if m:GetAttribute("NPC") == npcId and m:IsA("Model") then
			return m:GetPivot().Position
		end
	end
	return nil
end

local function refreshTracker(view)
	if not view then
		return
	end
	refs.cash.Text = Format.cash(view.cash)
	refs.tier.Text = view.tier.name
	refs.tier.TextColor3 = Color3.fromRGB(view.tier.color[1], view.tier.color[2], view.tier.color[3])
	refs.rep.Text =
		string.format("%s · %d rep · Net worth %s", view.repTier, view.rep, Format.shortCash(view.netWorth))
	refs.level.Text = string.format("LVL %d  ·  %d / %d XP", view.level, view.xpInto, view.xpNeed)
	C.tween(
		refs.xpFill,
		{ Size = UDim2.fromScale(if view.xpNeed > 0 then view.xpInto / view.xpNeed else 1, 1) }
	)

	-- Tracker shows the first main/side quest; job step takes priority for the waypoint.
	local quests = view.quests and view.quests.active or {}
	local q = quests[1]
	trackedTarget = nil
	if q then
		refs.tracker.Visible = true
		refs.trackerTitle.Text = string.upper(q.kind)
			.. (if q.chapter then " · CHAPTER " .. q.chapter else "")
			.. " · "
			.. q.title
		refs.trackerText.Text = q.text
		objectiveText = q.text
		local lines = {}
		for _, o in q.objectives do
			local done = o.progress >= o.target
			local label = o.label
				or (if o.target > 1 then string.format("%d / %d", o.progress, o.target) else "")
			if o.type == "earn" then
				label = string.format("%s / %s", Format.cash(o.progress), Format.cash(o.target))
			end
			if label ~= "" then
				table.insert(lines, (if done then "<font color='#6EE196'>✔</font> " else "• ") .. label)
			end
			if not done and not trackedTarget then
				if o.location and State.locations[o.location] then
					trackedTarget = State.locations[o.location]
				elseif o.npc then
					trackedTarget = npcPosition(o.npc)
				elseif o.target_id then
					local prop = Workspace:FindFirstChild(o.target_id, true)
					if prop and prop:IsA("BasePart") then
						trackedTarget = prop.Position
					end
				end
			end
		end
		refs.trackerObjectives.Text = table.concat(lines, "\n")
	else
		refs.tracker.Visible = false
		objectiveText = "Open the Phone and pick a job, a race or a side mission"
	end
	local job = view.job
	if job and job.step and job.step.pos and not job.waiting then
		trackedTarget = vec(job.step.pos)
		local labels = {
			goto = "Drive to the job marker",
			deliver = "Deliver to the marker (faster = bigger tip)",
			hold = "Hold the prompt at the marker",
			sequence = "Do the order at the stations",
		}
		objectiveText = (job.name or "Job") .. ": " .. (labels[job.step.kind] or "Follow the marker")
	end
end

local function refreshJob(job)
	if not job then
		refs.job.Visible = false
		return
	end
	refs.job.Visible = true
	refs.jobTitle.Text = job.name
		.. (if job.total > 0 then string.format("  ·  step %d/%d", job.index, job.total) else "")
	C.clear(refs.jobButtons)
	local step = job.step
	if job.waiting or not step then
		refs.jobText.Text = "Next task incoming..."
		return
	end
	if step.kind == "goto" then
		refs.jobText.Text = "Head to the marker."
	elseif step.kind == "deliver" then
		refs.jobText.Text = "Deliver to the marker - faster means a bigger tip!"
	elseif step.kind == "hold" then
		refs.jobText.Text = string.format(
			"%s: hold the prompt for %.1fs%s",
			step.label or "Work",
			step.seconds or 0,
			if step.repeatLeft and step.repeatLeft > 1
				then string.format(" (%d left)", step.repeatLeft)
				else ""
		)
	elseif step.kind == "sequence" then
		local order = {}
		for i, s in step.order or {} do
			table.insert(order, if i < (step.cursor or 1) then "✔ " .. s else s)
		end
		refs.jobText.Text = "Order: " .. table.concat(order, "  →  ")
		if job.jobId == "mechanic" then
			for _, station in step.stations or {} do
				C.button(station, function()
					Net.request("JobStation", station)
				end, { Parent = refs.jobButtons })
			end
		else
			refs.jobText.Text ..= "\nUse the café stations in order."
		end
	end
	if State.data then
		State.data.job = job
		refreshTracker(State.data)
	end
end

function HUD.start(parent: ScreenGui)
	gui = parent
	statusCard()
	trackerPanel()
	jobPanel()
	waypoint()
	if isTouch() then
		refs.tracker.Position = UDim2.new(1, -16, 0, 70)
		refs.job.Position = UDim2.new(0.5, 0, 1, -170)
	end
	State.Changed:Connect(refreshTracker)
	State.Notify:Connect(HUD.toast)
	State.JobChanged:Connect(refreshJob)
	State.EventChanged:Connect(eventBanner)
	State.DistrictChanged:Connect(function(id)
		local d = districtName[id]
		if d then
			banner(d.name:upper(), d.tagline, Theme.Colors.Lumen)
		end
	end)
	-- Re-resolve NPC/prop targets as streaming brings them in.
	task.spawn(function()
		while true do
			task.wait(2)
			if State.data then
				refreshTracker(State.data)
			end
		end
	end)
end

return HUD
