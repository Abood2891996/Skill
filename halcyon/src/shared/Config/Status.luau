--!strict
-- Social class tiers by net worth (cash + resale value of what you own).
-- Reputation is separate and can ONLY be earned by playing (never bought).
local Status = {
	Tiers = {
		{ id = "newcomer", name = "Newcomer", minNetWorth = 0, color = { 180, 190, 200 } },
		{ id = "local", name = "Local", minNetWorth = 25_000, color = { 120, 210, 160 } },
		{ id = "professional", name = "Professional", minNetWorth = 150_000, color = { 90, 170, 255 } },
		{ id = "elite", name = "Elite", minNetWorth = 750_000, color = { 190, 120, 255 } },
		{ id = "tycoon", name = "Tycoon", minNetWorth = 3_000_000, color = { 255, 190, 70 } },
		{ id = "legend", name = "Legend of Halcyon", minNetWorth = 10_000_000, color = { 255, 110, 90 } },
	},
	Reputation = {
		-- name shown above head, thresholds of earned reputation points
		{ min = 0, name = "Unknown" },
		{ min = 100, name = "Familiar Face" },
		{ min = 500, name = "Trusted" },
		{ min = 1500, name = "Respected" },
		{ min = 4000, name = "Renowned" },
		{ min = 10000, name = "Icon" },
	},
	Titles = {
		title_newcomer = "Last Ferry Arrival",
		title_regular = "Regular",
		title_halcyonite = "True Halcyonite",
		title_lightbringer = "Lightbringer", -- Public ending
		title_spire_heir = "Heir of the Spire", -- Private ending
		title_shard_seeker = "Shard Seeker",
		title_vip = "Halcyon VIP",
		title_insider = "Insider",
		title_host = "Host of the Bay",
		title_courier_legend = "Fastest Wheels in the Bay",
		title_firechief = "Fire Chief",
		title_mentor = "Mentor of the Bay",
		title_racer = "King of the Bay Roads",
		title_cup = "District Champion",
		title_gala_guest = "Gala Guest",
		title_bloom = "Bloom Keeper",
		title_tide = "Tide Rider",
		title_harvest = "Lantern Bearer",
		title_winter = "Winter Light",
		title_truthteller = "Truthteller",
		title_keeper = "Keeper of Secrets",
	},
}

return Status
