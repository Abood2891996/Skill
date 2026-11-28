--!strict
-- Every number that shapes the economy lives here so balancing never needs code changes.
-- Design targets (see docs/GAME_DESIGN_DOCUMENT.md §Economy):
--   * first hour: ~$8k earned -> first car + first house within ~2 hours
--   * mid game (level 15): ~$25k/hour
--   * Ashgrove Estate ($2.5M) is a ~60-90 hour goal for a free player
local Economy = {
	StartingCash = 500,
	MaxCash = 2_000_000_000, -- hard ceiling, guards against overflow/exploit math
	MaxSingleGrant = 5_000_000, -- any single server-side grant above this is refused and logged

	-- Player level from total XP: xpForLevel(n) = Base * n^Exponent
	Level = {
		Base = 120,
		Exponent = 1.55,
		Max = 100,
	},

	-- Job levels (1..10) multiply pay
	JobLevelPayBonus = 0.08, -- +8% pay per job level above 1
	JobXpPerLevel = 400,
	JobMaxLevel = 10,

	-- Daily "Ledger Stamps": one stamp per day you play. Stamps are never lost when you
	-- miss days (no streak punishment). Rewards unlock at cumulative stamp counts.
	StampRewards = {
		{ stamps = 1, cash = 1_000 },
		{ stamps = 3, cash = 2_500 },
		{ stamps = 5, cosmetic = "paint_harbor_teal" },
		{ stamps = 7, cash = 6_000 },
		{ stamps = 10, title = "title_regular" },
		{ stamps = 14, cash = 12_000 },
		{ stamps = 21, cosmetic = "plate_frame_gold" },
		{ stamps = 30, title = "title_halcyonite" },
		{ stamps = 45, cash = 40_000 },
		{ stamps = 60, cosmetic = "trail_ember" },
	},

	-- District prosperity (0..100). Player activity in a district raises it; it decays slowly.
	Prosperity = {
		Start = 50,
		Min = 0,
		Max = 100,
		DecayPerHour = 4, -- drifts back toward Start
		JobContribution = 0.6,
		EventContribution = 3,
		-- Prices in a district scale between these multipliers based on prosperity.
		-- Busy districts get slightly pricier shops but pay more for jobs.
		PriceMultiplier = { Low = 0.9, High = 1.1 },
		PayMultiplier = { Low = 0.95, High = 1.2 },
	},

	-- Selling back items returns a fraction of what was paid in cash (never Robux).
	ResaleRate = 0.6,

	-- Premium (Roblox Premium membership) cosmetic thank-you; no gameplay power.
	PremiumDailyBonus = 500,
}

return Economy
