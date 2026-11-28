-- END-TO-END SIMULATION: boots the real server (all services), plays the game as several
-- players, processes purchases, saves/loads data, then runs the real client UI against the
-- server through a RemoteFunction/RemoteEvent loopback and clicks real buttons.
-- Every error thrown in any coroutine (server or client) fails the suite.
local M = loadMock()

-- Configure test product ids BEFORE services load (MonetizationService indexes them).
local Products = use("src/shared/Config/Products")
Products.GamePasses.VIP.id = 5001
Products.GamePasses.SignatureGarage.id = 5002
Products.GamePasses.NeonPlates.id = 5006
Products.DeveloperProducts.Cash_S.id = 6001
Products.DeveloperProducts.CityFireworks.id = 6002
Products.DeveloperProducts.BillboardSpot.id = 6003

local function noErrors(context)
	local errs = M.takeErrors()
	if #errs > 0 then
		error((context or "") .. " runtime errors:\n  " .. table.concat(errs, "\n  "))
	end
end

local Net, Data, World, Quests, Jobs, Economy, Monet, Events, News, Props
local request

local function invoke(player, action, ...)
	local remote = M.services.ReplicatedStorage.Net.Request
	return M.run(function(...)
		return remote.OnServerInvoke(player, action, ...)
	end, ...)
end

local function data(player)
	local profile = Data.get(player)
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

local function npc(id)
	for _, m in M.workspace.NPCs:GetChildren() do
		if m:GetAttribute("NPC") == id then
			return m
		end
	end
	error("npc not found " .. id)
end

local function trigger(part, player, holdSeconds)
	local prompt = part:FindFirstChildOfClass("ProximityPrompt")
	assert(prompt, "no prompt on " .. tostring(part.Name))
	if holdSeconds then
		prompt.PromptButtonHoldBegan:Fire(player)
		M.advance(holdSeconds)
	end
	prompt.Triggered:Fire(player)
	M.advance(0.3)
end

local function talk(player, id)
	trigger(npc(id).HumanoidRootPart, player)
end

local function vec(p)
	return Vector3.new(p.x, p.y, p.z)
end

-- Completes the player's current job task like a real player: travel at a believable
-- speed, hold prompts for their duration, press stations in order.
local function workTask(player)
	for _ = 1, 12 do
		local view = Jobs.view(player)
		if not view or view.waiting or not view.step then
			return
		end
		local step = view.step
		M.advance(9) -- travel time (keeps speed below the anti-teleport limit)
		M.moveTo(player, vec(step.pos))
		M.advance(1)
		if step.kind == "hold" then
			local target = M.workspace:FindFirstChild("JobTarget")
			assert(target, "hold step without a JobTarget prompt")
			trigger(target, player, (step.seconds or 1) + 0.2)
		elseif step.kind == "sequence" then
			for _, station in step.order do
				if view.jobId == "mechanic" then
					invoke(player, "JobStation", station)
				else
					for _, s in M.services.CollectionService:GetTagged("JobStation") do
						if s:GetAttribute("Station") == station then
							trigger(s, player)
						end
					end
				end
			end
		end
		local after = Jobs.view(player)
		if after == nil or after.waiting then
			return
		end
	end
	error("task did not finish: " .. tostring(Jobs.view(player) and Jobs.view(player).step.kind))
end

