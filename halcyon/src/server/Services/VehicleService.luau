--!strict
-- Buying, owning, summoning, painting and plating vehicles. One personal vehicle and one
-- job vehicle per player at a time. Ownership and prices are checked on the server only.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local TextService = game:GetService("TextService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local VehiclesConfig = require(Shared.Config.Vehicles)
local PropertiesConfig = require(Shared.Config.Properties)
local VehicleFactory = require(script.Parent.Parent.World.VehicleFactory)
local Telemetry = require(script.Parent.Telemetry)

local VehicleService = {}
local S: any

local byId = {}
for _, v in VehiclesConfig.List do
	byId[v.id] = v
end
local paintById = {}
for _, p in VehiclesConfig.Paints do
	paintById[p.id] = p
end
local propertyGarage = {}
for _, p in PropertiesConfig.List do
	propertyGarage[p.id] = p.garage
end

local DRIVABLE = {
	Road = true,
	Sidewalk = true,
	HillRoad = true,
	Lawn = true,
	Deck = true,
	Boardwalk = true,
	Runway = true,
	Walkway = true,
	Plinth = true,
	RentalPad = true,
	Line = true,
}
local active: { [Player]: Model } = {}
local jobVehicles: { [Player]: Model } = {}
local lastSpawn: { [Player]: number } = {}

local folder = Instance.new("Folder")
folder.Name = "Vehicles"
folder.Parent = Workspace

local function data(player: Player)
	local profile = S.Data.get(player)
	return profile and profile.data
end

function VehicleService.capacity(player: Player): number
	local d = data(player)
	if not d then
		return 0
	end
	local slots = VehiclesConfig.MaxGarageSlots
	if S.Monetization.hasPerk(player, "garage_plus4") then
		slots += VehiclesConfig.VipExtraSlots
	end
	if S.Monetization.hasPerk(player, "garage_plus6") then
		slots += VehiclesConfig.SignatureExtraSlots
	end
	for id in d.properties.owned do
		slots += propertyGarage[id] or 0
	end
	return slots
end

local function ownedCount(d): number
	local n = 0
	for id in d.vehicles.owned do
		if byId[id] and not byId[id].gamePass then
			n += 1
		end
	end
	return n
end

function VehicleService.canUse(player: Player, def): boolean
	local d = data(player)
	if not d then
		return false
	end
	if def.gamePass then
		return S.Monetization.ownsPass(player, def.gamePass)
	end
	return d.vehicles.owned[def.id] == true
end

local function groundSpawn(player: Player, def): (CFrame?, string?)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return nil, "no character"
	end
	if def.class == "boat" then
		local best, bestDist = nil, 160
		for _, pad in CollectionService:GetTagged("BoatSpawn") do
			local d = ((pad :: BasePart).Position - root.Position).Magnitude
			if d < bestDist then
				best, bestDist = pad, d
			end
		end
		if not best then
			return nil, "Go to a marina (Lumen Marina or the Coral Boardwalk) to launch a boat."
		end
		return CFrame.new((best :: BasePart).Position + Vector3.new(0, 4, 0)), nil
	end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if look.Magnitude < 0.1 then
		look = Vector3.new(0, 0, -1)
	end
	local target = root.Position + look.Unit * 12
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { character, folder }
	params.FilterType = Enum.RaycastFilterType.Exclude
	local hit = Workspace:Raycast(target + Vector3.new(0, 30, 0), Vector3.new(0, -80, 0), params)
	if not hit then
		return nil, "No room to park here."
	end
	-- Only outdoor driving surfaces (never rooftops or building interiors).
	if not (hit.Instance:IsA("Terrain") or DRIVABLE[hit.Instance.Name]) or hit.Normal.Y < 0.7 then
		return nil, "Find an open road to summon your vehicle."
	end
	local pos = hit.Position + Vector3.new(0, def.size[2] * 0.6 + 2, 0)
	return CFrame.lookAt(pos, pos + look), nil
end

local function setOwnership(model: Model, player: Player?)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and not part.Anchored then
			pcall(function()
				part:SetNetworkOwner(player)
			end)
		end
	end
end

local function spawnModel(player: Player, def, isJob: boolean, at: CFrame?): (Model?, string?)
	local d = data(player)
	if not d then
		return nil, "not loaded"
	end
	local cf, err = at, nil
	if not cf then
		cf, err = groundSpawn(player, def)
	end
	if not cf then
		return nil, err
	end
	local paint = paintById[d.vehicles.paint[def.id] or "paint_stock"]
	local plate = if S.Monetization.hasPerk(player, "custom_plates") and d.vehicles.plate ~= ""
		then d.vehicles.plate
		else string.format("HB-%04d", player.UserId % 10000)
	local model = VehicleFactory.build(def, {
		color = paint and paint.color and Color3.fromRGB(paint.color[1], paint.color[2], paint.color[3])
			or nil,
		material = paint and paint.material and (Enum.Material :: any)[paint.material] or nil,
		plate = plate,
		cframe = cf,
		ownerId = player.UserId,
		wheelDirection = VehiclesConfig.WheelDirection,
	})
	model:SetAttribute("JobVehicle", isJob)
	model.Parent = folder
	setOwnership(model, player)
	-- Only the owner (and their passengers) may drive: kick strangers out of the driver seat.
	local seat = model:FindFirstChild("DriveSeat") :: VehicleSeat
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local occupant = seat.Occupant
		if occupant then
			local who = Players:GetPlayerFromCharacter(occupant.Parent)
			if who ~= player then
				occupant.Sit = false
				occupant.Jump = true
			end
		end
	end)
	return model, nil
