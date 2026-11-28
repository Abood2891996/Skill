--!strict
-- HALCYON: THE LUMEN LEDGER - quest data.
-- Quests are pure data consumed by Domain/QuestEngine. To add a quest, add a table here;
-- no new scripts are needed.
--
-- Objective types (see QuestEngine):
--   talk { npc }                        talk to an NPC
--   reach { location }                  enter a named location's radius
--   interact { target }                 use a story prop (ProximityPrompt)
--   job { job?, count }                 finish job tasks (any job if job is nil)
--   earn { amount }                     earn cash from jobs/quests (bought cash never counts)
--   vehicle_spawned { count }           summon a vehicle
--   buy_vehicle { vehicle? }            buy a vehicle (any if nil)
--   collect { district?, count }        collect Lumen Shards
--   visit_district { count }            visit N different districts
--   open_house { count }                tour other players' Open Houses
--   event_join { count }                take part in world events
--   stat { stat, min }                  a profile stat reaches a value (level, rep, shards, propertyTier, netWorth)
--   choice { choiceId, options }        pick one option; sets a story flag
--
-- Every quest has: a clear premise, a goal, stages, interactions and a reward.
local Q = {}

local function quest(def)
	table.insert(Q, def)
	return def
end

------------------------------------------------------------------ CHAPTER 1: THE LAST FERRY
quest({
	id = "ch1_arrival",
	kind = "main",
	chapter = 1,
	title = "The Last Ferry",
	premise = "You stepped off the last ferry of the night with $500, one bag and a postcard signed 'I.V.'",
	stages = {
		{
			text = "Find the dock master at Marlo's Dock Office.",
			objectives = { { type = "talk", npc = "marlo" } },
		},
		{
			text = "Check out your rent-free Ferry Loft.",
			objectives = { { type = "reach", location = "door_ferry_loft" } },
		},
	},
	rewards = { cash = 500, xp = 80, title = "title_newcomer" },
})
quest({
	id = "ch1_first_shift",
	kind = "main",
	chapter = 1,
	title = "Honest Work",
	premise = "Marlo says Halcyon respects two things: hard work and a full wallet. Start with the first.",
	requires = { "ch1_arrival" },
	stages = {
		{
			text = "Finish 2 tasks at any job (open the Phone > Jobs).",
			objectives = { { type = "job", count = 2 } },
		},
		{ text = "Report back to Marlo.", objectives = { { type = "talk", npc = "marlo" } } },
	},
	rewards = { cash = 1_500, xp = 150, rep = 10 },
})
quest({
	id = "ch1_wheels",
	kind = "main",
	chapter = 1,
	title = "Wheels of Your Own",
	premise = "The bay is big. Marlo left you his old Bay Scoot - it's in your garage.",
	requires = { "ch1_first_shift" },
	stages = {
		{
			text = "Get a car: press 🚗 CAR (or C), or take a FREE CAR at a green stand.",
			objectives = { { type = "vehicle_spawned", count = 1 } },
		},
		{
			text = "Ride to the SwiftBox Courier Hub in Bazaar Mile.",
			objectives = { { type = "reach", location = "courier_hub" } },
		},
		{ text = "Visit 3 different districts.", objectives = { { type = "visit_district", count = 3 } } },
	},
	rewards = { cash = 1_000, xp = 150 },
})
quest({
	id = "ch1_postcard",
	kind = "main",
	chapter = 1,
	title = "Return to Sender",
	premise = "The postcard shows the Skyline Spire glowing teal - something it hasn't done since the Blackout.",
	requires = { "ch1_wheels" },
	stages = {
		{
			text = "Show the postcard at the Halcyon Wire Newsroom.",
			objectives = { { type = "reach", location = "wire_newsroom" } },
		},
		{ text = "Talk to the reporter, Juno Park.", objectives = { { type = "talk", npc = "juno" } } },
	},
	rewards = { cash = 2_000, xp = 200, rep = 15 },
})

