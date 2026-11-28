--!strict
-- Conversation panel: NPC lines one at a time (tap / click / ButtonA to continue), then any
-- side missions the character offers.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local Net = require(ReplicatedStorage.Shared.Net)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)

local Dialogue = {}
local gui: ScreenGui
local panel: Frame?

local function close()
	if panel then
		panel:Destroy()
		panel = nil
	end
	ContextActionService:UnbindAction("HalcyonDialogue")
end

local function show(d)
	close()
	local p = C.panel({
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24),
		Size = UDim2.new(0.9, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 20,
	})
	C.new("UISizeConstraint", { Parent = p, MaxSize = Vector2.new(760, 1000) })
	C.padding(16).Parent = p
	C.list(Enum.FillDirection.Vertical, 8).Parent = p
	C.label(d.name, {
		Parent = p,
		Font = Theme.Fonts.Display,
		TextSize = 20,
		TextColor3 = Theme.Colors.Gold,
		LayoutOrder = 1,
		ZIndex = 21,
	})
	C.label(
		d.role,
		{ Parent = p, TextSize = 13, TextColor3 = Theme.Colors.TextDim, LayoutOrder = 2, ZIndex = 21 }
	)
	local line = C.label(
		"",
		{ Parent = p, TextSize = 18, LayoutOrder = 3, AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 21 }
	)
	local actions = C.new("Frame", {
		Parent = p,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 4,
	}, { C.list(Enum.FillDirection.Vertical, 6) })
	panel = p
	local index = 0
	local function nextLine()
		index += 1
		C.clear(actions)
		if index <= #d.lines then
			-- typewriter reveal
			local text = d.lines[index]
			line.Text = text
			line.MaxVisibleGraphemes = 0
			task.spawn(function()
				for i = 1, #text do
					if line.Parent == nil or line.Text ~= text then
						return
					end
					line.MaxVisibleGraphemes = i
					task.wait(0.012)
				end
				line.MaxVisibleGraphemes = -1
			end)
			C.button(
				if index < #d.lines or #d.offers > 0 then "Continue" else "Goodbye",
				nextLine,
				{ Parent = actions, ZIndex = 21 }
			)
			return
		end
		if #d.offers > 0 then
			line.Text = "I could use a hand with something..."
			line.MaxVisibleGraphemes = -1
			for _, offer in d.offers do
				local reward = offer.rewards
						and offer.rewards.cash
						and (" · " .. Format.cash(offer.rewards.cash))
					or ""
				C.button("Accept: " .. offer.title .. reward, function()
					Net.request("AcceptQuest", offer.id)
					close()
				end, { Parent = actions, ZIndex = 21, Color = Theme.Colors.Gold })
				C.label(offer.premise or "", {
					Parent = actions,
					TextSize = 13,
					TextColor3 = Theme.Colors.TextDim,
					AutomaticSize = Enum.AutomaticSize.Y,
					ZIndex = 21,
				})
			end
			C.button("Maybe later", close, {
				Parent = actions,
				ZIndex = 21,
				Color = Theme.Colors.PanelSoft,
				TextColor3 = Theme.Colors.Text,
			})
			d.offers = {}
			return
		end
		close()
	end
	nextLine()
	ContextActionService:BindAction("HalcyonDialogue", function(_, inputState)
		if inputState == Enum.UserInputState.Begin and panel then
			nextLine()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.ButtonA, Enum.KeyCode.Return)
end

-- Taxi rider small talk: the answer changes the tip.
local function rider(r)
	close()
	local p = C.panel({
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24),
		Size = UDim2.new(0.9, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 20,
	})
	C.new("UISizeConstraint", { Parent = p, MaxSize = Vector2.new(640, 1000) })
	C.padding(16).Parent = p
	C.list(Enum.FillDirection.Vertical, 8).Parent = p
	C.label(
		"Rider: " .. r.name,
		{
			Parent = p,
			Font = Theme.Fonts.Display,
			TextSize = 18,
			TextColor3 = Theme.Colors.Gold,
			LayoutOrder = 1,
			ZIndex = 21,
		}
	)
	C.label(
		'"' .. r.line .. '"',
		{ Parent = p, TextSize = 17, LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 21 }
	)
	panel = p
	for i, text in r.options do
		C.button(
			text,
			function()
				local ok, result = Net.request("RiderAnswer", i)
				C.clear(p)
				C.list(Enum.FillDirection.Vertical, 8).Parent = p
				if ok and result then
					C.label(
						result.name .. ': "' .. result.reply .. '"',
						{ Parent = p, TextSize = 17, AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 21 }
					)
					C.label(
						string.format("Tip multiplier x%.2f", result.tip),
						{ Parent = p, TextSize = 14, TextColor3 = Theme.Colors.Good, ZIndex = 21 }
					)
				end
				task.delay(3, function()
					if panel == p then
						close()
					end
				end)
			end,
			{
				Parent = p,
				LayoutOrder = 2 + i,
				ZIndex = 21,
				Color = if i == 1 then Theme.Colors.Lumen else Theme.Colors.PanelSoft,
				TextColor3 = if i == 1 then Theme.Colors.Ink else Theme.Colors.Text,
			}
		)
	end
	-- If ignored, it closes on its own; the base fare still applies.
	task.delay(15, function()
		if panel == p then
			close()
		end
	end)
end

function Dialogue.start(parent: ScreenGui)
	gui = parent
	Net.on("Dialogue", show)
	Net.on("Rider", rider)
end

return Dialogue