end

-- True when the player sits in the driver seat of their OWN personal vehicle (not a job
-- vehicle). `boat` selects boats vs land vehicles.
function VehicleService.isDriving(player: Player, boat: boolean): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	if not seat or seat.Name ~= "DriveSeat" then
		return false
	end
	local model = seat.Parent
	if not model or model:GetAttribute("OwnerId") ~= player.UserId or model:GetAttribute("JobVehicle") then
		return false
	end
	return (model:GetAttribute("Class") == "boat") == boat
end

function VehicleService.despawn(player: Player)
	local m = active[player]
	if m then
		m:Destroy()
		active[player] = nil
	end
end

function VehicleService.spawnJobVehicle(player: Player, vehicleId: string)
	VehicleService.despawnJobVehicle(player)
	local def = byId[vehicleId]
	if not def then
		return
	end
	local model = spawnModel(player, def, true)
	if model then
		jobVehicles[player] = model
	end
end

-- FREE CAR stands: a free City Rental parked next to the stand.
function VehicleService.spawnRental(player: Player, at: CFrame): (boolean, string?)
	local now = os.clock()
	if lastSpawn[player] and now - lastSpawn[player] < VehiclesConfig.SpawnCooldown then
		return false, "Your last car is still on its way."
	end
	VehicleService.despawn(player)
	local model, err = spawnModel(player, byId.rental_hatch, false, at)
	if not model then
		return false, err
	end
	lastSpawn[player] = now
	active[player] = model
	S.Quests.event(player, { type = "vehicle_spawned" })
	Telemetry.onboarding(player, "first_vehicle")
	return true
end

function VehicleService.despawnJobVehicle(player: Player)
	local m = jobVehicles[player]
	if m then
		m:Destroy()
		jobVehicles[player] = nil
	end
end

local function filterText(player: Player, text: string): string?
	local ok, result = pcall(function()
		local filtered = TextService:FilterStringAsync(text, player.UserId, Enum.TextFilterContext.PublicChat)
		return filtered:GetNonChatStringForBroadcastAsync()
	end)
	if ok and type(result) == "string" then
		return result
	end
	return nil
end
VehicleService.filterText = filterText

function VehicleService:Init(services)
	S = services
end