------------------------------------------------------------------ CHAPTER 2: NEON HUSTLE
quest({
	id = "ch2_scoop",
	kind = "main",
	chapter = 2,
	title = "The Scoop",
	premise = "Juno has chased the Iris Vale story for ten years. Fresh eyes might see what she missed.",
	requires = { "ch1_postcard" },
	stages = {
		{
			text = "Find three clues about Iris Vale.",
			objectives = {
				{ type = "interact", target = "clue_spire_plaque", label = "Spire dedication plaque" },
				{ type = "interact", target = "clue_cityhall_archive", label = "City Hall archive" },
				{ type = "interact", target = "clue_arcade_poster", label = "Faded arcade poster" },
			},
		},
		{ text = "Bring the clues to Juno.", objectives = { { type = "talk", npc = "juno" } } },
	},
	rewards = { cash = 3_000, xp = 300, rep = 25 },
})
quest({
	id = "ch2_pier",
	kind = "main",
	chapter = 2,
	title = "High Score",
	premise = "The arcade poster names Dex Okafor - Neon Pier's arcade owner and a former Vale Foundry engineer.",
	requires = { "ch2_scoop" },
	stages = {
		{ text = "Find Dex at the Pixel Palace Arcade.", objectives = { { type = "talk", npc = "dex" } } },
		{
			text = "Dex won't talk to strangers. Reach player level 5.",
			objectives = { { type = "stat", stat = "level", min = 5 } },
		},
		{
			text = "Beat Dex's old cabinet, 'Foundry Run'.",
			objectives = { { type = "interact", target = "arcade_cabinet" } },
		},
		{ text = "Talk to Dex.", objectives = { { type = "talk", npc = "dex" } } },
	},
	rewards = { cash = 4_000, xp = 400, rep = 30 },
})
quest({
	id = "ch2_name",
	kind = "main",
	chapter = 2,
	title = "Making a Name",
	premise = "Dex says the old Foundry crowd only trusts people the city trusts.",
	requires = { "ch2_pier" },
	stages = {
		{
			text = "Earn 100 Reputation (jobs, events and helping others).",
			objectives = { { type = "stat", stat = "rep", min = 100 } },
		},
		{ text = "Take part in a city event.", objectives = { { type = "event_join", count = 1 } } },
	},
	rewards = { cash = 5_000, xp = 500 },
})

------------------------------------------------------------------ CHAPTER 3: OLD MONEY
quest({
	id = "ch3_invitation",
	kind = "main",
	chapter = 3,
	title = "An Invitation",
	premise = "Victor Ashgrove - richest man in Halcyon - has heard a newcomer is asking about Iris Vale.",
	requires = { "ch2_name" },
	stages = {
		{
			text = "Crestview only opens its gates to residents. Own a home of tier 2 or above.",
			objectives = { { type = "stat", stat = "propertyTier", min = 2 } },
		},
		{
			text = "Go to the Ashgrove Estate gate.",
			objectives = { { type = "reach", location = "ashgrove_gate" } },
		},
		{ text = "Meet Victor Ashgrove.", objectives = { { type = "talk", npc = "victor" } } },
	},
	rewards = { cash = 6_000, xp = 600, rep = 30 },
})
quest({
	id = "ch3_favour",
	kind = "main",
	chapter = 3,
	title = "A Favour for the Ashgroves",
	premise = "Victor wants parcels delivered 'discreetly'. Juno wants to know what's inside them.",
	requires = { "ch3_invitation" },
	stages = {
		{
			text = "Complete 3 SwiftBox courier deliveries.",
			objectives = { { type = "job", job = "courier", count = 3 } },
		},
		{
			text = "Victor and Juno both want the last parcel. Who gets it?",
			objectives = {
				{
					type = "choice",
					choiceId = "parcel",
					options = {
						{ id = "victor", label = "Deliver it to Victor, sealed.", flag = "sided_ashgrove" },
						{ id = "juno", label = "Let Juno open it first.", flag = "sided_juno" },
					},
				},
			},
		},
	},
	rewards = { cash = 8_000, xp = 700, rep = 40 },
})
quest({
	id = "ch3_key",
	kind = "main",
	chapter = 3,
	title = "The Foundry Key",
	premise = "Inside the parcel: an old brass key stamped VALE FOUNDRY - MAINTENANCE.",
	requires = { "ch3_favour" },
	stages = {
		{ text = "Ask Marlo about the key.", objectives = { { type = "talk", npc = "marlo" } } },
		{
			text = "Visit the Old Vale Foundry in Ironworks.",
			objectives = { { type = "reach", location = "foundry" } },
		},
	},
	rewards = { cash = 8_000, xp = 800 },
})

