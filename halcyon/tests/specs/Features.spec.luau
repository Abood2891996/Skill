-- END-TO-END tests for the v0.2 features, on the server booted by Integration.spec:
-- VIP lounge, Insider subscription, taxi riders, mentoring, races, District Cup, seasons,
-- crews, trading, Chapter 6, and the new client UI (map, photo mode, radio, race HUD).
local M = loadMock()

local function noErrors(context)
	local errs = M.takeErrors()
	if #errs > 0 then
		error((context or "") .. " runtime errors:\n  " .. table.concat(errs, "\n  "))
	end
end

local Data = use("src/server/Services/DataService")
local World = use("src/server/Services/WorldService")
local Jobs = use("src/server/Services/JobService")
local Economy = use("src/server/Services/EconomyService")
local Monet = use("src/server/Services/MonetizationService")
local Quests = use("src/server/Services/QuestService")
local Crews = use("src/server/Services/CrewService")
local Cup = use("src/server/Services/CupService")
local Progression = use("src/shared/Domain/Progression")
local Races = use("src/shared/Config/Races")
local Products = use("src/shared/Config/Products")
local DailyRotation = use("src/shared/Domain/DailyRotation")

local function invoke(player, action, ...)
	local remote = M.services.ReplicatedStorage.Net.Request
	return M.run(function(...)
		return remote.OnServerInvoke(player, action, ...)
	end, ...)
end
local function data(p)
	local profile = Data.get(p)
	return profile and profile.data
end
local function pushesOf(player, event)
	local out = {}
	for _, args in M.pushes[player] or {} do
		if args[1] == event then
			table.insert(out, args)
		end
	end
	return out
