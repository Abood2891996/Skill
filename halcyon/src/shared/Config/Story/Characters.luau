--!strict
-- The people of Halcyon Bay. Each has a goal of their own, which is why they help you.
-- Dialogue lookup order (QuestService): lines[questId .. ":" .. stage] -> repLines[tier] -> idle.
-- `{name}` is replaced with the player's display name.
local Characters = {
	archivist = {
		name = "The Archivist",
		role = "Keeper of the Deep Archive",
		location = "deep_archive",
		spot = { -8, 2 }, -- where they stand, relative to the location (inside the building)
		outfit = { body = { 225, 200, 180 }, shirt = { 70, 80, 95 }, pants = { 40, 45, 55 } },
		bio = "Nobody remembers the Archivist arriving. The Archivist remembers everybody.",
		lines = {
			["ch6_archive:3"] = {
				"You found the terminal. Then you found me. Iris always said you would.",
				"Sit. You have questions. I have ten years of answers.",
			},
			["ch6_proof:3"] = {
				"Twenty-five shards, and the city still turns to you. Good.",
				"Then you've earned the truth: I am Iris Vale.",
				"I never left. I listened - to every story the Spire's dark windows told me.",
			},
		},
		idle = {
			"...",
			"The Archive is closed to visitors. Mostly.",
			"Every shard hums a different note. Did you know?",
		},
	},
	marlo = {
		name = "Marlo Reyes",
		role = "Dock Master, Port Lumen",
		location = "dock_office",
		spot = { -9, 4 }, -- where they stand, relative to the location (inside the building)
		outfit = { body = { 120, 85, 60 }, shirt = { 40, 70, 110 }, pants = { 50, 50, 60 } },
		bio = "Iris Vale's foreman for twenty years. Has been waiting a decade for someone to arrive with that postcard.",
		lines = {
			["ch1_arrival:1"] = {
				"Last ferry, last passenger. You must be {name}.",
				"Don't look so surprised - I've been told to expect you. Don't ask by who. Not yet.",
				"There's a loft over the terminal. Rent-free. Go put your bag down.",
			},
			["ch1_first_shift:2"] = {
				"Two shifts and you're still smiling. That's more than most.",
				"Here. My old Bay Scoot. It's slow, it's loud, and it has never once let me down.",
			},
			["ch6_choice:3"] = {
				"So it's true. She's alive. Twenty years I worked beside her, and ten I mourned her.",
				"Whatever you chose, {name} - thank you for bringing her back to us.",
			},
			["ch3_key:1"] = {
				"...Where did you get that key?",
				"That's a Foundry maintenance key. Iris had the only copy.",
				"Go to the old Foundry. If the hatch is where I think it is, you'll know.",
			},
		},
		idle = {
			"Tide's turning. Always is.",
			"Ferry's late again. Ferry's always late.",
			"You keep your head down and your wallet up, {name}.",
		},
	},
	juno = {
		name = "Juno Park",
		role = "Investigative Reporter, Halcyon Wire",
		location = "wire_newsroom",
		spot = { 0, 14 }, -- where they stand, relative to the location (inside the building)
		outfit = { body = { 230, 190, 160 }, shirt = { 200, 60, 80 }, pants = { 30, 30, 40 } },
		bio = "Lost her job at a big paper chasing the Iris Vale story. Kept chasing anyway.",
		lines = {
			["ch1_postcard:2"] = {
				"Is that... a Vale postcard? With the Spire lit up?",
				"The Spire has been dark since the Blackout. Ten years. Nobody's seen it glow since.",
				"Okay. You and I are going to be friends. Come back when you've got your bearings.",
			},
			["ch2_scoop:2"] = {
				"The plaque, the archive AND the arcade? You're good at this.",
				"Iris built that arcade cabinet herself. And the man who sold it was Dex Okafor.",
			},
			["ch5_headline:1"] = {
				"Ten years, {name}. Ten years and you did it in a season.",
				"Tomorrow's front page. Your name, in letters as tall as the Spire.",
			},
		},
		repLines = {
			Trusted = "I've got sources asking about you now. That's a compliment.",
			Renowned = "Careful, {name}. People this famous end up in my notebook.",
		},
		idle = {
			"Every building in this city has a secret. Most of them are boring.",
			"Got a tip? I've got coffee.",
		},
	},
	dex = {
		name = "Dex Okafor",
		role = "Owner, Pixel Palace Arcade",
		location = "arcade",
		spot = { 0, 16.5, 2 }, -- where they stand, relative to the location (inside the building)
		outfit = { body = { 110, 75, 55 }, shirt = { 60, 220, 255 }, pants = { 40, 30, 70 } },
		bio = "Former Vale Foundry engineer who designed the Vale Aurora. Now repairs arcade cabinets and refuses to talk about the past.",
		lines = {
			["ch2_pier:1"] = { "Players only. Come back when you're somebody, newcomer." },
			["ch2_pier:4"] = {
				"Nobody's beaten Foundry Run since Iris coded it.",
				"Fine. I'll tell you what I know: the Blackout wasn't an accident. She turned it off.",
			},
			["ch5_heart:2"] = {
				"Fifteen shards. Enough to wake it up.",
				"Hold still... There. The Lumen Heart. Feel that hum? That's the whole city's power in your hands.",
			},
		},
		idle = { "High score's still mine. For now.", "Insert coin. Or don't. I'm not your dad." },
	},
	victor = {
		name = "Victor Ashgrove",
		role = "Chairman, Ashgrove Holdings",
		location = "ashgrove_gate",
		spot = { 0, -20 }, -- where they stand, relative to the location (inside the building)
		outfit = { body = { 240, 210, 190 }, shirt = { 20, 20, 25 }, pants = { 20, 20, 25 } },
		bio = "Owns half the Grid. Wants to own the other half - and the power grid beneath it.",
		lines = {
			["ch3_invitation:3"] = {
				"So you're the newcomer with Iris's postcard. Charming.",
				"Iris was my business partner, you know. Then she ran off with something that belonged to us both.",
				"Help me find it and you will never have to work a shift again.",
			},
		},
		repLines = {
			Respected = "Ah, {name}. People of standing should know each other.",
			Icon = "{name}! A pleasure. My door is always open to you.",
		},
		idle = { "Money doesn't talk, {name}. It announces." },
	},
	rosa = {
		name = "Rosa Lindqvist",
		role = "Owner, The Porchlight Café",
		location = "maple_cafe",
		spot = { 4, 12.5 }, -- where they stand, relative to the location (inside the building)
		outfit = { body = { 250, 220, 200 }, shirt = { 240, 180, 80 }, pants = { 90, 60, 40 } },
		bio = "Knows everyone in Maple Row and everything they ordered since 2014.",
		lines = {
			["side_regular:2"] = {
				"You've got the hands for this, {name}. The regulars already ask for you.",
			},
		},
		idle = { "Coffee's on the house for anyone who smiles.", "Block party this weekend. Bring a friend!" },
	},
	chief_ama = {
		name = "Chief Ama Boateng",
		role = "Fire Chief, Station 9",
		location = "fire_hq",
		spot = { -10, 8 }, -- where they stand, relative to the location (inside the building)
		outfit = { body = { 100, 70, 50 }, shirt = { 180, 30, 30 }, pants = { 30, 30, 35 } },
		bio = "Ran into the Foundry the night of the Blackout. Still wonders why every alarm in the city stayed silent.",
		lines = {
			["side_rookie:2"] = { "Three fires, zero injuries. Welcome to Station 9, {name}." },
		},
		idle = { "Hydrate. Then hydrate again.", "Fires don't wait. Neither do we." },
	},
}

-- Lines spoken by ambient townsfolk depending on the player's reputation tier.
local Ambient = {
	Unknown = { "New in town?", "Don't let the ferry schedule fool you, this city moves fast." },
	["Familiar Face"] = { "Hey, I've seen you around!", "You're the one who delivered my parcel!" },
	Trusted = { "Morning, neighbour!", "Heard you're good with fires." },
	Respected = { "Is that {name}? Hi!", "My kid wants to be like you when they grow up." },
	Renowned = { "Can I get a selfie?", "The {name}? Here? On MY street?" },
	Icon = { "LEGEND!", "Everyone, it's {name}!" },
}

return { NPCs = Characters, Ambient = Ambient }