------------------------------------------------------------------ CHAPTER 4: UNDERCURRENT
quest({
	id = "ch4_hatch",
	kind = "main",
	chapter = 4,
	title = "Undercurrent",
	premise = "Marlo finally admits it: he was Iris Vale's foreman. The night of the Blackout, she went below.",
	requires = { "ch3_key" },
	stages = {
		{
			text = "Reach player level 10 - the tunnels are no place for beginners.",
			objectives = { { type = "stat", stat = "level", min = 10 } },
		},
		{
			text = "Open the Sealed Maintenance Hatch.",
			objectives = { { type = "interact", target = "undercity_hatch" } },
		},
		{
			text = "Find the Lumen Vault in the Undercity.",
			objectives = { { type = "reach", location = "ledger_vault" } },
		},
	},
	rewards = { cash = 12_000, xp = 1_000, rep = 50 },
})
quest({
	id = "ch4_ledger",
	kind = "main",
	chapter = 4,
	title = "The Lumen Ledger",
	premise = "The vault door is held shut by three shard sockets.",
	requires = { "ch4_hatch" },
	stages = {
		{
			text = "Collect 3 Lumen Shards in the Undercity.",
			objectives = { { type = "collect", district = "undercity", count = 3 } },
		},
		{ text = "Read the Lumen Ledger.", objectives = { { type = "interact", target = "ledger_book" } } },
	},
	rewards = { cash = 15_000, xp = 1_200, rep = 60 },
})

------------------------------------------------------------------ CHAPTER 5: THE LUMEN HEART
quest({
	id = "ch5_heart",
	kind = "main",
	chapter = 5,
	title = "Pieces of the Heart",
	premise = "The Ledger explains everything: Iris broke the Lumen Heart into 30 shards so nobody could own the city's power.",
	requires = { "ch4_ledger" },
	stages = {
		{
			text = "Collect 15 Lumen Shards anywhere in the bay.",
			objectives = { { type = "stat", stat = "shards", min = 15 } },
		},
		{ text = "Bring them to Dex to rebuild the Heart.", objectives = { { type = "talk", npc = "dex" } } },
	},
	rewards = { cash = 20_000, xp = 1_500, rep = 80 },
})
quest({
	id = "ch5_ascent",
	kind = "main",
	chapter = 5,
	title = "The Ascent",
	premise = "The Heart has to be set back into the Spire's crown, 420 studs above the Grid.",
	requires = { "ch5_heart" },
	stages = {
		{
			text = "Reach the Skyline Spire rooftop.",
			objectives = { { type = "reach", location = "spire_roof" } },
		},
		{
			text = "The Heart is in your hands. Victor is waiting with an offer.",
			objectives = {
				{
					type = "choice",
					choiceId = "heart",
					options = {
						{
							id = "public",
							label = "Light the whole city. Halcyon's power belongs to everyone.",
							flag = "ending_public",
						},
						{
							id = "private",
							label = "Sell the Heart to Victor Ashgrove.",
							flag = "ending_private",
						},
					},
				},
			},
		},
	},
	rewards = { cash = 25_000, xp = 2_000, rep = 100 },
	-- Ending-specific rewards (applied by QuestService when the flag is set)
	flagRewards = {
		ending_public = { title = "title_lightbringer", rep = 150, cosmetic = "trail_lumen" },
		ending_private = { title = "title_spire_heir", cash = 250_000 },
	},
})
quest({
	id = "ch5_headline",
	kind = "main",
	chapter = 5,
	title = "Front Page",
	premise = "Juno is writing the story of the decade. It has your name in it.",
	requires = { "ch5_ascent" },
	stages = { { text = "Talk to Juno at the newsroom.", objectives = { { type = "talk", npc = "juno" } } } },
	rewards = { cash = 10_000, xp = 1_000, rep = 50, news = "headline_finale" },
})

