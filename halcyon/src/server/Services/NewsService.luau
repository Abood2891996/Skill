--!strict
-- The city's voice: headlines on every NewsScreen, official city info on AdBoards, paid
-- shout-outs (always labelled as such), and the Top Earners board at City Hall.
-- Leaderboards rank EARNED cash only, so buying cash can't buy a spot.
local CollectionService = game:GetService("CollectionService")
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Format = require(ReplicatedStorage.Shared.Util.Format)

local NewsService = {}
local S: any

local MAX = 14
local feed: { { text: string, kind: string, t: number } } = {
	{
		text = "WELCOME TO HALCYON BAY · The last ferry docks at Port Lumen every night",
		kind = "city",
		t = 0,
	},
	{ text = "TEN YEARS SINCE THE BLACKOUT · The Skyline Spire is still dark", kind = "story", t = 0 },
	{ text = "SWIFTBOX IS HIRING · Couriers wanted at Bazaar Mile", kind = "city", t = 0 },
	{ text = "STATION 9 · Chief Boateng asks for volunteers", kind = "city", t = 0 },
}
local CITY_INFO = {
	"CITY INFO · Open the Phone (P / ☰) for jobs, garage, homes and missions",
	"CITY INFO · Every day you play earns a Ledger Stamp - stamps are never lost",
	"CITY INFO · Tour Open Houses to meet neighbours and earn reputation",
	"CITY INFO · 30 Lumen Shards are hidden around the bay",
	"CITY INFO · Firefighters and paramedics earn more as a crew",
	"CITY INFO · Rustbelt Garage in Ironworks: paint jobs and plates",
}
local shoutoutText: string? = nil
local shoutoutUntil = 0
local leaderboardStore: OrderedDataStore? = nil

function NewsService.post(text: string, kind: string)
	table.insert(feed, 1, { text = text, kind = kind, t = os.time() })
	while #feed > MAX do
		table.remove(feed)
	end
	S.Net.broadcast("News", feed[1])
end

function NewsService.shoutout(player: Player, text: string)
	shoutoutText = string.format("SHOUT-OUT (paid message from %s): %s", player.DisplayName, text)
	shoutoutUntil = os.clock() + 600
end

function NewsService.feed()
	return feed
end

local function setText(part: Instance, text: string)
	local gui = part:FindFirstChildOfClass("SurfaceGui")
	local label = gui and gui:FindFirstChild("Text") :: TextLabel?
	if label then
		label.Text = text
	end
end

local function refreshLeaderboard()
	if not leaderboardStore then
		return
	end
	for _, player in Players:GetPlayers() do
		local profile = S.Data.get(player)
		if profile then
			pcall(function()
				(leaderboardStore :: OrderedDataStore):SetAsync(
					tostring(player.UserId),
					math.floor(profile.data.stats.earned)
				)
			end)
		end
	end
	local ok, pages = pcall(function()
		return (leaderboardStore :: OrderedDataStore):GetSortedAsync(false, 10)
	end)
	if not ok then
		return
	end
	local lines = { "TOP EARNERS (earned by playing)" }
	for rank, entry in pages:GetCurrentPage() do
		local name = "Player"
		pcall(function()
			name = Players:GetNameFromUserIdAsync(tonumber(entry.key) :: number)
		end)
		table.insert(lines, string.format("%d. %s  %s", rank, name, Format.shortCash(entry.value)))
	end
	for _, board in CollectionService:GetTagged("LeaderboardBoard") do
		setText(board, table.concat(lines, "\n"))
	end
end

function NewsService:Init(services)
	S = services
	local ok, store = pcall(function()
		return DataStoreService:GetOrderedDataStore("Halcyon_EarnedAllTime_v1")
	end)
	if ok then
		leaderboardStore = store
	end
end

function NewsService:Start()
	S.Data.ProfileLoaded:Connect(function(player)
		S.Net.push(player, "NewsFeed", feed)
	end)
	task.spawn(function()
		local i, j = 0, 0
		while true do
			i += 1
			j += 1
			local headline = feed[(i - 1) % #feed + 1]
			for _, screen in CollectionService:GetTagged("NewsScreen") do
				setText(screen, headline.text)
			end
			local info = if shoutoutText
					and os.clock() < shoutoutUntil
					and j % 2 == 0
				then shoutoutText
				else CITY_INFO[(j - 1) % #CITY_INFO + 1]
			for _, board in CollectionService:GetTagged("AdBoard") do
				setText(board, info)
			end
			-- Hourly "boom district" headline from prosperity
			if i % 400 == 0 then
				local leader, value = S.Prosperity.leader()
				if leader and value > 60 then
					NewsService.post(
						string.format(
							"BOOM TOWN · %s is the busiest district in the bay right now",
							S.World.world.districtById[leader].name
						),
						"economy"
					)
				end
			end
			task.wait(9)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(20)
			pcall(refreshLeaderboard)
			task.wait(280)
		end
	end)
end

return NewsService