local ava, ben
describe("Server boot", function()
	it("boots every service with no errors", function()
		use("src/server/init.server")
		M.advance(1)
		noErrors("boot")
		Net = use("src/server/Services/NetService")
		Data = use("src/server/Services/DataService")
		World = use("src/server/Services/WorldService")
		Quests = use("src/server/Services/QuestService")
		Jobs = use("src/server/Services/JobService")
		Economy = use("src/server/Services/EconomyService")
		Monet = use("src/server/Services/MonetizationService")
		Events = use("src/server/Services/EventService")
		News = use("src/server/Services/NewsService")
		Props = use("src/server/Services/PropertyService")
		expect(#Net.actions()).toBeGreaterThan(20)
		expect(Data.UsingMemoryStore).toBe(false)
	end)
end)

describe("New player journey (Chapter 1)", function()
	it("joins, loads a fresh save and gets the first mission", function()
		ava = M.addPlayer("Ava")
		M.advance(4)
		noErrors("join")
		local d = data(ava)
		expect(d ~= nil).toBeTruthy()
		expect(d.quests.active.ch1_arrival ~= nil).toBeTruthy()
		expect(#pushesOf(ava, "Locations")).toBe(1)
		expect(#pushesOf(ava, "State") > 0).toBeTruthy()
		-- first Ledger Stamp (+$1,000) on top of the $500 start
		expect(d.stamps.count).toBe(1)
		expect(d.cash).toBe(1500)
		expect(ava.leaderstats.Level.Value).toBe(1)
	end)

	it("talking to Marlo advances the story and sends dialogue", function()
		talk(ava, "marlo")
		noErrors("talk")
		expect(#pushesOf(ava, "Dialogue")).toBe(1)
		expect(data(ava).quests.active.ch1_arrival.stage).toBe(2)
	end)

	it("reaching the loft completes the first mission (server-detected position)", function()
		M.moveTo(ava, World.location("door_ferry_loft"))
		M.advance(1.5)
		noErrors("reach")
		local d = data(ava)
		expect(d.quests.completed.ch1_arrival).toBeTruthy()
		expect(d.titles.title_newcomer).toBeTruthy()
		expect(d.quests.active.ch1_first_shift ~= nil).toBeTruthy()
	end)

	it("works two courier tasks and gets paid", function()
		local before = data(ava).cash
		local ok = invoke(ava, "StartShift", "courier")
		expect(ok).toBeTruthy()
		expect(M.workspace.Vehicles:FindFirstChild("SwiftBox Van") ~= nil).toBeTruthy()
		workTask(ava)
		M.advance(3)
		workTask(ava)
		noErrors("courier")
		local d = data(ava)
		expect(d.cash).toBeGreaterThan(before + 300)
		expect(d.stats.jobsDone).toBe(2)
		expect(d.jobs.courier.tasks).toBe(2)
		expect(d.quests.active.ch1_first_shift.stage).toBe(2)
		invoke(ava, "EndShift")
		expect(M.workspace.Vehicles:FindFirstChild("SwiftBox Van")).toBe(nil)
	end)

	it("rejects a teleport straight to the drop-off", function()
		invoke(ava, "StartShift", "courier")
		local view = Jobs.view(ava)
		M.advance(0.5)
		-- jump far away instantly: the arrival must NOT count yet
		local target = vec(view.step.pos) + Vector3.new(0, 0, 0)
		local start = ava.Character.HumanoidRootPart.Position
		if (target - start).Magnitude > 120 then
			M.moveTo(ava, target)
			M.advance(0.45)
			expect(Jobs.view(ava).index).toBe(1)
		end
		invoke(ava, "EndShift")
		noErrors("teleport")
	end)

	it("finishes chapter-1 jobs quest with Marlo and summons the scoot", function()
		talk(ava, "marlo")
		expect(data(ava).quests.completed.ch1_first_shift).toBeTruthy()
		local ok = invoke(ava, "SpawnVehicle", "scoot")
		expect(ok).toBeTruthy()
		local again, why = invoke(ava, "SpawnVehicle", "scoot")
		expect(again).toBeFalsy()
		expect(type(why)).toBe("string")
		expect(data(ava).quests.active.ch1_wheels.stage).toBe(2)
		noErrors("scoot")
	end)
end)

describe("Economy actions", function()
	it("enforces level locks, prices and garage rules", function()
		local ok, why = invoke(ava, "BuyVehicle", "vale_aurora")
		expect(ok).toBeFalsy()
		expect(why:find("level") ~= nil).toBeTruthy()
		Economy.grantCash(ava, 30000, "admin")
		local cash = data(ava).cash
		expect((invoke(ava, "BuyVehicle", "pebble"))).toBeTruthy()
		expect(data(ava).cash).toBe(cash - 3500)
		expect((invoke(ava, "BuyVehicle", "pebble"))).toBeFalsy()
		expect((invoke(ava, "BuyVehicle", "lumen_gt"))).toBeFalsy() -- pass item, not for cash
		expect((invoke(ava, "BuyPaint", "pebble", "paint_midnight"))).toBeTruthy()
		expect(data(ava).vehicles.paint.pebble).toBe("paint_midnight")
		expect((invoke(ava, "BuyPaint", "pebble", "paint_harbor_teal"))).toBeFalsy() -- reward-only
		expect((invoke(ava, "SellVehicle", "scoot"))).toBeFalsy()
		noErrors("economy")
	end)

	it("buys a home, enters it, themes it and opens it", function()
		expect((invoke(ava, "BuyProperty", "maple_cottage"))).toBeTruthy()
		expect((invoke(ava, "EnterHome", "maple_cottage"))).toBeTruthy()
		expect(ava.Character.HumanoidRootPart.Position.Y).toBeGreaterThan(2000)
		expect((invoke(ava, "SetTheme", "maple_cottage", "theme_cozy"))).toBeTruthy()
		expect(data(ava).cosmetics.theme_cozy).toBeTruthy()
		expect((invoke(ava, "SetOpenHouse", true))).toBeTruthy()
		expect((invoke(ava, "EnterHome", "crest_villa"))).toBeFalsy()
		noErrors("home")
	end)

	it("lets a second player tour and like the Open House once", function()
		ben = M.addPlayer("Ben")
		M.advance(4)
		local ok, list = invoke(ben, "ListOpenHouses")
		expect(ok).toBeTruthy()
		expect(#list).toBe(1)
		expect(list[1].name).toBe("Ava")
		local repBefore = data(ava).rep
		expect((invoke(ben, "VisitHome", ava.UserId))).toBeTruthy()
		expect(ben.Character.HumanoidRootPart.Position.Y).toBeGreaterThan(2000)
		expect((invoke(ben, "LikeHome"))).toBeTruthy()
		expect((invoke(ben, "LikeHome"))).toBeFalsy()
		expect(data(ava).properties.likes).toBe(1)
		expect(data(ava).rep).toBeGreaterThan(repBefore)
		expect(data(ben).stats.toursTaken).toBe(1)
		noErrors("open house")
	end)

	it("co-op firefighting pays the helper and gives the crew bonus", function()
		M.moveTo(ava, World.location("fire_hq"))
		M.moveTo(ben, World.location("fire_hq"))
		M.advance(1)
		invoke(ava, "StartShift", "firefighter")
		invoke(ben, "StartShift", "firefighter")
		local benCash = data(ben).cash
		local view = Jobs.view(ava)
		M.advance(9)
		M.moveTo(ava, vec(view.step.pos))
		M.moveTo(ben, vec(view.step.pos))
		M.advance(1)
		-- find Ava's fire (both have one; pick the one at Ava's step)
		local target
		for _, c in M.workspace:GetChildren() do
			if c.Name == "JobTarget" and (c.Position - vec(Jobs.view(ava).step.pos)).Magnitude < 5 then
				target = c
			end
		end
		assert(target, "fire not found")
		for i = 1, 3 do
			local who = if i == 2 then ben else ava
			trigger(target, who, 3.2)
		end
		noErrors("coop")
		expect(data(ben).cash).toBeGreaterThan(benCash)
		expect(data(ava).jobs.firefighter.tasks).toBe(1)
		invoke(ava, "EndShift")
		invoke(ben, "EndShift")
	end)

	it("runs the barista and mechanic sequence jobs", function()
		invoke(ava, "StartShift", "barista")
		workTask(ava)
		expect(data(ava).jobs.barista.tasks).toBe(1)
		invoke(ava, "StartShift", "mechanic")
		workTask(ava)
		expect(data(ava).jobs.mechanic.tasks).toBe(1)
		invoke(ava, "StartShift", "taxi")
		workTask(ava)
		expect(data(ava).jobs.taxi.tasks).toBe(1)
		invoke(ava, "StartShift", "paramedic")
		workTask(ava)
		expect(data(ava).jobs.paramedic.tasks).toBe(1)
		invoke(ava, "EndShift")
		noErrors("sequence jobs")
	end)
end)

describe("Purchases (idempotent receipts)", function()
	local MS
	it("opens prompts only for configured products and respects the daily cap", function()
		MS = M.services.MarketplaceService
		expect((invoke(ava, "PromptPurchase", "product", "Cash_S"))).toBeTruthy()
		expect(M.prompts[#M.prompts].id).toBe(6001)
		local ok, why = invoke(ava, "PromptPurchase", "pass", "PartyHost")
		expect(ok).toBeFalsy()
		expect(why).toBe("Coming soon.")
		expect((invoke(ava, "PromptPurchase", "banana", "Cash_S"))).toBeFalsy()
	end)

	it("grants a cash product exactly once; bought cash is not 'earned'", function()
		local d = data(ava)
		local cash, earned = d.cash, d.stats.earned
		local decision =
			M.run(MS.ProcessReceipt, { PlayerId = ava.UserId, ProductId = 6001, PurchaseId = "r-1" })
		expect(decision).toBe(Enum.ProductPurchaseDecision.PurchaseGranted)
		expect(d.cash).toBe(cash + 8000)
		expect(d.stats.earned).toBe(earned)
		M.run(MS.ProcessReceipt, { PlayerId = ava.UserId, ProductId = 6001, PurchaseId = "r-1" })
		expect(d.cash).toBe(cash + 8000)
		noErrors("receipt")
	end)

	it("never double-grants when saving fails, and confirms after recovery", function()
		local d = data(ava)
		local cash = d.cash
		local store = M.dataStores.Halcyon_Profiles_v1
		store.failNext = 100
		local first =
			M.run(MS.ProcessReceipt, { PlayerId = ava.UserId, ProductId = 6001, PurchaseId = "r-2" })
		expect(first).toBe(Enum.ProductPurchaseDecision.NotProcessedYet)
		store.failNext = 0
		local second =
			M.run(MS.ProcessReceipt, { PlayerId = ava.UserId, ProductId = 6001, PurchaseId = "r-2" })
		expect(second).toBe(Enum.ProductPurchaseDecision.PurchaseGranted)
		expect(d.cash).toBe(cash + 8000)
		noErrors("save failure")
	end)

	it("waits for players who are not in the server", function()
		local decision = M.run(MS.ProcessReceipt, { PlayerId = 424242, ProductId = 6001, PurchaseId = "r-3" })
		expect(decision).toBe(Enum.ProductPurchaseDecision.NotProcessedYet)
	end)

	it("applies a game pass when purchased (perks + title)", function()
		M.ownedPasses[ava.UserId .. ":5001"] = true
		MS.PromptGamePassPurchaseFinished:Fire(ava, 5001, true)
		M.advance(0.3)
		expect(Monet.hasPerk(ava, "vip_lounge")).toBeTruthy()
		expect(Monet.hasPerk(ava, "custom_plates")).toBeFalsy()
		expect(data(ava).titles.title_vip).toBeTruthy()
		noErrors("pass")
	end)

	it("filters billboard shout-outs and shows them after purchase", function()
		local ok, filtered = invoke(ava, "SetShoutout", "hello badword")
		expect(ok).toBeTruthy()
		expect(filtered).toBe("hello #######")
		M.run(MS.ProcessReceipt, { PlayerId = ava.UserId, ProductId = 6003, PurchaseId = "r-4" })
		M.run(MS.ProcessReceipt, { PlayerId = ava.UserId, ProductId = 6002, PurchaseId = "r-5" })
		expect(#pushesOf(ben, "SkyShow")).toBe(1)
		noErrors("shoutout")
	end)

	it("hides cash bundles after the daily cap", function()
		data(ava).stats.cashProductsToday = 5
		local ok, why = invoke(ava, "PromptPurchase", "product", "Cash_S")
		expect(ok).toBeFalsy()
		expect(why:find("Daily limit") ~= nil).toBeTruthy()
	end)
end)

describe("World systems", function()
	it("collects a Lumen Shard once and refuses night-only shards by day", function()
		local shards = M.workspace.LumenShards
		local cash = data(ava).cash
		trigger(shards.shard_01, ava)
		trigger(shards.shard_01, ava)
		expect(data(ava).stats.shards).toBe(1)
		-- +$750 per shard (a daily mission may add its own reward on top)
		expect(data(ava).cash >= cash + 750).toBeTruthy()
		trigger(shards.shard_30, ava)
		expect(data(ava).shards.shard_30).toBe(nil)
		noErrors("shards")
	end)

	it("keeps the Undercity sealed until the story allows it", function()
		local before = ava.Character.HumanoidRootPart.Position
		for _, p in M.services.CollectionService:GetTagged("StoryProp") do
			if p:GetAttribute("PropId") == "undercity_hatch" then
				trigger(p, ava, 1.6)
			end
		end
		expect((ava.Character.HumanoidRootPart.Position - before).Magnitude < 1).toBeTruthy()
		noErrors("hatch")
	end)

	it("starts a world event and runs the day/night cycle", function()
		-- within one full cycle (gap <= 600s + duration) an event must be broadcast
		local seen = false
		for _ = 1, 20 do
			for _, args in pushesOf(ava, "WorldEvent") do
				if args[2] ~= nil then
					seen = true
				end
			end
			if seen then
				break
			end
			M.advance(50, 0.5)
		end
		noErrors("events")
		expect(seen).toBeTruthy()
		local clock = M.services.Lighting.ClockTime
		M.advance(60, 0.5)
		expect(M.services.Lighting.ClockTime ~= clock).toBeTruthy()
		noErrors("day/night")
	end)
end)

describe("Security", function()
	it("survives garbage input to every action without server errors", function()
		local fuzzer = M.addPlayer("Fuzzer")
		M.advance(3)
		local garbage = {
			{},
			{ 123 },
			{ {} },
			{ string.rep("x", 5000) },
			{ 0 / 0 },
			{ math.huge, -math.huge },
			{ "courier", "x", "y", "z", "w" },
			{ true },
			{ -1, "", false },
		}
		local kicks, fuzzed = 0, 0
		for _, action in Net.actions() do
			for _, args in garbage do
				if not fuzzer.Parent then
					-- malformed input piles up strikes and gets the client kicked: use a new one
					kicks += 1
					fuzzer = M.addPlayer("Fuzzer" .. kicks)
					M.advance(3)
				end
				invoke(fuzzer, action, table.unpack(args))
				M.advance(1.1)
			end
			fuzzed += 1
		end
		noErrors("fuzz")
		expect(fuzzed).toBe(#Net.actions())
		expect(kicks).toBeGreaterThan(0)
	end)

	it("rate-limits spam", function()
		local limited = false
		for _ = 1, 12 do
			local ok, why = invoke(ava, "ListOpenHouses")
			if not ok and why == "slow down" then
				limited = true
			end
		end
		expect(limited).toBeTruthy()
		M.advance(5)
	end)

	it("rejects unknown and non-string actions", function()
		expect((invoke(ava, "GiveMeMoney", 1e9))).toBeFalsy()
		expect((invoke(ava, 42))).toBeFalsy()
	end)
end)

describe("Saving", function()
	it("saves on leave, releases the lock and restores everything on rejoin", function()
		local d = data(ava)
		local cash, xp, userId = d.cash, d.xp, ava.UserId
		M.removePlayer(ava)
		M.advance(2)
		noErrors("leave")
		local record = M.dataStores.Halcyon_Profiles_v1.records["player_" .. userId]
		expect(record.meta.lock).toBe(nil)
		expect(record.data.cash).toBe(cash)
		expect(record.meta.receipts["r-1"] ~= nil).toBeTruthy()
		ava = M.addPlayer("Ava", { userId = userId })
		M.advance(4)
		local again = data(ava)
		expect(again.cash).toBe(cash)
		expect(again.xp).toBe(xp)
		expect(again.vehicles.owned.pebble).toBeTruthy()
		expect(again.quests.completed.ch1_first_shift).toBeTruthy()
		expect(again.stamps.count).toBe(1) -- same day: no second stamp
		noErrors("rejoin")
	end)

	it("refuses to load a save that another live server holds (no duplication)", function()
		local store = M.dataStores.Halcyon_Profiles_v1
		store.records.player_777 =
			{ data = { cash = 99 }, meta = { lock = { job = "other-server", time = os.time() } } }
		local p = M.addPlayer("Locked", { userId = 777 })
		M.advance(80, 0.5)
		expect(rawget(p, "_kicked") ~= nil).toBeTruthy()
		expect(store.records.player_777.data.cash).toBe(99)
		noErrors("lock")
	end)

	it("releases every profile on server shutdown", function()
		for _, fn in M.closeHandlers do
			M.run(fn)
		end
		for key, record in M.dataStores.Halcyon_Profiles_v1.records do
			if key ~= "player_777" then
				if record.meta.lock ~= nil then
					error(key .. " still locked after shutdown")
				end
			end
		end
		noErrors("shutdown")
	end)
end)

describe("Client UI against the live server", function()
	local cleo, gui
	local function buttons(text)
		local out = {}
		for _, d in gui:GetDescendants() do
			if d.ClassName == "TextButton" and d.Text and tostring(d.Text):find(text, 1, true) then
				table.insert(out, d)
			end
		end
		return out
	end
	local function click(text)
		local list = buttons(text)
		assert(#list > 0, "no button with text " .. text)
		list[1].Activated:Fire()
		M.advance(0.4)
	end

	it("boots the client, receives state and plays the intro", function()
		-- create the player object, start the client, then join (like Roblox does)
		cleo = M.new("Player")
		cleo.Name = "Cleo"
		cleo:SetProp("UserId", 3333)
		cleo:SetProp("DisplayName", "Cleo")
		cleo:SetProp("MembershipType", Enum.MembershipType.Premium)
		local pg = M.new("PlayerGui")
		pg.Name = "PlayerGui"
		pg.Parent = cleo
		local character = M.rig("Cleo")
		character.Parent = M.workspace
		cleo:SetProp("Character", character)
		M.setClient(cleo)
		use("src/client/init.client")
		cleo.Parent = M.services.Players
		M.services.Players.PlayerAdded:Fire(cleo)
		M.advance(25)
		noErrors("client boot")
		gui = cleo.PlayerGui.HalcyonUI
		expect(gui ~= nil).toBeTruthy()
		expect(data(cleo).tutorial.introSeen).toBeTruthy()
		-- Premium thank-you on the daily stamp
		expect(data(cleo).cash).toBe(500 + 1000 + 500)
	end)

	it("renders every Phone tab with real data", function()
		click("PHONE")
		for _, tab in { "Missions", "Jobs", "Garage", "Homes", "Store", "Me" } do
			click(tab)
			M.advance(1)
		end
		noErrors("phone tabs")
	end)

	it("starts a shift from the Jobs tab and shows the job panel", function()
		click("Jobs")
		click("Start shift")
		M.advance(1)
		noErrors("start shift click")
		expect(Jobs.view(cleo) ~= nil).toBeTruthy()
		expect(gui.Job.Visible).toBeTruthy()
		click("End shift")
		expect(Jobs.view(cleo)).toBe(nil)
	end)

	it("plays a dialogue with Marlo through the panel", function()
		talk(cleo, "marlo")
		M.advance(1)
		for _ = 1, 6 do
			local cont = buttons("Continue")
			local bye = buttons("Goodbye")
			if #cont > 0 then
				cont[1].Activated:Fire()
			elseif #bye > 0 then
				bye[1].Activated:Fire()
			end
			M.advance(1)
		end
		noErrors("dialogue")
		expect(data(cleo).quests.active.ch1_arrival.stage).toBe(2)
	end)

	it("store purchase goes through our confirm sheet, then Roblox's prompt", function()
		local before = #M.prompts
		click("PHONE")
		click("Store")
		click("R$ 49")
		expect(#M.prompts).toBe(before) -- not yet: our sheet first
		click("Continue")
		expect(#M.prompts).toBe(before + 1)
		noErrors("store")
	end)

	it("drives: the client controller spins the motors from seat input", function()
		invoke(cleo, "SpawnVehicle", "scoot")
		local car
		for _, v in M.workspace.Vehicles:GetChildren() do
			if v:GetAttribute("OwnerId") == cleo.UserId then
				car = v
			end
		end
		assert(car, "no car")
		local seat = car.DriveSeat
		cleo.Character.Humanoid.SeatPart = seat
		seat.ThrottleFloat = 1
		seat.SteerFloat = 1
		M.advance(0.5)
		local spinning = false
		for _, d in car:GetDescendants() do
			if d.Name == "Motor" and d.AngularVelocity ~= 0 then
				spinning = true
			end
		end
		expect(spinning).toBeTruthy()
		cleo.Character.Humanoid.SeatPart = nil
		M.advance(0.3)
		noErrors("driving")
	end)

	it("plays world effects: cutscene, fireworks, telescope, weather", function()
		local push = M.services.ReplicatedStorage.Net.Push
		push:FireClient(cleo, "Cutscene", "ledger")
		push:FireClient(cleo, "Fireworks", Vector3.new(0, 50, 0))
		push:FireClient(cleo, "SkyShow", { by = "Test", duration = 3 })
		push:FireClient(cleo, "Telescope", Vector3.new(0, 0, 0))
		M.workspace:SetAttribute("Weather", "storm")
		M.advance(20)
		M.workspace:SetAttribute("Weather", "clear")
		M.advance(1)
		noErrors("fx")
	end)
end)

describe("Warnings", function()
	it("logged no handler errors, start failures or UI render failures", function()
		local bad, kinds = {}, {}
		for _, w in M.warnings do
			if
				w:find("errored")
				or w:find("failed to start")
				or w:find("render failed")
				or w:find("build failed")
				or w:find("%[Jobs%]")
			then
				table.insert(bad, w)
			end
			local key = w:sub(1, 48)
			kinds[key] = (kinds[key] or 0) + 1
		end
		for k, n in kinds do
			print(string.format("    warn x%d: %s", n, k))
		end
		if #bad > 0 then
			error(table.concat(bad, "\n"))
		end
	end)
end)