------------------------------------------------------------------ CHAPTER 6: THE SECOND LEDGER
quest({
	id = "ch6_static",
	kind = "main",
	chapter = 6,
	title = "Static",
	premise = "Weeks after the Spire lit up, the Halcyon Wire receives a transmission from beneath the city. It is signed 'I.V.'",
	requires = { "ch5_headline" },
	stages = {
		{ text = "Ask Juno about the transmission.", objectives = { { type = "talk", npc = "juno" } } },
		{
			text = "Return to the Lumen Vault.",
			objectives = { { type = "reach", location = "ledger_vault" } },
		},
	},
	rewards = { cash = 15_000, xp = 1_500, rep = 50 },
})
quest({
	id = "ch6_archive",
	kind = "main",
	chapter = 6,
	title = "The Deep Archive",
	premise = "Behind the Vault, a door that wasn't there before stands open.",
	requires = { "ch6_static" },
	stages = {
		{ text = "Find the Deep Archive.", objectives = { { type = "reach", location = "deep_archive" } } },
		{
			text = "Wake the archive terminal.",
			objectives = { { type = "interact", target = "archive_terminal" } },
		},
		{ text = "Speak to the Archivist.", objectives = { { type = "talk", npc = "archivist" } } },
	},
	rewards = { cash = 18_000, xp = 1_800, rep = 60 },
})
quest({
	id = "ch6_proof",
	kind = "main",
	chapter = 6,
	title = "Proof of Heart",
	premise = "The Archivist won't say more until you prove the city trusts you - and that you finished what Iris started.",
	requires = { "ch6_archive" },
	stages = {
		{ text = "Collect 25 Lumen Shards.", objectives = { { type = "stat", stat = "shards", min = 25 } } },
		{ text = "Finish 10 job tasks for the city.", objectives = { { type = "job", count = 10 } } },
		{ text = "Return to the Archivist.", objectives = { { type = "talk", npc = "archivist" } } },
	},
	rewards = { cash = 30_000, xp = 2_500, rep = 100 },
})
quest({
	id = "ch6_choice",
	kind = "main",
	chapter = 6,
	title = "The Second Ledger",
	premise = "Iris Vale is alive. She hands you the Second Ledger: the true record of the Blackout. What the city learns is up to you.",
	requires = { "ch6_proof" },
	stages = {
		{
			text = "Read the Second Ledger.",
			objectives = { { type = "interact", target = "second_ledger" } },
		},
		{
			text = "Decide Iris Vale's future.",
			objectives = {
				{
					type = "choice",
					choiceId = "iris",
					options = {
						{
							id = "reveal",
							label = "Tell Halcyon the truth: Iris Vale is alive.",
							flag = "iris_revealed",
						},
						{ id = "secret", label = "Keep her secret. Let her rest.", flag = "iris_secret" },
					},
				},
			},
		},
		{ text = "Tell Marlo.", objectives = { { type = "talk", npc = "marlo" } } },
	},
	rewards = { cash = 40_000, xp = 3_000, rep = 120 },
	flagRewards = {
		iris_revealed = { title = "title_truthteller", rep = 80 },
		iris_secret = { title = "title_keeper", cash = 60_000 },
	},
})

