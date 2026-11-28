--!strict
-- Server-wide district prosperity (see Domain/Prosperity). Broadcast to clients so the HUD
-- map and news screens can show which districts are booming.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Districts = require(ReplicatedStorage.Shared.Config.Districts)
local Prosperity = require(ReplicatedStorage.Shared.Domain.Prosperity)
local Economy = require(ReplicatedStorage.Shared.Config.Economy)

local ProsperityService = {}
local S: any
local model: any

function ProsperityService:Init(services)
	S = services
	local ids = {}
	for _, d in Districts.List do
		table.insert(ids, d.id)
	end
	model = Prosperity.new(ids)
end

function ProsperityService:Start()
	task.spawn(function()
		while true do
			task.wait(30)
			model:tick(30)
			S.Net.broadcast("Prosperity", model.values)
		end
	end)
end

function ProsperityService.contribute(districtId: string?, kind: "job" | "event")
	if not districtId then
		return
	end
	model:contribute(
		districtId,
		if kind == "job" then Economy.Prosperity.JobContribution else Economy.Prosperity.EventContribution
	)
end

function ProsperityService.payMultiplier(districtId: string?): number
	return if districtId then model:payMultiplier(districtId) else 1
end

function ProsperityService.priceMultiplier(districtId: string?): number
	return if districtId then model:priceMultiplier(districtId) else 1
end

function ProsperityService.values()
	return model.values
end

function ProsperityService.leader()
	return model:leader()
end

return ProsperityService
