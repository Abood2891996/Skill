--!strict
-- AUDIO SLOTS. Roblox audio must be an asset you uploaded or one licensed for use in your
-- experience (Creator Store). No asset ids were verified in this build environment, so
-- every slot is empty and the game runs silently until the owner fills them in.
-- See docs/RUNBOOK.md §Audio for how to pick and license sounds.
return {
	Engines = {
		default = "",
		electric_whine = "",
		inline4 = "",
		v8_deep = "",
		v12_scream = "",
	},
	Horns = {
		horn_sedan = "",
		horn_luxury = "",
		horn_chime = "",
	},
	UI = {
		click = "",
		purchase = "",
		levelup = "",
		notify = "",
	},
	-- Car radio stations: put a licensed track/playlist id in `id` to switch a station on.
	Radio = {
		{ name = "Bay FM (pop)", id = "" },
		{ name = "Neon 99 (synthwave)", id = "" },
		{ name = "Porchlight Lo-Fi", id = "" },
		{ name = "Foundry Rock", id = "" },
	},
	Ambience = {
		city_day = "",
		city_night = "",
		harbor = "",
		pier_music = "",
	},
}
