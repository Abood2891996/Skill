--!strict
-- The shape of every player's save. New keys added here are filled into existing saves
-- automatically (TableUtil.reconcile). Never rename keys: add new ones and migrate.
local Economy = require(game:GetService("ReplicatedStorage").Shared.Config.Economy)

return {
	version = 1,
	cash = Economy.StartingCash,
	xp = 0,
	rep = 0,
	title = "",
	titles = {},
	cosmetics = {},
	stats = {
		earned = 0, -- cash earned by playing (jobs, quests, shards, events)
		earnedToday = 0,
		earnedDay = 0,
		spent = 0,
		lifetimeCash = 0,
		jobsDone = 0,
		shards = 0,
		eventsJoined = 0,
		toursGiven = 0,
		toursTaken = 0,
		likesReceived = 0,
		playSeconds = 0,
		sessions = 0,
		firstJoin = 0,
		cashProductsToday = 0,
		mentorAssists = 0,
		ridersMet = 0,
	},
	jobs = {}, -- [jobId] = { xp = n, tasks = n }
	quests = {
		active = {},
		completed = {},
		flags = {},
		choices = {},
		dailyKey = -1,
		weeklyKey = -1,
		seasonKey = "",
	},
	vehicles = { owned = { scoot = true }, paint = {}, plate = "", favourite = "scoot" },
	properties = {
		owned = { ferry_loft = true },
		home = "ferry_loft",
		theme = {},
		openHouse = false,
		likes = 0,
	},
	shards = {}, -- [shardId] = true
	races = {}, -- [raceId] = { best = seconds, gold = bool, runs = n }
	cup = { lastClaimed = -1 },
	crew = { id = "" },
	stamps = { count = 0, lastDay = -1 },
	settings = { music = 0.6, sfx = 0.8, cameraShake = true, lowGraphics = false },
	tutorial = { introSeen = false, guideSeen = false },
}
