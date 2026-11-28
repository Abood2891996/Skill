--!strict
-- HALCYON server bootstrap. Services are plain modules with Init(services) and Start().
-- Init: create state and cross-references (no yielding). Start: connect events, loops.
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")

local Services = ServerScriptService.Server.Services
local Telemetry = require(Services.Telemetry)

local S = {
	Net = require(Services.NetService),
	Data = require(Services.DataService),
	State = require(Services.StateService),
	Economy = require(Services.EconomyService),
	World = require(Services.WorldService),
	Zone = require(Services.ZoneService),
	Prosperity = require(Services.ProsperityService),
	Quests = require(Services.QuestService),
	Jobs = require(Services.JobService),
	Vehicles = require(Services.VehicleService),
	Properties = require(Services.PropertyService),
	Monetization = require(Services.MonetizationService),
	Events = require(Services.EventService),
	News = require(Services.NewsService),
	Collectibles = require(Services.CollectibleService),
	NPCs = require(Services.NPCService),
	Social = require(Services.SocialService),
	Interaction = require(Services.InteractionService),
	Races = require(Services.RaceService),
	Cup = require(Services.CupService),
	Seasons = require(Services.SeasonService),
	Crews = require(Services.CrewService),
	Trades = require(Services.TradeService),
}

local ORDER = {
	"Net",
	"Data",
	"State",
	"Economy",
	"World",
	"Zone",
	"Prosperity",
	"Quests",
	"Jobs",
	"Vehicles",
	"Properties",
	"Monetization",
	"Events",
	"News",
	"Collectibles",
	"NPCs",
	"Social",
	"Interaction",
	"Races",
	"Cup",
	"Seasons",
	"Crews",
	"Trades",
}

for _, name in ORDER do
	local service = S[name]
	if service.Init then
		service:Init(S)
	end
end
-- Data starts last so no profile can load before every service is listening.
local START_ORDER = table.clone(ORDER)
table.remove(START_ORDER, table.find(START_ORDER, "Data"))
table.insert(START_ORDER, "Data")
for _, name in START_ORDER do
	local service = S[name]
	if service.Start then
		local ok, err = pcall(service.Start, service)
		if not ok then
			warn(string.format("[Halcyon] %s failed to start: %s", name, tostring(err)))
		end
	end
end

Players.PlayerAdded:Connect(function(player)
	Telemetry.onboarding(player, "joined")
end)
print("[Halcyon] server ready")
