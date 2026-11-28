--!strict
-- Lumen Shards: 30 fragments of the city's lost power core, hidden around the bay.
-- Positions are offsets from each district centre. Some need a boat, some a rooftop climb.
local Shards = {
	{ id = "shard_01", district = "port", offset = { -150, 6, 380 }, hint = "Where the last ferry ties up." },
	{
		id = "shard_02",
		district = "port",
		offset = { 120, 30, -380 },
		hint = "On top of the old control tower.",
	},
	{ id = "shard_03", district = "port", offset = { -260, 2, -120 }, hint = "Under the longest pier." },
	{ id = "shard_04", district = "grid", offset = { 0, 430, 0 }, hint = "Higher than everyone." },
	{
		id = "shard_05",
		district = "grid",
		offset = { -250, 4, -220 },
		hint = "Behind the newsroom's dumpsters.",
	},
	{
		id = "shard_06",
		district = "grid",
		offset = { 230, 90, 210 },
		hint = "A rooftop garden nobody waters.",
	},
	{
		id = "shard_07",
		district = "grid",
		offset = { 60, 4, 260 },
		hint = "The fountain that never turns off.",
	},
	{
		id = "shard_08",
		district = "bazaar",
		offset = { -280, 4, 140 },
		hint = "The quietest stall on the Mile.",
	},
	{ id = "shard_09", district = "bazaar", offset = { 260, 44, -140 }, hint = "On the dealership's sign." },
	{ id = "shard_10", district = "bazaar", offset = { 20, 4, -150 }, hint = "Under the market awnings." },
	{
		id = "shard_11",
		district = "maple",
		offset = { 220, 4, 230 },
		hint = "The treehouse in Maple Commons.",
	},
	{ id = "shard_12", district = "maple", offset = { -240, 4, 200 }, hint = "A mailbox with no house." },
	{ id = "shard_13", district = "maple", offset = { 0, 30, 0 }, hint = "The water tower." },
	{
		id = "shard_14",
		district = "crestview",
		offset = { -260, 40, -230 },
		hint = "The lookout's telescope.",
	},
	{ id = "shard_15", district = "crestview", offset = { 240, 40, 200 }, hint = "A hedge maze's heart." },
	{
		id = "shard_16",
		district = "crestview",
		offset = { 180, 70, -150 },
		hint = "The Ashgrove gate's lion.",
	},
	{ id = "shard_17", district = "ironworks", offset = { 0, 64, -140 }, hint = "The foundry chimney." },
	{
		id = "shard_18",
		district = "ironworks",
		offset = { -240, 4, 230 },
		hint = "Inside a stack of containers.",
	},
	{ id = "shard_19", district = "ironworks", offset = { 230, 4, -230 }, hint = "Where the rails end." },
	{ id = "shard_20", district = "coral", offset = { -580, 2, 100 }, hint = "The west end of the sand." },
	{ id = "shard_21", district = "coral", offset = { 600, 2, 110 }, hint = "A cove only boats can reach." },
	{ id = "shard_22", district = "coral", offset = { 380, 34, 0 }, hint = "The resort's crown." },
	{ id = "shard_23", district = "coral", offset = { 0, -6, 220 }, hint = "On the seabed near the buoy." },
	{ id = "shard_24", district = "neonpier", offset = { 100, 80, 60 }, hint = "The top of the Halo Wheel." },
	{
		id = "shard_25",
		district = "neonpier",
		offset = { -150, 4, -120 },
		hint = "Behind the arcade's back door.",
	},
	{ id = "shard_26", district = "neonpier", offset = { 160, 2, 150 }, hint = "The end of the pier." },
	{ id = "shard_27", district = "undercity", offset = { -80, 4, 60 }, hint = "Below." },
	{ id = "shard_28", district = "undercity", offset = { 80, 4, -60 }, hint = "Further below." },
	{ id = "shard_29", district = "undercity", offset = { 0, 4, 90 }, hint = "The vault door." },
	{
		id = "shard_30",
		district = "grid",
		offset = { -300, 4, 260 },
		hint = "Only appears after midnight.",
		nightOnly = true,
	},
}

return {
	Shards = Shards,
	RewardPerShard = { cash = 750, rep = 10 },
	Milestones = {
		{ count = 10, cash = 10_000 },
		{ count = 20, cosmetic = "trail_lumen" },
		{ count = 30, title = "title_shard_seeker", cash = 50_000 },
	},
	CollectRadius = 14,
}
