--!strict
-- Trade window. Your tradeable cars are toggles; any change un-readies both sides; a
-- 5-second countdown runs when both are ready. The server decides everything.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Net = require(Shared.Net)
local Vehicles = require(Shared.Config.Vehicles)
local TradeEngine = require(Shared.Domain.TradeEngine)
local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)
local State = require(script.Parent.State)

local Trade = {}
local gui: ScreenGui
local panel: Frame?
local current: any = nil
local receivedAt = 0
local countdown: TextLabel?

local names = {}
local defs = {}
for _, v in Vehicles.List do
	names[v.id] = v.name
	defs[v.id] = v
end

local function close()
	if panel then
		panel:Destroy()
		panel = nil
		countdown = nil
	end
end

local function render()
	close()
	local t = current
	if not t then
		return
	end
	local p = C.panel({
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(520, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 30,
	})
	C.padding(16).Parent = p
	C.list(Enum.FillDirection.Vertical, 8).Parent = p
	C.label("Trading with " .. t.with, { Parent = p, Font = Theme.Fonts.Display, TextSize = 20, ZIndex = 31 })
	C.label(
		"Vehicles only. Check both offers carefully - any change resets Ready.",
		{
			Parent = p,
			TextSize = 13,
			TextColor3 = Theme.Colors.TextDim,
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 31,
		}
	)
	local theirs = {}
	for _, id in t.theirs do
		table.insert(theirs, names[id] or id)
	end
	C.label(
		"They give: "
			.. (if #theirs > 0 then table.concat(theirs, ", ") else "nothing yet")
			.. (if t.theirReady then "  ✓ READY" else ""),
		{
			Parent = p,
			Font = Theme.Fonts.Heading,
			TextSize = 15,
			TextColor3 = Theme.Colors.Gold,
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 31,
		}
	)
	C.label(
		"You give (tap to add/remove):",
		{ Parent = p, Font = Theme.Fonts.Heading, TextSize = 15, ZIndex = 31 }
	)
	local grid = C.new(
		"Frame",
		{
			Parent = p,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		},
		{
			C.new(
				"UIGridLayout",
				{ CellSize = UDim2.fromOffset(150, 40), CellPadding = UDim2.fromOffset(6, 6) }
			),
		}
	)
	local mine = {}
	for _, id in t.mine do
		mine[id] = true
	end
	local owned = State.data and State.data.vehicles.owned or {}
	for id in owned do
		if TradeEngine.tradeable(defs[id]) then
			C.button(
				(if mine[id] then "✓ " else "") .. (names[id] or id),
				function()
					local list = {}
					for other in mine do
						if other ~= id then
							table.insert(list, other)
						end
					end
					if not mine[id] then
						table.insert(list, id)
					end
					Net.request("TradeOffer", table.concat(list, ","))
				end,
				{
					Parent = grid,
					TextSize = 13,
					ZIndex = 31,
					Color = if mine[id] then Theme.Colors.Gold else Theme.Colors.PanelSoft,
					TextColor3 = if mine[id] then Theme.Colors.Ink else Theme.Colors.Text,
				}
			)
		end
	end
	countdown = C.label(
		"",
		{ Parent = p, Font = Theme.Fonts.Display, TextSize = 18, TextColor3 = Theme.Colors.Good, ZIndex = 31 }
	)
	C.button(if t.myReady then "Not ready" else "Ready", function()
		Net.request("TradeReady", not t.myReady)
	end, { Parent = p, ZIndex = 31, Color = if t.myReady then Theme.Colors.PanelSoft else Theme.Colors.Good })
	C.button("Cancel trade", function()
		Net.request("TradeCancel")
	end, { Parent = p, ZIndex = 31, Color = Theme.Colors.Bad })
	panel = p
end

local function request(r)
	local p = C.panel({
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 150),
		Size = UDim2.fromOffset(360, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 30,
	})
	C.padding(14).Parent = p
	C.list(Enum.FillDirection.Vertical, 8).Parent = p
	C.label(
		r.from .. " wants to trade vehicles.",
		{
			Parent = p,
			Font = Theme.Fonts.Heading,
			TextSize = 16,
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 31,
		}
	)
	C.button("Accept", function()
		p:Destroy()
		Net.request("TradeRespond", true)
	end, { Parent = p, ZIndex = 31, Color = Theme.Colors.Good })
	C.button("Decline", function()
		p:Destroy()
		Net.request("TradeRespond", false)
	end, { Parent = p, ZIndex = 31, Color = Theme.Colors.PanelSoft, TextColor3 = Theme.Colors.Text })
	task.delay(30, function()
		if p.Parent then
			p:Destroy()
		end
	end)
end

function Trade.start(parent: ScreenGui)
	gui = parent
	Net.on("Trade", function(t)
		current = t
		receivedAt = os.clock()
		render()
	end)
	Net.on("TradeRequest", request)
	RunService.RenderStepped:Connect(function()
		if countdown and current then
			if current.state == "confirming" and current.confirmIn then
				countdown.Text = string.format(
					"Trading in %.1fs...",
					math.max(0, current.confirmIn - (os.clock() - receivedAt))
				)
			else
				countdown.Text = if current.myReady then "Waiting for them..." else ""
			end
		end
	end)
end

return Trade