------------------------------------------------------------------ SIDE QUESTS
quest({
	id = "side_open_water",
	kind = "side",
	title = "Open Water",
	giver = "marlo",
	premise = "Marlo misses the sea. Take a boat out for him.",
	requires = { "ch1_wheels" },
	stages = {
		{
			text = "Own a boat (Harbor Skiff or better).",
			objectives = { { type = "buy_vehicle", class = "boat" } },
		},
		{ text = "Reach Lumen Marina.", objectives = { { type = "reach", location = "marina" } } },
		{
			text = "Find the shard under the longest pier.",
			objectives = { { type = "collect", district = "port", count = 1 } },
		},
	},
	rewards = { cash = 6_000, xp = 400, rep = 20 },
})
quest({
	id = "side_regular",
	kind = "side",
	title = "The Usual",
	giver = "rosa",
	premise = "Rosa at the Porchlight Café needs help with the morning rush.",
	requires = { "ch1_first_shift" },
	stages = {
		{
			text = "Complete 5 barista orders.",
			objectives = { { type = "job", job = "barista", count = 5 } },
		},
		{ text = "Talk to Rosa.", objectives = { { type = "talk", npc = "rosa" } } },
	},
	rewards = { cash = 3_500, xp = 300, rep = 25, cosmetic = "nameplate_latte" },
})
quest({
	id = "side_rookie",
	kind = "side",
	title = "Rookie Season",
	giver = "chief_ama",
	premise = "Chief Ama is short-handed at Station 9.",
	requires = { "ch1_first_shift" },
	stages = {
		{ text = "Put out 3 fires.", objectives = { { type = "job", job = "firefighter", count = 3 } } },
		{ text = "Report to Chief Ama.", objectives = { { type = "talk", npc = "chief_ama" } } },
	},
	rewards = { cash = 5_000, xp = 400, rep = 30 },
})
quest({
	id = "side_shard_hunter",
	kind = "side",
	title = "Shard Hunter",
	giver = "dex",
	premise = "Dex pays for every shard story you bring him.",
	requires = { "ch2_pier" },
	stages = {
		{ text = "Collect 10 Lumen Shards.", objectives = { { type = "stat", stat = "shards", min = 10 } } },
	},
	rewards = { cash = 10_000, xp = 600, rep = 40 },
})
quest({
	id = "side_open_house",
	kind = "side",
	title = "Good Neighbour",
	giver = "rosa",
	premise = "Halcyon is a city of neighbours. Go and see how others live.",
	requires = { "ch1_arrival" },
	stages = {
		{
			text = "Tour 3 Open Houses (Phone > Homes > Open Houses).",
			objectives = { { type = "open_house", count = 3 } },
		},
	},
	rewards = { cash = 2_500, xp = 250, rep = 30 },
})
quest({
	id = "side_dream_car",
	kind = "side",
	title = "The Aurora Dream",
	giver = "dex",
	premise = "Dex helped design the Vale Aurora. He wants to see one on the road again.",
	requires = { "ch2_pier" },
	stages = {
		{ text = "Own the Vale Aurora.", objectives = { { type = "buy_vehicle", vehicle = "vale_aurora" } } },
		{
			text = "Drive it to the Pixel Palace Arcade.",
			objectives = { { type = "reach", location = "arcade" } },
		},
	},
	rewards = { cash = 50_000, xp = 2_000, rep = 100, title = "title_courier_legend" },
})

quest({
	id = "side_street_legal",
	kind = "side",
	title = "Street Legal",
	giver = "dex",
	premise = "Dex wants to see if the newcomer can drive like the Foundry crew used to.",
	requires = { "ch2_pier" },
	stages = {
		{ text = "Finish 2 races (Phone > Jobs > Races).", objectives = { { type = "race", count = 2 } } },
		{ text = "Tell Dex how it went.", objectives = { { type = "talk", npc = "dex" } } },
	},
	rewards = { cash = 6_000, xp = 500, rep = 30 },
})

