--!strict
-- Client mirror of the server's view of this player. Read-only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage.Shared.Net)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)

local State = {
	data = nil :: any,
	locations = {} :: { [string]: Vector3 },
	district = nil :: string?,
	event = nil :: any,
	prosperity = {} :: { [string]: number },
	cup = {} :: { any },
	season = nil :: any,
	news = {} :: { any },
	Changed = Signal.new(),
	Notify = Signal.new(),
	DistrictChanged = Signal.new(),
	EventChanged = Signal.new(),
	JobChanged = Signal.new(),
}

function State.start()
	Net.on("State", function(view)
		State.data = view
		State.Changed:Fire(view)
	end)
	Net.on("Notify", function(note)
		State.Notify:Fire(note)
	end)
	Net.on("Locations", function(locations)
		State.locations = locations
		State.Changed:Fire(State.data)
	end)
	Net.on("District", function(id)
		State.district = id
		State.DistrictChanged:Fire(id)
	end)
	Net.on("WorldEvent", function(e)
		State.event = e
		State.EventChanged:Fire(e)
	end)
	Net.on("Prosperity", function(values)
		State.prosperity = values
	end)
	Net.on("Cup", function(standings)
		State.cup = standings
	end)
	Net.on("Season", function(season)
		State.season = season
		State.Notify:Fire({ kind = "event", title = season.name, text = season.description })
	end)
	Net.on("NewsFeed", function(feed)
		State.news = feed
	end)
	Net.on("News", function(item)
		table.insert(State.news, 1, item)
		State.Notify:Fire({ kind = "news", title = "Halcyon Wire", text = item.text })
	end)
	Net.on("JobStep", function(view)
		State.JobChanged:Fire(view)
	end)
end

return State
