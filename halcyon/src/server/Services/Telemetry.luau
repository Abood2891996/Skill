--!strict
-- Thin, crash-proof wrapper around Roblox AnalyticsService. Analytics must never break
-- gameplay, so every call is pcall'd. Used to measure retention, funnels, economy flow
-- and what players buy - to improve the game, not to pressure players.
local AnalyticsService = game:GetService("AnalyticsService")

local Telemetry = {}

local ONBOARDING = {
	"joined",
	"intro_finished",
	"met_marlo",
	"first_job",
	"first_vehicle",
	"chapter1_done",
}

function Telemetry.onboarding(player: Player, step: string)
	local index = table.find(ONBOARDING, step)
	if not index then
		return
	end
	pcall(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, index, step)
	end)
end

-- flow: "source" (cash in) or "sink" (cash out)
function Telemetry.economy(
	player: Player,
	flow: "source" | "sink",
	amount: number,
	balance: number,
	transaction: string,
	sku: string?
)
	pcall(function()
		AnalyticsService:LogEconomyEvent(
			player,
			if flow == "source"
				then Enum.AnalyticsEconomyFlowType.Source
				else Enum.AnalyticsEconomyFlowType.Sink,
			"Cash",
			amount,
			balance,
			transaction,
			sku
		)
	end)
end

function Telemetry.custom(player: Player, name: string, value: number?, fields: { [string]: string }?)
	pcall(function()
		AnalyticsService:LogCustomEvent(player, name, value or 1, fields)
	end)
end

return Telemetry
