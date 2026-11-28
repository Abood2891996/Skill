--!strict
-- MONETIZATION CATALOGUE
-- IDs are 0 until the owner creates the products on the Creator Dashboard (see docs/RUNBOOK.md).
-- While an id is 0 the store shows the item as "Coming soon" and never opens a prompt.
--
-- Principles (enforced in code where possible):
--  * The exact Robux price and exact contents are shown BEFORE the Roblox prompt.
--  * No paid random rewards (no loot boxes), no premium currency that hides real prices.
--  * Story, jobs and every activity are fully playable for free.
--  * Paid performance is capped at the best cash-earnable level (see Config/Vehicles).
--  * Bought cash never counts toward "Earned" leaderboards or Reputation.
--  * No countdown timers or "only X left" pressure on Robux items.
local Products = {
	GamePasses = {
		VIP = {
			id = 0,
			price = 399,
			name = "Halcyon VIP",
			summary = "Velvet Lounge access, gold nameplate, +4 garage slots, +10% job pay, VIP title.",
			perks = { "vip_lounge", "nameplate_gold", "garage_plus4", "job_pay_10", "title_vip" },
		},
		SignatureGarage = {
			id = 0,
			price = 549,
			name = "Signature Garage",
			summary = "Two Signature cars (Lumen GT, Coral Cruiser), +6 garage slots and a showroom at your home.",
			perks = { "vehicle_lumen_gt", "vehicle_coral_cruiser", "garage_plus6", "home_showroom" },
		},
		PenthouseKey = {
			id = 0,
			price = 799,
			name = "Skyline Penthouse Key",
			summary = "Own the penthouse at the top of the Skyline Spire: sky pool, DJ booth, private elevator.",
			perks = { "property_spire_penthouse" },
		},
		SeasideVilla = {
			id = 0,
			price = 699,
			name = "Coral Seaside Villa",
			summary = "A private cove villa with an infinity pool and its own boat dock.",
			perks = { "property_sea_villa" },
		},
		PartyHost = {
			id = 0,
			price = 249,
			name = "Party Host Kit",
			summary = "Host Open Houses for up to 2x guests, a fireworks button and party lights at home, 'Host of the Bay' title.",
			perks = { "host_double_guests", "host_fireworks", "host_lights", "title_host" },
		},
		NeonPlates = {
			id = 0,
			price = 99,
			name = "Custom Plates",
			summary = "Write your own licence plate text (filtered) on every car you own.",
			perks = { "custom_plates" },
		},
	},
	-- Developer products: repeatable purchases. Each grant is idempotent per PurchaseId.
	DeveloperProducts = {
		Cash_S = {
			id = 0,
			price = 49,
			name = "Pocket Money",
			summary = "+$8,000 cash.",
			grant = { cash = 8_000 },
		},
		Cash_M = {
			id = 0,
			price = 199,
			name = "Payday",
			summary = "+$40,000 cash.",
			grant = { cash = 40_000 },
		},
		Cash_L = {
			id = 0,
			price = 699,
			name = "Windfall",
			summary = "+$160,000 cash.",
			grant = { cash = 160_000 },
		},
		CityFireworks = {
			id = 0,
			price = 99,
			name = "Sky Show",
			summary = "A two-minute fireworks show over the bay for the whole server, with your name on the city screens.",
			grant = { event = "sky_show" },
		},
		BillboardSpot = {
			id = 0,
			price = 39,
			name = "Billboard Shout-out",
			summary = "Your (filtered) message on the Grid billboards for 10 minutes.",
			grant = { event = "billboard_message" },
		},
	},
	-- Roblox Subscriptions (monthly, cancel any time). Configure on the Creator Dashboard.
	Subscriptions = {
		Insider = {
			id = "", -- subscription ids are strings like "EXP-123..."
			name = "Halcyon Insider",
			summary = "Each month: an exclusive paint, the Insider title, +$1,500 on each daily stamp, Insider Lounge access.",
			perks = { "insider_paint_monthly", "title_insider", "stamp_bonus_1500", "vip_lounge" },
		},
	},
	-- Players must never feel tricked. These caps protect younger players and the economy.
	Limits = {
		MaxCashProductsPerDay = 5, -- the store hides cash bundles after this many in a day
	},
}

return Products
