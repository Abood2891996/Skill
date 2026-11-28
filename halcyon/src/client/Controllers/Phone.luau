--!strict
-- The Halcyon Phone: one menu for everything. Opens with P, the phone button, or
-- ButtonY on a gamepad. Every action is a server request; the UI only shows results.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Net = require(Shared.Net)
local Format = require(Shared.Util.Format)
local Jobs = require(Shared.Config.Jobs)
local Vehicles = require(Shared.Config.Vehicles)
local Properties = require(Shared.Config.Properties)
local Products = require(Shared.Config.Products)
local Status = require(Shared.Config.Status)
local Cosmetics = require(Shared.Config.Cosmetics)
local Collectibles = require(Shared.Config.Collectibles)
local Races = require(Shared.Config.Races)
local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)
local State = require(script.Parent.State)
local MapView = require(script.Parent.MapView)
local PhotoMode = require(script.Parent.PhotoMode)
local DistrictsConfig = require(Shared.Config.Districts)

local Phone = {}
local gui: ScreenGui
local root: Frame
local content: ScrollingFrame
local tabButtons: { [string]: TextButton } = {}
local currentTab = "missions"
local focusId: string? = nil
local isOpen = false
local toast: (any) -> () = function(_note) end
local setGps: (Vector3?) -> () = function(_pos) end
local openHouseCache: { t: number, list: { any } }? = nil

local TABS = {
	{ id = "guide", label = "Guide" },
	{ id = "missions", label = "Missions" },
	{ id = "map", label = "Map" },
	{ id = "jobs", label = "Jobs" },
	{ id = "garage", label = "Garage" },
	{ id = "homes", label = "Homes" },
	{ id = "store", label = "Store" },
	{ id = "me", label = "Me" },
}

local function request(action: string, ...: any)
	local ok, result = Net.request(action, ...)
	if not ok then
		toast({ kind = "warn", title = "Can't do that", text = tostring(result or "Try again.") })
	end
	return ok, result
end

local function header(text: string, sub: string?)
	local f = C.new("Frame", {
		Parent = content,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, { C.list(Enum.FillDirection.Vertical, 2) })
	C.label(text, { Parent = f, Font = Theme.Fonts.Display, TextSize = 22 })
	if sub then
		C.label(sub, {
			Parent = f,
			TextSize = 14,
			TextColor3 = Theme.Colors.TextDim,
			AutomaticSize = Enum.AutomaticSize.Y,
		})
	end
end

local function row(parent: Instance): Frame
	return C.new(
		"Frame",
		{ Parent = parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44), LayoutOrder = 10 },
		{ C.list(Enum.FillDirection.Horizontal, 8) }
	)
end