end
local function lastPush(player, event)
	local list = pushesOf(player, event)
	return list[#list] and list[#list][2]
end
local function trigger(part, player, hold)
	local prompt = part:FindFirstChildOfClass("ProximityPrompt")
	assert(prompt, "no prompt on " .. tostring(part.Name))
	if hold then
		prompt.PromptButtonHoldBegan:Fire(player)
		M.advance(hold)
	end
	prompt.Triggered:Fire(player)
	M.advance(0.3)
end
local function tagged(tag, attr, value)
	for _, p in M.services.CollectionService:GetTagged(tag) do
		if attr == nil or p:GetAttribute(attr) == value then
			return p
		end
	end
	error("no " .. tag .. " " .. tostring(value))
end
local function npc(id)
	for _, m in M.workspace.NPCs:GetChildren() do
		if m:GetAttribute("NPC") == id then
			return m
		end
	end
	error("npc " .. id)
end
local function talk(p, id)
	trigger(npc(id).HumanoidRootPart, p)
end
local function pos(p)
	return p.Character.HumanoidRootPart.Position
end
local function setLevel(p, level)
	local total = 0
	for l = 1, level - 1 do
		total += Progression.xpToNext(l)
	end
	data(p).xp = total
end
local function vehicleOf(p)
	for _, v in M.workspace.Vehicles:GetChildren() do
		if v:GetAttribute("OwnerId") == p.UserId and not v:GetAttribute("JobVehicle") then
			return v
		end
	end
	return nil
end
local function sitIn(p, model)
	p.Character.Humanoid.SeatPart = if model then model.DriveSeat else nil
end
local function newPlayer(name)
	local p = M.addPlayer(name)
	M.advance(4)
	return p
end

local dee, eli, fay
describe("Paid perks work", function()
	it("Velvet Lounge: refuses non-members, admits VIP, lets them out", function()
		dee = newPlayer("Dee")
		local door = tagged("VipDoor")
		local before = pos(dee)
		trigger(door, dee)
		expect((pos(dee) - before).Magnitude < 1).toBeTruthy()
		expect(lastPush(dee, "OpenPhone")).toBe("store")
		M.ownedPasses[dee.UserId .. ":" .. Products.GamePasses.VIP.id] = true
		M.services.MarketplaceService.PromptGamePassPurchaseFinished:Fire(
			dee,
			Products.GamePasses.VIP.id,
			true
		)
		M.advance(0.3)
		trigger(door, dee)
		expect((pos(dee) - World.location("vip_inside")).Magnitude < 8).toBeTruthy()
		trigger(tagged("VipExit"), dee)
		expect((pos(dee) - World.location("vip_outside")).Magnitude < 8).toBeTruthy()
		expect(data(dee).cosmetics.nameplate_equipped).toBe("nameplate_gold")
		noErrors("lounge")
	end)

	it("Halcyon Insider: grants this month's paint, trail, title and lounge", function()
		Products.Subscriptions.Insider.id = "EXP-TEST"
		M.subscribed[dee.UserId .. ":EXP-TEST"] = true
		M.ownedPasses[dee.UserId .. ":" .. Products.GamePasses.VIP.id] = nil
		M.services.Players.UserSubscriptionStatusChanged:Fire(dee, "EXP-TEST")
		M.advance(0.5)
		local month = os.date("!*t", os.time()).month
		local d = data(dee)
		expect(d.cosmetics["paint_insider_" .. month]).toBeTruthy()
		expect(d.cosmetics.trail_insider).toBeTruthy()
		expect(d.titles.title_insider).toBeTruthy()
		expect(Monet.hasPerk(dee, "vip_lounge")).toBeTruthy()
		expect(Monet.hasPerk(dee, "stamp_bonus_1500")).toBeTruthy()
		noErrors("insider")
	end)
end)

describe("Taxi riders and mentoring", function()
	it("rider conversation sets a tip once; the answer is server-validated", function()
		invoke(dee, "StartShift", "taxi")
		local view = Jobs.view(dee)
		M.advance(9)
		M.moveTo(dee, Vector3.new(view.step.pos.x, view.step.pos.y, view.step.pos.z))
		M.advance(1)
		expect(Jobs.view(dee).step.kind).toBe("hold")
		trigger(M.workspace:FindFirstChild("JobTarget"), dee, 1.8)
		local rider = lastPush(dee, "Rider")
		expect(rider ~= nil).toBeTruthy()
		expect(#rider.options).toBe(3)
		local ok, result = invoke(dee, "RiderAnswer", 1)
		expect(ok).toBeTruthy()
		expect(result.tip >= 1).toBeTruthy()
		expect((invoke(dee, "RiderAnswer", 2))).toBeFalsy()
		local cash = data(dee).cash
		local step = Jobs.view(dee).step
		M.advance(9)
		M.moveTo(dee, Vector3.new(step.pos.x, step.pos.y, step.pos.z))
		M.advance(1)
		expect(data(dee).cash).toBeGreaterThan(cash + 190)
		expect(data(dee).stats.ridersMet).toBe(1)
		invoke(dee, "EndShift")
		noErrors("rider")
	end)

	it("a veteran helping a newcomer on a co-op job earns a mentor bonus", function()
		eli = newPlayer("Eli")
		setLevel(dee, 16)
		M.moveTo(dee, World.location("fire_hq"))
		M.moveTo(eli, World.location("fire_hq"))
		M.advance(1)
		invoke(eli, "StartShift", "firefighter")
		invoke(dee, "StartShift", "firefighter")
		local view = Jobs.view(eli)
		local target = Vector3.new(view.step.pos.x, view.step.pos.y, view.step.pos.z)
		M.advance(9)
		M.moveTo(eli, target)
		M.moveTo(dee, target)
		M.advance(1)
		local fire
		for _, c in M.workspace:GetChildren() do
			if
				c.Name == "JobTarget"
				and (c.Position - Vector3.new(
						Jobs.view(eli).step.pos.x,
						Jobs.view(eli).step.pos.y,
						Jobs.view(eli).step.pos.z
					)).Magnitude
					< 5
			then
				fire = c
			end
		end
		local repBefore = data(dee).rep
		trigger(fire, eli, 3.2)
		trigger(fire, dee, 3.2)
		trigger(fire, eli, 3.2)
		expect(data(dee).stats.mentorAssists).toBe(1)
		expect(data(dee).rep).toBeGreaterThan(repBefore + 4)
		invoke(eli, "EndShift")
		invoke(dee, "EndShift")
		noErrors("mentor")
	end)
end)

describe("Races", function()
	local function cp(race, i)
		local c = race.checkpoints[i]
		return Vector3.new(c[1], c[2], c[3])
	end
	local grid = Races.List[1]

	local function toStart(p)
		M.moveTo(p, cp(grid, 1) + Vector3.new(0, 0, 8))
		M.advance(9)
		invoke(p, "SpawnVehicle", "scoot")
		M.advance(0.5)
		sitIn(p, vehicleOf(p))
	end

	it("refuses racers who aren't in their own vehicle or are far from the start", function()
		M.moveTo(dee, cp(grid, 1))
		M.advance(0.5)
		local ok, why = invoke(dee, "JoinRace", "grid_sprint")
		expect(ok).toBeFalsy()
		expect(why:find("Drive") ~= nil).toBeTruthy()
		expect((invoke(dee, "JoinRace", "nope"))).toBeFalsy()
	end)

	it("runs a two-player race with placings, personal bests and Cup points", function()
		toStart(dee)
		toStart(eli)
		expect((invoke(dee, "JoinRace", "grid_sprint"))).toBeTruthy()
		expect((invoke(eli, "JoinRace", "grid_sprint"))).toBeTruthy()
		expect((invoke(eli, "JoinRace", "grid_sprint"))).toBeFalsy()
		M.advance(Races.LobbySeconds + Races.CountdownSeconds + 0.5)
		expect(lastPush(dee, "RaceState").state).toBe("running")
		local cashD, cashE = data(dee).cash, data(eli).cash
		for i = 2, #grid.checkpoints do
			M.advance(6.5)
			M.moveTo(dee, cp(grid, i))
			M.advance(0.5)
			M.moveTo(eli, cp(grid, i))
			M.advance(0.5)
		end
		M.advance(1)
		noErrors("race")
		expect(data(dee).races.grid_sprint.best).toBeGreaterThan(0)
		expect(data(eli).races.grid_sprint.best).toBeGreaterThan(data(dee).races.grid_sprint.best)
		-- 1st place pays more than 2nd
		expect(data(dee).cash - cashD).toBeGreaterThan(data(eli).cash - cashE)
		local standings = Cup.standings()
		expect(#standings > 0).toBeTruthy()
	end)

	it("disqualifies a racer who leaves their vehicle", function()
		expect((invoke(dee, "JoinRace", "grid_sprint"))).toBeTruthy()
		M.advance(Races.LobbySeconds + Races.CountdownSeconds + 0.5)
		sitIn(dee, nil)
		M.advance(0.6)
		expect(lastPush(dee, "RaceState")).toBe(nil)
		invoke(dee, "DespawnVehicle")
		invoke(eli, "DespawnVehicle")
		sitIn(eli, nil)
		noErrors("dq")
	end)
end)

describe("District Cup", function()
	it("flushes points to the shared DataStore and pays last week's winners", function()
		M.advance(125, 0.5)
		local store = M.dataStores.Halcyon_DistrictCup_v1
		local key = "week_" .. DailyRotation.weekKey(os.time())
		expect(store.records[key] ~= nil).toBeTruthy()
		expect((store.records[key].port or 0)).toBeGreaterThan(0)
		-- last week: Port Lumen won. A Port resident who hasn't claimed gets the reward.
		store.records["week_" .. (DailyRotation.weekKey(os.time()) - 1)] = { port = 50, grid = 10 }
		fay = newPlayer("Fay")
		local d = data(fay)
		expect(d.titles.title_cup).toBeTruthy()
		expect(d.cup.lastClaimed).toBe(DailyRotation.weekKey(os.time()) - 1)
		noErrors("cup")
	end)
end)

describe("Seasons", function()
	it("decorates the city and starts the current season's chain", function()
		local season = M.workspace:GetAttribute("Season")
		expect(season ~= nil).toBeTruthy()
		expect(#M.workspace.SeasonDecor:GetChildren()).toBeGreaterThan(20)
		local q = data(fay).quests
		expect(q.active["s_" .. season .. "_1"] ~= nil).toBeTruthy()
		expect(q.seasonKey:find(season) ~= nil).toBeTruthy()
		expect(lastPush(fay, "Season").id).toBe(season)
		noErrors("season")
	end)
end)

describe("Crews", function()
	it("creates a crew (level, cost, filtering) and shows the tag", function()
		setLevel(dee, 16)
		Economy.grantCash(dee, 30000, "admin")
		local ok, why = invoke(fay, "CreateCrew", "Too Early", "TE")
		expect(ok).toBeFalsy()
		expect(why:find("level") ~= nil).toBeTruthy()
		expect((invoke(dee, "CreateCrew", "badword crew", "BW"))).toBeFalsy()
		expect((invoke(dee, "CreateCrew", "x", "TOOLONG"))).toBeFalsy()
		local cash = data(dee).cash
		expect((invoke(dee, "CreateCrew", "Harbor Hounds", "hh"))).toBeTruthy()
		expect(data(dee).cash).toBe(cash - 25000)
		expect(Crews.tag(dee)).toBe("HH")
		expect(dee.Character.Head.Nameplate.PlayerName.Text).toBe("[HH] Dee")
		expect((invoke(dee, "CreateCrew", "Second", "SC"))).toBeFalsy()
		noErrors("crew create")
	end)

	it("invites, joins, promotes, kicks and leaves - all persisted atomically", function()
		expect((invoke(eli, "CrewInvite", dee.UserId))).toBeFalsy() -- not in a crew
		expect((invoke(dee, "CrewInvite", eli.UserId))).toBeTruthy()
		expect((invoke(eli, "CrewRespond", true))).toBeTruthy()
		expect(data(eli).crew.id).toBe(data(dee).crew.id)
		expect(#Crews.view(dee).members).toBe(2)
		expect((invoke(eli, "CrewInvite", fay.UserId))).toBeFalsy() -- members can't invite
		expect((invoke(dee, "CrewPromote", eli.UserId))).toBeTruthy()
		expect((invoke(eli, "CrewInvite", fay.UserId))).toBeTruthy() -- officers can
		expect((invoke(fay, "CrewRespond", true))).toBeTruthy()
		expect((invoke(eli, "CrewKick", dee.UserId))).toBeFalsy() -- can't kick the owner
		expect((invoke(eli, "CrewKick", fay.UserId))).toBeTruthy()
		expect(data(fay).crew.id).toBe("")
		local record = M.dataStores.Halcyon_Crews_v1.records[data(dee).crew.id]
		expect(record.members[tostring(eli.UserId)].role).toBe("officer")
		expect(record.members[tostring(fay.UserId)]).toBe(nil)
		-- crew reputation flows in from members
		Economy.addRep(eli, 10)
		M.advance(125, 0.5)
		expect(M.dataStores.Halcyon_Crews_v1.records[data(dee).crew.id].rep >= 10).toBeTruthy()
		noErrors("crew members")
	end)

	it("hands the crew to the officer when the owner leaves", function()
		local crewId = data(dee).crew.id
		expect((invoke(dee, "CrewLeave"))).toBeTruthy()
		local record = M.dataStores.Halcyon_Crews_v1.records[crewId]
		expect(record.owner).toBe(tostring(eli.UserId))
		expect((invoke(eli, "CrewLeave"))).toBeTruthy()
		expect(M.dataStores.Halcyon_Crews_v1.records[crewId].disbanded).toBeTruthy()
		noErrors("crew leave")
	end)
end)

describe("Trading", function()
	it("swaps vehicles safely and resists the last-second switch", function()
		setLevel(eli, 6)
		setLevel(fay, 6)
		data(eli).vehicles.owned.kestrel = true
		data(eli).vehicles.owned.pebble = true
		data(fay).vehicles.owned.civic_line = true
		M.moveTo(eli, Vector3.new(0, 1, 60))
		M.moveTo(fay, Vector3.new(5, 1, 60))
		M.advance(1)
		expect((invoke(eli, "TradeRequest", dee.UserId))).toBeFalsy() -- too far away
		expect((invoke(eli, "TradeRequest", fay.UserId))).toBeTruthy()
		expect(lastPush(fay, "TradeRequest").from).toBe("Eli")
		expect((invoke(fay, "TradeRespond", true))).toBeTruthy()
		expect((invoke(eli, "TradeOffer", "lumen_gt"))).toBeFalsy()
		expect((invoke(eli, "TradeOffer", "kestrel"))).toBeTruthy()
		expect((invoke(fay, "TradeOffer", "civic_line"))).toBeTruthy()
		invoke(eli, "TradeReady", true)
		invoke(fay, "TradeReady", true)
		expect(lastPush(fay, "Trade").state).toBe("confirming")
		-- scam attempt: swap the kestrel for the pebble during the countdown
		invoke(eli, "TradeOffer", "pebble")
		expect(lastPush(fay, "Trade").state).toBe("open")
		expect(lastPush(fay, "Trade").theirs[1]).toBe("pebble")
		M.advance(6)
		expect(data(eli).vehicles.owned.civic_line).toBe(nil) -- nothing happened
		invoke(eli, "TradeReady", true)
		invoke(fay, "TradeReady", true)
		M.advance(6)
		expect(data(eli).vehicles.owned.civic_line).toBeTruthy()
		expect(data(eli).vehicles.owned.pebble).toBe(nil)
		expect(data(fay).vehicles.owned.pebble).toBeTruthy()
		-- both saves were written right away
		local rec = M.dataStores.Halcyon_Profiles_v1.records["player_" .. fay.UserId]
		expect(rec.data.vehicles.owned.pebble).toBeTruthy()
		expect(lastPush(eli, "Trade")).toBe(nil)
		noErrors("trade")
	end)

	it("cancels when players walk apart", function()
		invoke(eli, "TradeRequest", fay.UserId)
		invoke(fay, "TradeRespond", true)
		M.moveTo(fay, Vector3.new(400, 1, 60))
		M.advance(1)
		expect(lastPush(eli, "Trade")).toBe(nil)
		noErrors("trade cancel")
	end)
end)

describe("Gala invitations", function()
	it("Elite players invite up to 3 guests during the Golden Hour Gala", function()
		local Events = use("src/server/Services/EventService")
		expect((invoke(eli, "GalaInvite", fay.UserId))).toBeFalsy() -- no gala running
		Events.startNow("golden_hour")
		M.advance(0.5)
		expect((invoke(fay, "GalaInvite", eli.UserId))).toBeFalsy() -- not Elite
		data(eli).cash = 800000
		expect((invoke(eli, "GalaInvite", fay.UserId))).toBeTruthy()
		expect(data(fay).titles.title_gala_guest).toBeTruthy()
		expect((invoke(eli, "GalaInvite", fay.UserId))).toBeFalsy() -- already invited
		expect((invoke(eli, "GalaInvite", eli.UserId))).toBeFalsy()
		noErrors("gala")
	end)
end)

describe("Chapter 6: The Second Ledger", function()
	it("plays from the transmission to Iris Vale's fate", function()
		local q = data(fay).quests
		for _, id in
			{
				"ch1_arrival",
				"ch1_first_shift",
				"ch1_wheels",
				"ch1_postcard",
				"ch2_scoop",
				"ch2_pier",
				"ch2_name",
				"ch3_invitation",
				"ch3_favour",
				"ch3_key",
				"ch4_hatch",
				"ch4_ledger",
				"ch5_heart",
				"ch5_ascent",
				"ch5_headline",
			}
		do
			q.active[id] = nil
			q.completed[id] = true
		end
		Quests.refresh(fay)
		expect(q.active.ch6_static ~= nil).toBeTruthy()
		talk(fay, "juno")
		M.moveTo(fay, World.location("ledger_vault"))
		M.advance(1)
		expect(q.active.ch6_archive ~= nil).toBeTruthy()
		M.moveTo(fay, World.location("deep_archive"))
		M.advance(1)
		trigger(tagged("StoryProp", "PropId", "archive_terminal"), fay, 2.2)
		talk(fay, "archivist")
		expect(q.active.ch6_proof ~= nil).toBeTruthy()
		data(fay).stats.shards = 25
		Quests.refresh(fay)
		for _ = 1, 10 do
			Quests.event(fay, { type = "job", job = "courier" })
		end
		talk(fay, "archivist")
		expect(q.active.ch6_choice ~= nil).toBeTruthy()
		trigger(tagged("StoryProp", "PropId", "second_ledger"), fay, 1.7)
		expect(lastPush(fay, "Cutscene")).toBe("second_ledger")
		expect((invoke(fay, "Choose", "iris", "reveal"))).toBeTruthy()
		expect(q.flags.iris_revealed).toBeTruthy()
		expect(data(fay).titles.title_truthteller).toBeTruthy()
		expect((invoke(fay, "Choose", "iris", "secret"))).toBeFalsy()
		talk(fay, "marlo")
		expect(q.completed.ch6_choice).toBeTruthy()
		noErrors("chapter 6")
	end)
end)

describe("New client UI", function()
	local cleo = M.localPlayer
	local gui = cleo.PlayerGui.HalcyonUI
	local function buttons(root, text)
		local out = {}
		for _, d in root:GetDescendants() do
			if d.ClassName == "TextButton" and d.Text and tostring(d.Text):find(text, 1, true) then
				table.insert(out, d)
			end
		end
		return out
	end
	local function click(root, text)
		local list = buttons(root, text)
		assert(#list > 0, "no button " .. text)
		list[1].Activated:Fire()
		M.advance(0.4)
	end
	local HUD = use("src/client/Controllers/HUD")

	it("map: tapping a landmark sets the GPS", function()
		HUD.setGps(nil)
		use("src/client/Controllers/Phone").open("map")
		M.advance(0.5)
		local dot = gui:FindFirstChild("spire_lobby", true)
		assert(dot, "no landmark dot")
		dot.Activated:Fire()
		M.advance(0.3)
		expect(HUD.target() ~= nil).toBeTruthy()
		expect(gui.Minimap ~= nil).toBeTruthy()
		noErrors("map")
	end)

	it("every Phone tab renders with crews, races, cup and seasons data", function()
		use("src/client/Controllers/Phone").open("missions")
		for _, tab in { "Missions", "Map", "Jobs", "Garage", "Homes", "Store", "Me" } do
			click(gui, tab)
			M.advance(1)
		end
		noErrors("tabs")
	end)

	it("photo mode hides the interface and restores it", function()
		use("src/client/Controllers/Phone").open("me")
		M.advance(0.3)
		click(gui, "Open photo mode")
		expect(gui.Enabled).toBe(false)
		local bar = cleo.PlayerGui.PhotoBar
		click(bar, "Noir")
		click(bar, "Zoom +")
		click(bar, "Exit")
		expect(gui.Enabled).toBe(true)
		noErrors("photo")
	end)

	it("radio appears in a vehicle and reports unconfigured stations honestly", function()
		invoke(cleo, "SpawnVehicle", "scoot")
		M.advance(0.5)
		local car = vehicleOf(cleo)
		sitIn(cleo, car)
		M.advance(0.3)
		local radio = buttons(gui, "Radio")[1]
		expect(radio.Visible).toBeTruthy()
		radio.Activated:Fire()
		M.advance(0.2)
		expect(tostring(radio.Text):find("not configured") ~= nil).toBeTruthy()
		sitIn(cleo, nil)
		M.advance(0.3)
		expect(radio.Visible).toBeFalsy()
		noErrors("radio")
	end)

	it("race HUD shows the lobby and countdown", function()
		local grid = Races.List[1]
		M.moveTo(cleo, Vector3.new(grid.checkpoints[1][1], 1, grid.checkpoints[1][3] + 6))
		M.advance(9)
		invoke(cleo, "DespawnVehicle")
		M.advance(9)
		invoke(cleo, "SpawnVehicle", "scoot")
		M.advance(0.5)
		sitIn(cleo, vehicleOf(cleo))
		expect((invoke(cleo, "JoinRace", "grid_sprint"))).toBeTruthy()
		M.advance(1)
		expect(gui.Race.Visible).toBeTruthy()
		click(gui, "Leave race")
		M.advance(0.5)
		expect(gui.Race.Visible).toBeFalsy()
		sitIn(cleo, nil)
		noErrors("race hud")
	end)
end)

describe("v0.3 playability", function()
	local cleo = M.localPlayer
	local gui = cleo.PlayerGui.HalcyonUI
	local CAS = M.services.ContextActionService
	local function buttons(root, text)
		local out = {}
		for _, d in root:GetDescendants() do
			if d.ClassName == "TextButton" and d.Text and tostring(d.Text):find(text, 1, true) then
				table.insert(out, d)
			end
		end
		return out
	end
	local function click(root, text)
		local list = buttons(root, text)
		assert(#list > 0, "no button " .. text)
		list[1].Activated:Fire()
		M.advance(0.4)
	end

	it("welcome screen with controls shows once and is remembered", function()
		M.advance(1)
		local welcome = gui:FindFirstChild("Welcome")
		assert(welcome, "welcome screen not shown")
		click(welcome, "Let's go!")
		expect(gui:FindFirstChild("Welcome")).toBe(nil)
		expect(data(cleo).tutorial.guideSeen).toBeTruthy()
		noErrors("welcome")
	end)

	it("the NEXT banner always says what to do", function()
		M.advance(0.5)
		local banner = gui.NextBanner
		expect(banner.Visible).toBeTruthy()
		local text = ""
		for _, d in banner:GetDescendants() do
			if d.ClassName == "TextLabel" and #tostring(d.Text) > #text then
				text = tostring(d.Text)
			end
		end
		expect(#text).toBeGreaterThan(8)
		expect(M.workspace:FindFirstChild("GuideArrow") ~= nil).toBeTruthy()
	end)

	it("people with a side mission get a blue ? marker", function()
		local q = data(cleo).quests
		q.active.ch1_arrival = nil
		q.completed.ch1_arrival = true
		Quests.refresh(cleo)
		M.advance(2.5)
		local rosa = npc("rosa")
		local marker = rosa.Head:FindFirstChild("QuestMarker")
		assert(marker, "no marker over Rosa")
		expect(marker.Mark.Text).toBe("?")
		noErrors("markers")
	end)

	it("🚗 CAR button brings your car", function()
		invoke(cleo, "DespawnVehicle")
		M.advance(9)
		click(gui, "CAR")
		M.advance(0.5)
		expect(vehicleOf(cleo) ~= nil).toBeTruthy()
		noErrors("car button")
	end)

	it("asking for a car in the middle of a block puts it on the nearest real street", function()
		local CityLayout = use("src/shared/Domain/CityLayout")
		invoke(dee, "DespawnVehicle")
		M.moveTo(dee, Vector3.new(0, 1, 120)) -- a block centre, far from the road centre lines
		M.advance(9)
		local ok, err = invoke(dee, "SpawnVehicle", "scoot")
		expect(ok).toBeTruthy()
		local car = vehicleOf(dee)
		local p = car.PrimaryPart.Position
		local road = CityLayout.nearestRoad(p.X, p.Z, 5)
		expect(road ~= nil).toBeTruthy() -- the car sits on a road centre line
		-- inside a home (far above the city) it explains what to do instead of failing
		M.moveTo(dee, Vector3.new(0, 3000, 0))
		M.advance(9)
		local ok2, why = invoke(dee, "SpawnVehicle", "scoot")
		expect(ok2).toBeFalsy()
		expect(why:find("outside") ~= nil).toBeTruthy()
		M.moveTo(dee, Vector3.new(0, 1, 120))
		_ = err
		noErrors("car on road")
	end)

	it("free car stands give anyone a City Rental (and it can't be summoned otherwise)", function()
		local stand = tagged("RentalStand")
		M.advance(9)
		trigger(stand, dee)
		local car = vehicleOf(dee)
		assert(car, "no rental")
		expect(car:GetAttribute("VehicleId")).toBe("rental_hatch")
		expect((invoke(dee, "SpawnVehicle", "rental_hatch"))).toBeFalsy()
		noErrors("rental")
	end)

	it("shop counters sell an XP treat (cash only)", function()
		Economy.grantCash(dee, 1000, "admin")
		local cash = data(dee).cash
		trigger(tagged("BoostCounter"), dee)
		expect(data(dee).cash).toBe(cash - 60)
		local xp = data(dee).xp
		Economy.addXp(dee, 100)
		expect(data(dee).xp).toBe(xp + 110)
		data(dee).cash = 10
		local before = data(dee).cash
		trigger(tagged("BoostCounter"), dee)
		expect(data(dee).cash).toBe(before) -- can't afford: nothing charged
		noErrors("boost")
	end)

	it("full-screen map: opens with M, tap a place to set GPS, legend filters", function()
		local HUD = use("src/client/Controllers/HUD")
		HUD.setGps(nil)
		CAS.actions.HalcyonMap("HalcyonMap", Enum.UserInputState.Begin)
		M.advance(0.6)
		local map = gui:FindFirstChild("MapScreen")
		assert(map, "map didn't open")
		expect(#map:GetDescendants()).toBeGreaterThan(200) -- roads, land, icons
		click(map, "Jobs") -- legend toggle re-renders
		map = gui:FindFirstChild("MapScreen")
		local spire = map:FindFirstChild("spire_lobby", true)
		assert(spire, "no Spire icon")
		spire.Activated:Fire()
		M.advance(0.4)
		expect(HUD.target() ~= nil).toBeTruthy()
		expect(gui:FindFirstChild("MapScreen")).toBe(nil)
		noErrors("map screen")
	end)

	it("Guide tab renders suggestions from real progress", function()
		use("src/client/Controllers/Phone").open("guide")
		M.advance(0.5)
		local found = false
		for _, d in gui:GetDescendants() do
			if d.ClassName == "TextLabel" and tostring(d.Text):find("What should I do now", 1, true) then
				found = true
			end
		end
		expect(found).toBeTruthy()
		use("src/client/Controllers/Phone").close()
		noErrors("guide tab")
	end)
end)
