--!strict
-- World events run on a schedule per server. They are what makes the city feel alive
-- between missions: each changes the city for a few minutes and gives a reason to go somewhere.
local Events = {
	{
		id = "market_rush",
		name = "Market Rush",
		district = "bazaar",
		duration = 300,
		weight = 3,
		description = "Bazaar Mile shops run 30% off. Couriers earn double.",
		effects = { shopDiscount = 0.3, jobPay = { courier = 2 } },
	},
	{
		id = "neon_night",
		name = "Neon Night",
		district = "neonpier",
		duration = 360,
		weight = 2,
		nightOnly = true,
		description = "The pier lights up. Dance on the Tideline Stage for reputation.",
		effects = { repZone = "stage" },
	},
	{
		id = "storm_front",
		name = "Storm Front",
		district = "ironworks",
		duration = 300,
		weight = 2,
		description = "A storm rolls in. Emergency calls double; firefighters and paramedics earn +50%.",
		effects = { weather = "storm", jobPay = { firefighter = 1.5, paramedic = 1.5 } },
	},
	{
		id = "ferry_festival",
		name = "Ferry Festival",
		district = "port",
		duration = 300,
		weight = 2,
		description = "Food stalls on the docks and a boat race around the bay.",
		effects = { race = "bay_loop" },
	},
	{
		id = "golden_hour",
		name = "Golden Hour Gala",
		district = "crestview",
		duration = 300,
		weight = 1,
		description = "Crestview opens its gates. Tour Open Houses for bonus reputation.",
		effects = { openHouseRepMultiplier = 2 },
	},
	{
		id = "block_party",
		name = "Maple Block Party",
		district = "maple",
		duration = 300,
		weight = 2,
		description = "Music in Maple Commons. Baristas get swamped; tips triple.",
		effects = { jobPay = { barista = 3 } },
	},
	{
		id = "blackout_echo",
		name = "Blackout Echo",
		district = "grid",
		duration = 180,
		weight = 1,
		description = "The Grid flickers dark for three minutes. Lumen Shards glow brighter and can be seen through walls.",
		effects = { lightsOut = true, shardReveal = true },
	},
}

return {
	List = Events,
	IntervalMin = 360, -- seconds between events
	IntervalMax = 600,
	DayLengthMinutes = 24, -- one in-game day = 24 real minutes
}
