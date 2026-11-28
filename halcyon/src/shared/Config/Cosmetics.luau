--!strict
-- Cosmetics that change how you look, never how you perform.
-- Sources: Ledger Stamps, quests, shards, game passes, the Insider subscription.
return {
	Trails = {
		trail_lumen = {
			name = "Lumen Wisp",
			colors = { { 90, 230, 255 }, { 255, 255, 255 } },
			source = "20 Lumen Shards / Public ending",
		},
		trail_ember = {
			name = "Ember Drift",
			colors = { { 255, 140, 60 }, { 255, 60, 60 } },
			source = "60 Ledger Stamps",
		},
		trail_insider = {
			name = "Insider Gold",
			colors = { { 255, 210, 90 }, { 255, 250, 220 } },
			source = "Halcyon Insider",
		},
	},
	Nameplates = {
		nameplate_default = { name = "Classic", color = { 255, 255, 255 }, stroke = { 0, 0, 0 } },
		nameplate_gold = {
			name = "Gold",
			color = { 255, 215, 90 },
			stroke = { 90, 60, 0 },
			source = "Halcyon VIP",
		},
		nameplate_latte = {
			name = "Latte",
			color = { 230, 200, 160 },
			stroke = { 80, 50, 30 },
			source = "Side mission: The Usual",
		},
		nameplate_neon = {
			name = "Neon",
			color = { 120, 240, 255 },
			stroke = { 20, 0, 60 },
			source = "Neon Night events",
		},
	},
	PlateFrames = {
		plate_frame_gold = { name = "Gold plate frame", source = "21 Ledger Stamps" },
	},
}