local function itemCard(title: string, body: string, accent: Color3?)
	local card = C.card(content)
	C.padding(12).Parent = card
	C.list(Enum.FillDirection.Vertical, 4).Parent = card
	C.label(title, {
		Parent = card,
		Font = Theme.Fonts.Heading,
		TextSize = 17,
		TextColor3 = accent or Theme.Colors.Text,
		LayoutOrder = 1,
	})
	C.label(body, {
		Parent = card,
		TextSize = 14,
		TextColor3 = Theme.Colors.TextDim,
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	return card
end

local function rewardText(r): string
	if not r then
		return ""
	end
	local parts = {}
	if r.cash then
		table.insert(parts, Format.cash(r.cash))
	end
	if r.xp then
		table.insert(parts, r.xp .. " XP")
	end
	if r.rep then
		table.insert(parts, r.rep .. " rep")
	end
	if r.title then
		table.insert(parts, "Title: " .. (Status.Titles[r.title] or r.title))
	end
	return table.concat(parts, " · ")
end

------------------------------------------------------------------------ TABS
local render: { [string]: (any) -> () } = {}

render.missions = function(view)
	local story = view.quests.story
	header("Missions", string.format("The Lumen Ledger · story %d/%d complete", story.done, story.total))
	for _, q in view.quests.active do
		local card = itemCard(
			(if q.chapter then "Ch." .. q.chapter .. "  " else string.upper(q.kind) .. "  ") .. q.title,
			(q.premise and q.premise .. "\n\n" or "") .. "▶ " .. q.text,
			if q.kind == "main" then Theme.Colors.Gold else Theme.Colors.Lumen
		)
		C.label(
			"Reward: " .. rewardText(q.rewards),
			{ Parent = card, TextSize = 13, TextColor3 = Theme.Colors.Good, LayoutOrder = 3 }
		)
		for _, o in q.objectives do
			if o.type == "choice" and o.options then
				for i, option in o.options do
					C.button(option.label, function()
						request("Choose", o.choiceId, option.id)
					end, {
						Parent = card,
						LayoutOrder = 4 + i,
						Color = if i == 1 then Theme.Colors.Lumen else Theme.Colors.Coral,
					})
				end
			end
		end
		if q.kind == "side" then
			C.button("Abandon", function()
				request("AbandonQuest", q.id)
			end, {
				Parent = card,
				LayoutOrder = 20,
				Size = UDim2.fromOffset(120, 36),
				Color = Theme.Colors.PanelSoft,
				TextColor3 = Theme.Colors.TextDim,
			})
		end
	end
	local nextStamp = view.stamps.next
	itemCard(
		"Ledger Stamps · " .. view.stamps.count,
		if nextStamp
			then string.format(
				"Next reward at %d stamps. One stamp per day you play - missing a day never resets your stamps.",
				nextStamp.stamps
			)
			else "All stamp rewards collected!",
		Theme.Colors.Gold
	)
	itemCard(
		"Lumen Shards · " .. view.shardCount .. "/30",
		"Hidden across the bay. Hints appear when you collect one. Milestones at 10, 20 and 30.",
		Theme.Colors.Lumen
	)
end

-- What should I do now? Suggestions from the player's real progress.
local function suggestions(view): { string }
	local out = {}
	local jobsDone = view.jobsDone or 0
	local ownedCars = 0
	for id in view.vehicles.owned do
		if id ~= "scoot" then
			ownedCars += 1
		end
	end
	local bestHome = 1
	for id in view.properties.owned do
		for _, p in Properties.List do
			if p.id == id then
				bestHome = math.max(bestHome, p.tier)
			end
		end
	end
	local q = view.quests.active[1]
	if q then
		table.insert(out, "⭐  Story: " .. q.text .. " (follow the gold arrow)")
	end
	if jobsDone == 0 then
		table.insert(out, "💼  Earn your first money: Phone > Jobs > SwiftBox Courier > Start shift.")
	end
	if ownedCars == 0 then
		table.insert(
			out,
			if view.cash >= 3500
				then "🚗  You can afford your first car! Phone > Garage > Pebble Hatch ($3,500)."
				else "🚗  Press 🚗 CAR for your free scooter, or take a FREE CAR at a green stand."
		)
	end
	if bestHome <= 1 then
		table.insert(
			out,
			if view.cash >= 15000
				then "🏠  Buy a real home: Phone > Homes > Maple Row Cottage ($15,000)."
				else "🏠  Save $15,000 for a Maple Row Cottage. Your free Ferry Loft is on the map."
		)
	end
	if view.shardCount == 0 then
		table.insert(out, "💎  Look for glowing cyan Lumen Shards hidden around the city ($750 each).")
	end
	if not view.races or next(view.races) == nil then
		table.insert(out, "🏁  Try a race: Phone > Jobs > Races (drive your own car to the start).")
	end
	table.insert(out, "🗺  Open the map (M) to see every place - tap one to set your GPS.")
	return out
end

render.guide = function(view)
	header("Guide", "Everything you need to know. Reopen this any time.")
	itemCard("What should I do now?", table.concat(suggestions(view), "\n\n"), Theme.Colors.Gold)
	itemCard(
		"Getting around",
		"• Follow the GOLD ARROW and the NEXT banner - they always point at your next goal.\n• 🚗 CAR (or C) brings your car anywhere on a road. Green FREE CAR stands give anyone a car.\n• Boats launch at Lumen Marina and the Coral Boardwalk.\n• Buildings with a glowing gold doorway can be entered.",
		Theme.Colors.Lumen
	)
	itemCard(
		"Making money",
		"• Jobs (Phone > Jobs): courier, taxi, firefighter, paramedic, mechanic, barista. Faster and cleaner work pays more; co-op jobs pay a crew bonus.\n• Missions, races, events and Lumen Shards all pay too.\n• Shops and the café sell treats that boost XP for 10 minutes.",
		Theme.Colors.Good
	)
	itemCard(
		"Status",
		"• Class (Newcomer → Legend) comes from your net worth: cash + the cars and homes you own.\n• Reputation only comes from playing: jobs, events, helping others, Open House likes.\n• Both show on your nameplate.",
		Theme.Colors.Coral
	)
	itemCard(
		"People",
		"• Yellow ! over someone = they're part of your mission. Blue ? = they have a side mission.\n• Press E (or tap) to talk.\n• Phone > Me: crews, trading and visiting homes.",
		Theme.Colors.Text
	)
	C.button(
		"Show the welcome screen again",
		function()
			Phone.close()
			local guide = require(script.Parent.Guide)
			guide.showWelcome()
		end,
		{
			Parent = content,
			Size = UDim2.new(1, -8, 0, 44),
			Color = Theme.Colors.PanelSoft,
			TextColor3 = Theme.Colors.Text,
		}
	)
end

render.map = function(_view)
	header(
		"Halcyon Bay",
		"Tap a white dot to set GPS. Gold outlines = booming districts. Coral diamond = live event."
	)
	local holder = C.new("Frame", {
		Parent = content,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	MapView.render(holder, 560, function(id)
		local p = State.locations[id]
		if p then
			setGps(p)
			toast({
				kind = "info",
				title = "GPS set",
				text = (DistrictsConfig.Locations[id] and DistrictsConfig.Locations[id].label) or id,
			})
			Phone.close()
		end
	end)
	local cup = State.cup or {}
	local lines = {}
	for i, s in cup do
		if i <= 8 then
			local d
			for _, dd in DistrictsConfig.List do
				if dd.id == s.district then
					d = dd
				end
			end
			table.insert(lines, string.format("%d. %s  %d pts", i, d and d.name or s.district, s.points))
		end
	end
	itemCard(
		"District Cup (this week)",
		(if #lines > 0 then table.concat(lines, "\n") else "No points yet this week.")
			.. "\nYou represent the district of your home. Jobs, events and races earn points; the winner's residents get $10,000.",
		Theme.Colors.Gold
	)
end

render.jobs = function(view)
	header("Jobs", "Pick a shift. Your job vehicle is provided. Co-op jobs pay a crew bonus.")
	for _, job in Jobs.List do
		local record = view.jobs[job.id]
		local level = record and record.level or 1
		local perks = {}
		for lvl, perk in job.levelPerks or {} do
			table.insert(perks, string.format("L%d: %s", lvl, perk))
		end
		table.sort(perks)
		local card = itemCard(
			string.format("%s  ·  Level %d", job.name, level),
			job.description
				.. string.format(
					"\nBase pay %s per task%s.\n%s",
					Format.cash(job.basePay),
					if job.coop then " · Co-op" else "",
					table.concat(perks, "  ·  ")
				),
			Theme.Colors.Lumen
		)
		local active = view.job and view.job.jobId == job.id
		C.button(if active then "On shift" else "Start shift", function()
			if not active and request("StartShift", job.id) then
				Phone.close()
			end
		end, {
			Parent = card,
			LayoutOrder = 5,
			Color = if active then Theme.Colors.PanelSoft else Theme.Colors.Lumen,
		})
	end

	header("Races", "Drive your own vehicle to the start line, then join. Others can join in the lobby.")
	for _, race in Races.List do
		local record = view.races and view.races[race.id]
		local best = if record and record.best > 0
			then string.format("Best %.2fs", record.best)
			else "No time yet"
		local medal = if record and record.gold then "  🥇" else ""
		local card = itemCard(
			race.name .. medal,
			string.format(
				"%s\n%s · Gold %ds · %s",
				race.description,
				best,
				race.gold,
				if race.kind == "boat" then "Boats" else "Cars & bikes"
			),
			Theme.Colors.Coral
		)
		local r = row(card)
		C.button("GPS to start", function()
			local c = race.checkpoints[1]
			setGps(Vector3.new(c[1], c[2], c[3]))
			Phone.close()
		end, {
			Parent = r,
			Size = UDim2.fromOffset(140, 44),
			Color = Theme.Colors.PanelSoft,
			TextColor3 = Theme.Colors.Text,
		})
		C.button("Join race", function()
			if request("JoinRace", race.id) then
				Phone.close()
			end
		end, { Parent = r, Size = UDim2.fromOffset(140, 44), Color = Theme.Colors.Coral })
	end
end

render.garage = function(view)
	header("Garage", "Summon owned vehicles anywhere on the road. Boats launch from marinas.")
	local owned = view.vehicles.owned
	for _, v in Vehicles.List do
		if not v.jobOnly then
			local has = owned[v.id] or (v.gamePass and view.passes[v.gamePass])
			local lines = {
				v.description,
				string.format("Top speed %d · Seats %d · %s", v.topSpeed, v.seats, v.class),
			}
			if v.gamePass then
				table.insert(lines, "Signature Garage vehicle (Game Pass) · same speed class as cash cars")
			elseif v.price and v.price > 0 then
				table.insert(
					lines,
					"Price "
						.. Format.cash(v.price)
						.. (if v.unlockLevel then " · Level " .. v.unlockLevel else "")
				)
			end
			local card = itemCard(
				v.name .. (if has then "  ✓" else ""),
				table.concat(lines, "\n"),
				if has then Theme.Colors.Good else Theme.Colors.Text
			)
			if focusId == v.id then
				card.BackgroundColor3 = Theme.Colors.Line
			end
			local r = row(card)
			if has then
				C.button("Summon", function()
					if request("SpawnVehicle", v.id) then
						Phone.close()
					end
				end, { Parent = r, Size = UDim2.fromOffset(120, 44) })
				for _, paint in Vehicles.Paints do
					local unlocked = paint.price == 0 or view.cosmetics[paint.id]
					if unlocked or paint.price then
						local color = if paint.color
							then Color3.fromRGB(paint.color[1], paint.color[2], paint.color[3])
							else Color3.fromRGB(v.color[1], v.color[2], v.color[3])
						local swatch = C.button(if unlocked then "" else "$", function()
							request("BuyPaint", v.id, paint.id)
						end, { Parent = r, Size = UDim2.fromOffset(40, 40), Color = color })
						swatch.Name = paint.name
					end
				end
			elseif v.gamePass then
				C.button("See in Store", function()
					Phone.open("store")
				end, { Parent = r, Size = UDim2.fromOffset(140, 44), Color = Theme.Colors.Robux })
			elseif v.price then
				C.button("Buy " .. Format.cash(v.price), function()
					request("BuyVehicle", v.id)
				end, { Parent = r, Size = UDim2.fromOffset(170, 44), Color = Theme.Colors.Gold })
			end
		end
	end
	if view.passes.NeonPlates then
		local card = itemCard(
			"Custom plate",
			"Current: " .. (if view.vehicles.plate ~= "" then view.vehicles.plate else "(standard)"),
			Theme.Colors.Lumen
		)
		local box = C.new("TextBox", {
			Parent = card,
			Size = UDim2.new(1, 0, 0, 40),
			PlaceholderText = "Up to 8 letters/numbers",
			Text = "",
			BackgroundColor3 = Theme.Colors.Ink,
			TextColor3 = Theme.Colors.Text,
			Font = Theme.Fonts.Mono,
			TextSize = 18,
			LayoutOrder = 5,
			ClearTextOnFocus = false,
		}, { C.corner(UDim.new(0, 8)) })
		C.button("Save plate", function()
			request("SetPlate", box.Text:sub(1, 8))
		end, { Parent = card, LayoutOrder = 6 })
	end
end

render.homes = function(view)
	header("Homes", "Every home is yours alone inside. Turn on Open House to welcome visitors.")
	local props = view.properties
	for _, p in Properties.List do
		local has = props.owned[p.id] or (p.gamePass and view.passes[p.gamePass])
		local info = string.format(
			"%s\nTier %d · %d floor(s) · up to %d guests · +%d garage\nFeatures: %s",
			p.description,
			p.tier,
			p.floors,
			p.guests,
			p.garage,
			table.concat(p.features, ", ")
		)
		if p.price and p.price > 0 and not has then
			info ..= "\nPrice " .. Format.cash(p.price) .. (if p.unlockLevel
				then " · Level " .. p.unlockLevel
				else "")
		end
		local card = itemCard(
			p.name .. (if has then "  ✓" else ""),
			info,
			if has then Theme.Colors.Good else Theme.Colors.Text
		)
		if focusId == p.id then
			card.BackgroundColor3 = Theme.Colors.Line
		end
		local r = row(card)
		if has then
			C.button("Go home", function()
				if request("EnterHome", p.id) then
					Phone.close()
				end
			end, { Parent = r, Size = UDim2.fromOffset(120, 44) })
			for _, theme in Properties.Themes do
				local owned = theme.price == 0 or view.cosmetics[theme.id]
				C.button(
					if owned then theme.name else theme.name .. " " .. Format.shortCash(theme.price),
					function()
						request("SetTheme", p.id, theme.id)
					end,
					{
						Parent = r,
						Size = UDim2.fromOffset(130, 44),
						Color = if (props.theme[p.id] or "theme_plain") == theme.id
							then Theme.Colors.Gold
							else Theme.Colors.PanelSoft,
						TextColor3 = if (props.theme[p.id] or "theme_plain") == theme.id
							then Theme.Colors.Ink
							else Theme.Colors.Text,
						TextSize = 13,
					}
				)
			end
			r.AutomaticSize = Enum.AutomaticSize.Y
			local layout = r:FindFirstChildOfClass("UIListLayout") :: UIListLayout
			layout.Wraps = true
		elseif p.gamePass then
			C.button("See in Store", function()
				Phone.open("store")
			end, { Parent = r, Size = UDim2.fromOffset(140, 44), Color = Theme.Colors.Robux })
		elseif p.price then
			C.button("Buy " .. Format.cash(p.price), function()
				request("BuyProperty", p.id)
			end, { Parent = r, Size = UDim2.fromOffset(190, 44), Color = Theme.Colors.Gold })
		end
	end
	local social = itemCard(
		"Open House",
		if props.openHouse
			then "Your home is OPEN - visitors can tour it while you're inside."
			else "Your home is private.",
		Theme.Colors.Coral
	)
	C.button(if props.openHouse then "Close my home" else "Open my home", function()
		request("SetOpenHouse", not props.openHouse)
	end, { Parent = social, LayoutOrder = 5 })
	C.button("Like this home ♥ (while visiting)", function()
		request("LikeHome")
	end, { Parent = social, LayoutOrder = 6, Color = Theme.Colors.Coral })
	if view.passes.PartyHost then
		C.button("Fireworks! (Party Host)", function()
			request("HostFireworks")
		end, { Parent = social, LayoutOrder = 7, Color = Theme.Colors.Gold })
	end
	local listCard = C.card(content)
	C.padding(12).Parent = listCard
	C.list(Enum.FillDirection.Vertical, 6).Parent = listCard
	C.label(
		"Open Houses in this server",
		{ Parent = listCard, Font = Theme.Fonts.Heading, TextSize = 17, TextColor3 = Theme.Colors.Coral }
	)
	local status =
		C.label("Loading...", { Parent = listCard, TextSize = 14, TextColor3 = Theme.Colors.TextDim })
	local function fill(list)
		status.Text = if #list > 0
			then "Tour a neighbour's home for reputation:"
			else "No Open Houses right now. Open yours!"
		for _, h in list do
			C.button(
				string.format("%s's %s  ·  ♥ %d  ·  %d/%d", h.name, h.home, h.likes, h.guests, h.capacity),
				function()
					if request("VisitHome", h.userId) then
						Phone.close()
					end
				end,
				{
					Parent = listCard,
					Color = Theme.Colors.PanelSoft,
					TextColor3 = Theme.Colors.Text,
					TextSize = 14,
				}
			)
		end
	end
	if openHouseCache and os.clock() - openHouseCache.t < 6 then
		fill(openHouseCache.list)
	else
		task.spawn(function()
			local ok, list = Net.request("ListOpenHouses")
			if ok and status.Parent then
				openHouseCache = { t = os.clock(), list = list }
				fill(list)
			end
		end)
	end
end

-- Two-step purchase: our confirm sheet (exact price + contents) -> Roblox's own prompt.
local function confirmPurchase(kind: string, key: string, name: string, price: number?, summary: string)
	local overlay = C.new("TextButton", {
		Parent = gui,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 50,
	})
	local sheet = C.panel({
		Parent = overlay,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(420, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 51,
	})
	C.padding(18).Parent = sheet
	C.list(Enum.FillDirection.Vertical, 10).Parent = sheet
	C.label(name, { Parent = sheet, Font = Theme.Fonts.Display, TextSize = 22, ZIndex = 52 })
	C.label(
		"You get: " .. summary,
		{ Parent = sheet, TextSize = 15, AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 52 }
	)
	C.label(
		if price
			then string.format(
				"Price: R$ %d%s",
				price,
				if kind == "subscription" then " per month (cancel any time)" else ""
			)
			else "Price shown by Roblox",
		{
			Parent = sheet,
			Font = Theme.Fonts.Heading,
			TextSize = 17,
			TextColor3 = Theme.Colors.Robux,
			ZIndex = 52,
		}
	)
	C.label("Roblox will ask you to confirm next. Nothing is charged until you confirm there.", {
		Parent = sheet,
		TextSize = 13,
		TextColor3 = Theme.Colors.TextDim,
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 52,
	})
	C.button("Continue", function()
		overlay:Destroy()
		request("PromptPurchase", kind, key)
	end, { Parent = sheet, Color = Theme.Colors.Robux, ZIndex = 52 })
	C.button("Not now", function()
		overlay:Destroy()
	end, { Parent = sheet, Color = Theme.Colors.PanelSoft, TextColor3 = Theme.Colors.Text, ZIndex = 52 })
	overlay.Activated:Connect(function() end)
end

render.store = function(view)
	header(
		"Store",
		"Everything in Halcyon can be enjoyed for free. These support the game and add style, comfort and hosting."
	)
	local keys = {}
	for key in Products.GamePasses do
		table.insert(keys, key)
	end
	table.sort(keys, function(a, b)
		return Products.GamePasses[a].price < Products.GamePasses[b].price
	end)
	for _, key in keys do
		local pass = Products.GamePasses[key]
		local owned = view.passes[key]
		local card = itemCard(
			pass.name .. (if owned then "  ✓ Owned" else ""),
			pass.summary,
			if owned then Theme.Colors.Good else Theme.Colors.Gold
		)
		if not owned then
			local available = pass.id ~= 0
			C.button(if available then "R$ " .. pass.price else "Coming soon", function()
				if available then
					confirmPurchase("pass", key, pass.name, pass.price, pass.summary)
				end
			end, {
				Parent = card,
				LayoutOrder = 5,
				Size = UDim2.fromOffset(160, 44),
				Color = if available then Theme.Colors.Robux else Theme.Colors.PanelSoft,
			})
		end
	end
	for key, sub in Products.Subscriptions do
		local active = view.passes["sub_" .. key]
		local card = itemCard(
			sub.name .. " (monthly)" .. (if active then "  ✓ Active" else ""),
			sub.summary,
			Theme.Colors.Lumen
		)
		if not active then
			C.button(if sub.id ~= "" then "Subscribe" else "Coming soon", function()
				if sub.id ~= "" then
					confirmPurchase("subscription", key, sub.name, nil, sub.summary)
				end
			end, {
				Parent = card,
				LayoutOrder = 5,
				Size = UDim2.fromOffset(160, 44),
				Color = if sub.id ~= "" then Theme.Colors.Robux else Theme.Colors.PanelSoft,
			})
		end
	end
	local remaining = Products.Limits.MaxCashProductsPerDay - (view.cashProductsToday or 0)
	header(
		"One-off extras",
		"Cash bundles are limited to "
			.. Products.Limits.MaxCashProductsPerDay
			.. " per day. Bought cash never counts toward leaderboards or reputation."
	)
	local productKeys = {}
	for key in Products.DeveloperProducts do
		table.insert(productKeys, key)
	end
	table.sort(productKeys, function(a, b)
		return Products.DeveloperProducts[a].price < Products.DeveloperProducts[b].price
	end)
	for _, key in productKeys do
		local product = Products.DeveloperProducts[key]
		if not (product.grant.cash and remaining <= 0) then
			local card = itemCard(product.name, product.summary, Theme.Colors.Text)
			if key == "BillboardSpot" then
				local box = C.new("TextBox", {
					Parent = card,
					Size = UDim2.new(1, 0, 0, 40),
					PlaceholderText = "Your message (filtered, max 80)",
					Text = "",
					BackgroundColor3 = Theme.Colors.Ink,
					TextColor3 = Theme.Colors.Text,
					Font = Theme.Fonts.Body,
					TextSize = 15,
					LayoutOrder = 4,
					ClearTextOnFocus = false,
				}, { C.corner(UDim.new(0, 8)) })
				C.button("Check message", function()
					local ok, filtered = request("SetShoutout", box.Text:sub(1, 80))
					if ok then
						toast({ kind = "info", title = "Message ready", text = filtered })
					end
				end, {
					Parent = card,
					LayoutOrder = 5,
					Size = UDim2.fromOffset(170, 40),
					Color = Theme.Colors.PanelSoft,
					TextColor3 = Theme.Colors.Text,
				})
			end
			local available = product.id ~= 0
			C.button(if available then "R$ " .. product.price else "Coming soon", function()
				if available then
					confirmPurchase("product", key, product.name, product.price, product.summary)
				end
			end, {
				Parent = card,
				LayoutOrder = 6,
				Size = UDim2.fromOffset(160, 44),
				Color = if available then Theme.Colors.Robux else Theme.Colors.PanelSoft,
			})
		end
	end
end

local function crewCard(view)
	local crew = view.crew
	if crew and crew.id then
		local card = itemCard(
			string.format("[%s] %s", crew.tag, crew.name),
			string.format(
				"Crew reputation %d · %d members · You are %s",
				crew.rep,
				#crew.members,
				crew.myRole or "member"
			),
			Theme.Colors.Coral
		)
		for _, m in crew.members do
			local r = row(card)
			C.label(
				string.format("%s%s  (%s)", m.online and "● " or "", m.name, m.role),
				{ Parent = r, Size = UDim2.fromOffset(220, 40), TextSize = 14 }
			)
			if crew.myRole == "owner" and m.role == "member" then
				C.button("Promote", function()
					request("CrewPromote", m.userId)
				end, {
					Parent = r,
					Size = UDim2.fromOffset(100, 36),
					TextSize = 13,
					Color = Theme.Colors.PanelSoft,
					TextColor3 = Theme.Colors.Text,
				})
			end
			if
				(crew.myRole == "owner" and m.role ~= "owner")
				or (crew.myRole == "officer" and m.role == "member")
			then
				C.button(
					"Remove",
					function()
						request("CrewKick", m.userId)
					end,
					{ Parent = r, Size = UDim2.fromOffset(100, 36), TextSize = 13, Color = Theme.Colors.Bad }
				)
			end
		end
		C.button(
			"Leave crew",
			function()
				request("CrewLeave")
			end,
			{
				Parent = card,
				LayoutOrder = 30,
				Color = Theme.Colors.PanelSoft,
				TextColor3 = Theme.Colors.Text,
			}
		)
		return
	end
	if crew and crew.invite then
		local card = itemCard(
			"Crew invite",
			string.format("%s invited you to [%s] %s.", crew.invite.from, crew.invite.tag, crew.invite.name),
			Theme.Colors.Coral
		)
		local r = row(card)
		C.button("Join", function()
			request("CrewRespond", true)
		end, { Parent = r, Size = UDim2.fromOffset(120, 44), Color = Theme.Colors.Good })
		C.button("No thanks", function()
			request("CrewRespond", false)
		end, {
			Parent = r,
			Size = UDim2.fromOffset(120, 44),
			Color = Theme.Colors.PanelSoft,
			TextColor3 = Theme.Colors.Text,
		})
		return
	end
	local card = itemCard(
		"Start a crew",
		"A crew is your club: a [TAG] on your name, shared reputation, and +5% job pay when crewmates work near you. Costs $25,000 · level 10+.",
		Theme.Colors.Coral
	)
	local nameBox = C.new("TextBox", {
		Parent = card,
		Size = UDim2.new(1, 0, 0, 40),
		PlaceholderText = "Crew name (3-24)",
		Text = "",
		BackgroundColor3 = Theme.Colors.Ink,
		TextColor3 = Theme.Colors.Text,
		Font = Theme.Fonts.Body,
		TextSize = 15,
		LayoutOrder = 4,
		ClearTextOnFocus = false,
	}, { C.corner(UDim.new(0, 8)) })
	local tagBox = C.new("TextBox", {
		Parent = card,
		Size = UDim2.new(1, 0, 0, 40),
		PlaceholderText = "Tag (2-4 letters)",
		Text = "",
		BackgroundColor3 = Theme.Colors.Ink,
		TextColor3 = Theme.Colors.Text,
		Font = Theme.Fonts.Mono,
		TextSize = 15,
		LayoutOrder = 5,
		ClearTextOnFocus = false,
	}, { C.corner(UDim.new(0, 8)) })
	C.button("Found crew ($25,000)", function()
		request("CreateCrew", nameBox.Text:sub(1, 24), tagBox.Text:sub(1, 4))
	end, { Parent = card, LayoutOrder = 6, Color = Theme.Colors.Coral })
end

local function peopleCard(view)
	local others = {}
	for _, p in Players:GetPlayers() do
		if p ~= Players.LocalPlayer then
			table.insert(others, p)
		end
	end
	local card = itemCard(
		"People in this server",
		if #others == 0
			then "Nobody else here right now."
			else "Trade (stand next to them), invite to your crew or visit their home.",
		Theme.Colors.Lumen
	)
	for _, p in others do
		local r = row(card)
		r.AutomaticSize = Enum.AutomaticSize.Y;
		(r:FindFirstChildOfClass("UIListLayout") :: UIListLayout).Wraps = true
		C.label(
			p.DisplayName,
			{ Parent = r, Size = UDim2.fromOffset(150, 40), TextSize = 14, Font = Theme.Fonts.Heading }
		)
		C.button("Trade", function()
			if request("TradeRequest", p.UserId) then
				toast({ kind = "info", title = "Trade", text = "Request sent to " .. p.DisplayName })
			end
		end, { Parent = r, Size = UDim2.fromOffset(90, 36), TextSize = 13 })
		if view.crew and view.crew.id and (view.crew.myRole == "owner" or view.crew.myRole == "officer") then
			C.button("Invite to crew", function()
				request("CrewInvite", p.UserId)
			end, { Parent = r, Size = UDim2.fromOffset(130, 36), TextSize = 13, Color = Theme.Colors.Coral })
		end
		if State.event and State.event.id == "golden_hour" and view.netWorth >= 750000 then
			C.button("Invite to Gala", function()
				request("GalaInvite", p.UserId)
			end, { Parent = r, Size = UDim2.fromOffset(130, 36), TextSize = 13, Color = Theme.Colors.Gold })
		end
		C.button("Visit home", function()
			if request("VisitHome", p.UserId) then
				Phone.close()
			end
		end, {
			Parent = r,
			Size = UDim2.fromOffset(110, 36),
			TextSize = 13,
			Color = Theme.Colors.PanelSoft,
			TextColor3 = Theme.Colors.Text,
		})
	end
end

render.me = function(view)
	header(
		Players.LocalPlayer.DisplayName,
		string.format("%s · %s · Level %d", view.tier.name, view.repTier, view.level)
	)
	itemCard(
		"Wealth",
		string.format(
			"Cash %s\nNet worth %s\nEarned by playing %s",
			Format.cash(view.cash),
			Format.cash(view.netWorth),
			Format.cash(view.earned)
		),
		Theme.Colors.Gold
	)
	crewCard(view)
	peopleCard(view)
	local titles = itemCard("Titles", "Shown on your nameplate.", Theme.Colors.Gold)
	local tr = row(titles)
	tr.AutomaticSize = Enum.AutomaticSize.Y;
	(tr:FindFirstChildOfClass("UIListLayout") :: UIListLayout).Wraps = true
	C.button("None", function()
		request("EquipTitle", "none")
	end, {
		Parent = tr,
		Size = UDim2.fromOffset(110, 40),
		Color = Theme.Colors.PanelSoft,
		TextColor3 = Theme.Colors.Text,
	})
	for id in view.titles do
		C.button(Status.Titles[id] or id, function()
			request("EquipTitle", id)
		end, {
			Parent = tr,
			Size = UDim2.fromOffset(190, 40),
			Color = if view.title == id then Theme.Colors.Gold else Theme.Colors.PanelSoft,
			TextColor3 = if view.title == id then Theme.Colors.Ink else Theme.Colors.Text,
			TextSize = 13,
		})
	end
	local style = itemCard(
		"Style",
		"Trails and nameplates - earned through play, stamps and supporter packs.",
		Theme.Colors.Lumen
	)
	local sr = row(style)
	sr.AutomaticSize = Enum.AutomaticSize.Y;
	(sr:FindFirstChildOfClass("UIListLayout") :: UIListLayout).Wraps = true
	for id, def in Cosmetics.Trails do
		if view.cosmetics[id] then
			C.button(def.name, function()
				request("EquipCosmetic", "trail", id)
			end, { Parent = sr, Size = UDim2.fromOffset(150, 40), TextSize = 13 })
		end
	end
	for id, def in Cosmetics.Nameplates do
		if id == "nameplate_default" or view.cosmetics[id] then
			C.button("Plate: " .. def.name, function()
				request("EquipCosmetic", "nameplate", id)
			end, {
				Parent = sr,
				Size = UDim2.fromOffset(150, 40),
				TextSize = 13,
				Color = Theme.Colors.PanelSoft,
				TextColor3 = Theme.Colors.Text,
			})
		end
	end
	local shards = {}
	for _, s in Collectibles.Shards do
		if view.shards[s.id] then
			table.insert(shards, "✔ " .. s.hint)
		end
	end
	itemCard(
		"Shard journal",
		if #shards > 0 then table.concat(shards, "\n") else "No shards yet. Look for a cyan glow.",
		Theme.Colors.Lumen
	)
	local photo = itemCard(
		"Photo mode",
		"Hide the interface, pick a filter and take a screenshot. Shortcut: K.",
		Theme.Colors.Lumen
	)
	C.button("Open photo mode", function()
		Phone.close()
		PhotoMode.enter()
	end, { Parent = photo, LayoutOrder = 5 })
	local settings =
		itemCard("Settings", "Low graphics reduces effects for older phones.", Theme.Colors.TextDim)
	C.button(
		if view.settings.lowGraphics then "Low graphics: ON" else "Low graphics: OFF",
		function()
			request("SaveSettings", view.settings.music, view.settings.sfx, not view.settings.lowGraphics)
		end,
		{ Parent = settings, LayoutOrder = 5, Color = Theme.Colors.PanelSoft, TextColor3 = Theme.Colors.Text }
	)
end

------------------------------------------------------------------------ SHELL
local function draw()
	if not isOpen or not State.data or UserInputService:GetFocusedTextBox() then
		return
	end
	local scroll = content.CanvasPosition
	C.clear(content)
	for id, b in tabButtons do
		b.BackgroundColor3 = if id == currentTab then Theme.Colors.Lumen else Theme.Colors.PanelSoft
		b.TextColor3 = if id == currentTab then Theme.Colors.Ink else Theme.Colors.Text
	end
	local ok, err = pcall(render[currentTab], State.data)
	if not ok then
		warn("[Phone] render failed: " .. tostring(err))
	end
	content.CanvasPosition = scroll
end

function Phone.open(tab: string?, focus: string?)
	if tab and tab ~= currentTab then
		currentTab = tab
		content.CanvasPosition = Vector2.zero
	end
	focusId = focus
	isOpen = true
	root.Visible = true
	C.tween(root, { Position = UDim2.fromScale(0.5, 0.5) })
	draw()
	if UserInputService.GamepadEnabled then
		GuiService.SelectedObject = tabButtons[currentTab]
	end
end

function Phone.close()
	isOpen = false
	C.tween(root, { Position = UDim2.fromScale(0.5, 1.6) }).Completed:Once(function()
		if not isOpen then
			root.Visible = false
		end
	end)
	GuiService.SelectedObject = nil
end

function Phone.toggle()
	if isOpen then
		Phone.close()
	else
		Phone.open()
	end
end

function Phone.start(parent: ScreenGui, toastFn: (any) -> (), gpsFn: ((Vector3?) -> ())?)
	gui = parent
	toast = toastFn
	if gpsFn then
		setGps = gpsFn
	end
	local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	root = C.panel({
		Name = "Phone",
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 1.6),
		Size = if touch then UDim2.fromScale(0.96, 0.92) else UDim2.fromOffset(640, 620),
		Visible = false,
		ZIndex = 10,
	})
	C.new("UISizeConstraint", { Parent = root, MaxSize = Vector2.new(720, 760) })
	C.padding(14).Parent = root
	local tabs = C.new(
		"Frame",
		{ Parent = root, BackgroundTransparency = 1, Size = UDim2.new(1, -50, 0, 44) },
		{ C.list(Enum.FillDirection.Horizontal, 6) }
	)
	for _, t in TABS do
		tabButtons[t.id] = C.button(t.label, function()
			currentTab = t.id
			focusId = nil
			content.CanvasPosition = Vector2.zero
			draw()
		end, { Parent = tabs, Size = UDim2.new(1 / #TABS, -6, 1, 0), TextSize = if touch then 13 else 15 })
	end
	C.button("✕", Phone.close, {
		Parent = root,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(44, 44),
		Color = Theme.Colors.PanelSoft,
		TextColor3 = Theme.Colors.Text,
	})
	content = C.scroll({ Parent = root, Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 1, -56) })

	-- Phone button (always visible; big enough for thumbs)
	C.button("☰  PHONE", Phone.toggle, {
		Parent = gui,
		Name = "PhoneButton",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 16),
		Size = UDim2.fromOffset(130, 48),
		Color = Theme.Colors.Lumen,
	})

	ContextActionService:BindAction("HalcyonPhone", function(_, inputState)
		if inputState == Enum.UserInputState.Begin then
			Phone.toggle()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.P, Enum.KeyCode.ButtonY)

	State.Changed:Connect(draw)
	Net.on("OpenPhone", function(tab, focus)
		Phone.open(tab, focus)
	end)
end

return Phone
