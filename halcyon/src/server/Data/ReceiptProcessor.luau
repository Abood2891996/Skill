--!strict
-- Idempotent Developer Product receipt handling.
--
-- Roblox calls ProcessReceipt until we return PurchaseGranted, possibly on a different
-- server and possibly more than once. Rules implemented here:
--   1. Never grant the same PurchaseId twice.
--   2. Only answer "granted" after the grant AND its receipt record are saved together.
--   3. If saving fails, answer "not processed yet" - Roblox retries; the retry will not
--      re-grant (the receipt is already in the profile) and will only retry the save.
local ReceiptProcessor = {}

export type Deps = {
	getProfile: (userId: number) -> any?, -- loaded profile or nil (player gone / not loaded)
	grant: (profile: any, productId: number) -> (boolean, string?),
	save: (profile: any) -> boolean,
	now: () -> number,
	log: ((string) -> ())?,
}

ReceiptProcessor.GRANTED = "PurchaseGranted"
ReceiptProcessor.NOT_YET = "NotProcessedYet"

function ReceiptProcessor.process(
	receipt: { PlayerId: number, ProductId: number, PurchaseId: string },
	deps: Deps
): string
	local log = deps.log or function(_) end
	local profile = deps.getProfile(receipt.PlayerId)
	if not profile or not profile.active then
		return ReceiptProcessor.NOT_YET
	end
	local id = receipt.PurchaseId
	if profile.confirmed[id] then
		return ReceiptProcessor.GRANTED
	end
	if profile.receipts[id] == nil then
		local ok, err = deps.grant(profile, receipt.ProductId)
		if not ok then
			log(string.format("[Receipt] grant failed for product %d: %s", receipt.ProductId, tostring(err)))
			return ReceiptProcessor.NOT_YET
		end
		profile.receipts[id] = deps.now()
	end
	if deps.save(profile) and profile.confirmed[id] then
		return ReceiptProcessor.GRANTED
	end
	return ReceiptProcessor.NOT_YET
end

return ReceiptProcessor