------------------------------------------------------------------ DAILY / WEEKLY POOLS
-- The DailyRotation module picks 3 dailies and 2 weeklies per period from these pools,
-- seeded by date so every server shows the same missions.
local Daily = {
	{
		id = "d_race",
		kind = "daily",
		title = "Green Light",
		stages = { { text = "Finish a race.", objectives = { { type = "race", count = 1 } } } },
		rewards = { cash = 2_000, xp = 200 },
	},
	{
		id = "d_courier3",
		kind = "daily",
		title = "Rush Hour Parcels",
		stages = {
			{
				text = "Make 3 courier deliveries.",
				objectives = { { type = "job", job = "courier", count = 3 } },
			},
		},
		rewards = { cash = 2_500, xp = 200 },
	},
	{
		id = "d_taxi3",
		kind = "daily",
		title = "Fare Game",
		stages = {
			{ text = "Drive 3 taxi fares.", objectives = { { type = "job", job = "taxi", count = 3 } } },
		},
		rewards = { cash = 2_500, xp = 200 },
	},
	{
		id = "d_any5",
		kind = "daily",
		title = "Busy Bee",
		stages = { { text = "Finish 5 tasks at any job.", objectives = { { type = "job", count = 5 } } } },
		rewards = { cash = 3_000, xp = 250 },
	},
	{
		id = "d_earn5k",
		kind = "daily",
		title = "Payday",
		stages = { { text = "Earn $5,000 from work.", objectives = { { type = "earn", amount = 5_000 } } } },
		rewards = { cash = 2_000, xp = 200 },
	},
	{
		id = "d_tour",
		kind = "daily",
		title = "City Tour",
		stages = {
			{
				text = "Visit 4 different districts.",
				objectives = { { type = "visit_district", count = 4 } },
			},
		},
		rewards = { cash = 1_500, xp = 150 },
	},
	{
		id = "d_shard",
		kind = "daily",
		title = "Glint in the Dark",
		stages = { { text = "Collect 1 Lumen Shard.", objectives = { { type = "collect", count = 1 } } } },
		rewards = { cash = 2_000, xp = 200 },
	},
	{
		id = "d_event",
		kind = "daily",
		title = "Be There",
		stages = { { text = "Join a city event.", objectives = { { type = "event_join", count = 1 } } } },
		rewards = { cash = 2_000, xp = 200 },
	},
	{
		id = "d_neighbour",
		kind = "daily",
		title = "Drop By",
		stages = { { text = "Tour 1 Open House.", objectives = { { type = "open_house", count = 1 } } } },
		rewards = { cash = 1_200, xp = 120 },
	},
	{
		id = "d_coop",
		kind = "daily",
		title = "Many Hands",
		stages = {
			{
				text = "Finish 2 firefighter or paramedic calls.",
				objectives = { { type = "job", jobs = { "firefighter", "paramedic" }, count = 2 } },
			},
		},
		rewards = { cash = 3_000, xp = 250 },
	},
	{
		id = "d_barista",
		kind = "daily",
		title = "Coffee Run",
		stages = {
			{ text = "Serve 4 café orders.", objectives = { { type = "job", job = "barista", count = 4 } } },
		},
		rewards = { cash = 2_000, xp = 200 },
	},
}
local Weekly = {
	{
		id = "w_races3",
		kind = "weekly",
		title = "Circuit Week",
		stages = { { text = "Finish 3 races.", objectives = { { type = "race", count = 3 } } } },
		rewards = { cash = 15_000, xp = 1_400, rep = 40 },
	},
	{
		id = "w_jobs40",
		kind = "weekly",
		title = "Pillar of the Bay",
		stages = { { text = "Finish 40 job tasks.", objectives = { { type = "job", count = 40 } } } },
		rewards = { cash = 25_000, xp = 2_000, rep = 60 },
	},
	{
		id = "w_earn75k",
		kind = "weekly",
		title = "Big Week",
		stages = { { text = "Earn $75,000 from work.", objectives = { { type = "earn", amount = 75_000 } } } },
		rewards = { cash = 20_000, xp = 1_800 },
	},
	{
		id = "w_events5",
		kind = "weekly",
		title = "Social Butterfly",
		stages = { { text = "Join 5 city events.", objectives = { { type = "event_join", count = 5 } } } },
		rewards = { cash = 15_000, xp = 1_500, rep = 50 },
	},
	{
		id = "w_shards5",
		kind = "weekly",
		title = "Treasure Map",
		stages = { { text = "Collect 5 Lumen Shards.", objectives = { { type = "collect", count = 5 } } } },
		rewards = { cash = 18_000, xp = 1_600 },
	},
	{
		id = "w_tours8",
		kind = "weekly",
		title = "House Hunter",
		stages = { { text = "Tour 8 Open Houses.", objectives = { { type = "open_house", count = 8 } } } },
		rewards = { cash = 12_000, xp = 1_200, rep = 60 },
	},
}