function VehicleService:Start()
	local Schema = S.Net.Schema

	S.Net.handle("BuyVehicle", { Schema.id() }, 0.5, 2, function(player, vehicleId)
		local def = byId[vehicleId]
		local d = data(player)
		if not def or not d or def.price == nil or def.jobOnly then
			return false, "Not for sale."
		end
		if d.vehicles.owned[vehicleId] then
			return false, "You already own this."
		end
		if def.unlockLevel and S.Economy.level(player) < def.unlockLevel then
			return false, "Reach level " .. def.unlockLevel .. " to buy this."
		end
		if ownedCount(d) >= VehicleService.capacity(player) then
			return false, "Your garage is full. Sell a vehicle or get a bigger home."
		end
		local ok, err = S.Economy.spendCash(player, def.price, "vehicle", vehicleId)
		if not ok then
			return false, if err == "not enough cash" then "Not enough cash." else err
		end
		d.vehicles.owned[vehicleId] = true
		S.State.notify(player, { kind = "purchase", title = def.name, text = "Delivered to your garage." })
		S.Quests.event(player, { type = "buy_vehicle", vehicle = vehicleId, class = def.class })
		if def.price >= 180_000 then
			S.News.post(
				string.format(
					"SPOTTED: %s just drove a brand-new %s off the Bayline lot",
					player.DisplayName,
					def.name
				),
				"people"
			)
		end
		S.State.dirty(player)
		return true
	end)

	S.Net.handle("SellVehicle", { Schema.id() }, 0.5, 2, function(player, vehicleId)
		local def = byId[vehicleId]
		local d = data(player)
		if not def or not d or not d.vehicles.owned[vehicleId] or vehicleId == "scoot" or not def.price then
			return false, "Can't sell this."
		end
		if active[player] and active[player]:GetAttribute("VehicleId") == vehicleId then
			VehicleService.despawn(player)
		end
		d.vehicles.owned[vehicleId] = nil
		S.Economy.grantCash(player, math.floor(def.price * 0.6), "resale", vehicleId)
		S.State.dirty(player)
		return true
	end)

	S.Net.handle("SpawnVehicle", { Schema.id() }, 0.5, 2, function(player, vehicleId)
		local def = byId[vehicleId]
		if not def or def.jobOnly or def.rental or not VehicleService.canUse(player, def) then
			return false, "You don't own that vehicle."
		end
		local now = os.clock()
		if lastSpawn[player] and now - lastSpawn[player] < VehiclesConfig.SpawnCooldown then
			return false, "Your last vehicle is still on its way."
		end
		VehicleService.despawn(player)
		local model, err = spawnModel(player, def, false)
		if not model then
			return false, err
		end
		lastSpawn[player] = now
		active[player] = model
		local d = data(player)
		if d then
			d.vehicles.favourite = vehicleId -- the 🚗 CAR button brings this one
		end
		S.Quests.event(player, { type = "vehicle_spawned" })
		Telemetry.onboarding(player, "first_vehicle")
		return true
	end)

	S.Net.handle("DespawnVehicle", {}, 1, 2, function(player)
		VehicleService.despawn(player)
		return true
	end)

	S.Net.handle("BuyPaint", { Schema.id(), Schema.id() }, 1, 3, function(player, vehicleId, paintId)
		local d = data(player)
		local paint = paintById[paintId]
		local def = byId[vehicleId]
		if not d or not paint or not def or not VehicleService.canUse(player, def) then
			return false, "Unavailable."
		end
		local unlocked = d.cosmetics[paintId] or paint.price == 0
		if not unlocked then
			if not paint.price then
				return false, "This paint is a reward - you can't buy it."
			end
			local ok, err = S.Economy.spendCash(player, paint.price, "paint", paintId)
			if not ok then
				return false, err
			end
			d.cosmetics[paintId] = true
		end
		d.vehicles.paint[vehicleId] = paintId
		S.State.dirty(player)
		return true
	end)

	S.Net.handle("SetPlate", { Schema.string(8) }, 0.2, 2, function(player, text)
		local d = data(player)
		if not d or not S.Monetization.hasPerk(player, "custom_plates") then
			return false, "Requires Custom Plates."
		end
		local clean = text:upper():gsub("[^%w%- ]", "")
		if #clean < 1 then
			return false, "Use letters and numbers."
		end
		local filtered = filterText(player, clean)
		if not filtered or filtered:find("#") then
			return false, "That plate isn't allowed."
		end
		d.vehicles.plate = filtered
		S.State.dirty(player)
		return true
	end)

	Players.PlayerRemoving:Connect(function(player)
		VehicleService.despawn(player)
		VehicleService.despawnJobVehicle(player)
		lastSpawn[player] = nil
	end)
end

return VehicleService
