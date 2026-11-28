--!strict
-- Races. Checkpoints sit on real roads (intersections of the city grid) or open water.
-- Start at the first checkpoint, in your own vehicle (boats for boat races).
-- `gold` = medal time in seconds. All rewards are cash/reputation; nothing is paid.
local Races = {
	{
		id = "grid_sprint",
		name = "Grid Sprint",
		kind = "street",
		description = "A tight loop round the towers of the Grid. Brakes optional.",
		checkpoints = {
			{ 60, 1, -60 },
			{ 420, 1, -60 },
			{ 420, 1, 420 },
			{ -180, 1, 420 },
			{ -180, 1, -60 },
			{ 60, 1, -60 },
		},
		gold = 42,
		timeLimit = 240,
	},
	{
		id = "harbor_run",
		name = "Harbor Run",
		kind = "street",
		description = "Out past the warehouses of Port Lumen and back along the bay.",
		checkpoints = {
			{ -660, 1, -60 },
			{ -1020, 1, -60 },
			{ -1020, 1, 420 },
			{ -660, 1, 780 },
			{ -300, 1, 780 },
			{ -300, 1, -60 },
			{ -660, 1, -60 },
		},
		gold = 60,
		timeLimit = 300,
	},
	{
		id = "crest_climb",
		name = "Crestview Climb",
		kind = "street",
		description = "Up the hill road and round the mansions. Old money hates it.",
		checkpoints = {
			{ 660, 1, 60 },
			{ 660, 23, -150 },
			{ 660, 37, -300 },
			{ 900, 37, -300 },
			{ 900, 37, -660 },
			{ 540, 37, -660 },
		},
		gold = 26,
		timeLimit = 240,
	},
	{
		id = "bay_loop",
		name = "Bay Loop",
		kind = "boat",
		description = "Round the whole bay by boat - the Ferry Festival classic.",
		checkpoints = {
			{ -1290, -2, -240 },
			{ -1320, -2, 700 },
			{ -400, -2, 1250 },
			{ 600, -2, 1250 },
			{ 1200, -2, 1200 },
			{ -700, -2, 1300 },
			{ -1290, -2, -240 },
		},
		gold = 140,
		timeLimit = 420,
	},
}

return {
	List = Races,
	CheckpointRadius = 30,
	StartRadius = 60,
	LobbySeconds = 20, -- wait for other racers after the first joins
	CountdownSeconds = 5,
	MaxSpeed = 190, -- same anti-teleport limit as jobs (studs/s)
	PlaceRewards = { { cash = 2500, rep = 12 }, { cash = 1500, rep = 8 }, { cash = 1000, rep = 6 } },
	FinishReward = { cash = 600, rep = 4 },
	PersonalBestBonus = 500,
	GoldMedalBonus = 1000,
}