------------------------------------------------------------------ SEASONAL CHAINS
-- Active only during their season (Config/Seasons). Same missions return next year.
local Seasonal = {}
local function seasonal(def)
	def.kind = "seasonal"
	table.insert(Seasonal, def)
end
for _, season in
	{
		{
			id = "bloom",
			name = "Spring Bloom",
			hub = "maple_park",
			job = "barista",
			jobText = "café orders for the flower market",
			final = "Rosa",
			npc = "rosa",
		},
		{
			id = "tide",
			name = "Season of the Tide",
			hub = "boardwalk",
			job = nil,
			jobText = "races",
			final = "Marlo",
			npc = "marlo",
		},
		{
			id = "harvest",
			name = "Harvest Lights",
			hub = "spire_lobby",
			job = "courier",
			jobText = "lantern deliveries",
			final = "Juno",
			npc = "juno",
		},
		{
			id = "winter",
			name = "Winter Glow",
			hub = "fire_hq",
			job = "firefighter",
			jobText = "gift-drive call-outs",
			final = "Chief Ama",
			npc = "chief_ama",
		},
	}
do
	seasonal({
		id = "s_" .. season.id .. "_1",
		season = season.id,
		title = season.name .. ": Opening Day",
		premise = "The city is dressed up for " .. season.name .. ". Go and see it.",
		stages = {
			{ text = "Visit the celebration.", objectives = { { type = "reach", location = season.hub } } },
			{ text = "Join a city event.", objectives = { { type = "event_join", count = 1 } } },
		},
		rewards = { cash = 4_000, xp = 400, rep = 15 },
	})
	seasonal({
		id = "s_" .. season.id .. "_2",
		season = season.id,
		requires = { "s_" .. season.id .. "_1" },
		title = season.name .. ": Helping Hands",
		premise = "Busy season. The city needs " .. season.jobText .. ".",
		stages = {
			{
				text = "Help out: " .. season.jobText .. ".",
				objectives = if season.job
					then { { type = "job", job = season.job, count = 8 } }
					else { { type = "race", count = 3 } },
			},
		},
		rewards = { cash = 8_000, xp = 800, rep = 25 },
	})
	seasonal({
		id = "s_" .. season.id .. "_3",
		season = season.id,
		requires = { "s_" .. season.id .. "_2" },
		title = season.name .. ": Season's Pride",
		premise = season.final .. " has something for whoever made this season special.",
		stages = {
			{
				text = "Share the season: tour 2 Open Houses.",
				objectives = { { type = "open_house", count = 2, label = "Open Houses toured" } },
			},
			{ text = "See " .. season.final .. ".", objectives = { { type = "talk", npc = season.npc } } },
		},
		rewards = {
			cash = 12_000,
			xp = 1_200,
			rep = 40,
			title = "title_" .. season.id,
			cosmetic = "paint_" .. season.id,
		},
	})
end

return {
	Story = Q,
	Seasonal = Seasonal,
	Daily = Daily,
	Weekly = Weekly,
	DailyCount = 3,
	WeeklyCount = 2,
}
