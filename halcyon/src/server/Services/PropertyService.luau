--!strict
-- Homes: buying, entering your private interior, decor themes, Open Houses, likes.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local PropertiesConfig = require(Shared.Config.Properties)
local VehiclesConfig = require(Shared.Config.Vehicles)
local InteriorBuilder = require(script.Parent.Parent.World.InteriorBuilder)
local VehicleFactory = require(script.Parent.Parent.World.VehicleFactory)

local PropertyService = {}
local S: any

local byId = {}
for _, p in PropertiesConfig.List do
	byId[p.id] = p
end
local themeById = {}
for _, t in PropertiesConfig.Themes do
	themeById[t.id] = t
end
local vehicleById = {}
for _, v in VehiclesConfig.List do
	vehicleById[v.id] = v
end

type Pocket = {
	model: Model,
	spawn: CFrame,
	propertyId: string,
	slot: number,
	guests: { [Player]: boolean },
	liked: { [number]: boolean },
}
local pockets: { [Player]: Pocket } = {}
local usedSlots: { [number]: boolean } = {}
local insideOf: { [Player]: Player } = {} -- visitor -> host

local folder = Instance.new("Folder")
folder.Name = "Homes"
folder.Parent = Workspace

local function data(player: Player)
	local profile = S.Data.get(player)
	return profile and profile.data
end

function PropertyService.owns(player: Player, propertyId: string): boolean
	local d = data(player)
	local def = byId[propertyId]
	if not d or not def then
		return false
	end
	if def.gamePass then
		return S.Monetization.ownsPass(player, def.gamePass)
	end
	return d.properties.owned[propertyId] == true
end

local function allocateSlot(): number
	local i = 1
	while usedSlots[i] do
		i += 1
	end
	usedSlots[i] = true
	return i
end

local function teleport(player: Player, cf: CFrame)
	S.Interaction.teleport(player, cf.Position)
end

local function destroyPocket(owner: Player)
	local pocket = pockets[owner]
	if not pocket then
		return
	end
	for guest in pocket.guests do
		insideOf[guest] = nil
		if guest.Parent then
			teleport(guest, CFrame.new(S.World.location("spire_lobby") + Vector3.new(0, 0, -50)))
			S.State.notify(guest, { kind = "info", title = "Open House closed", text = "The host has left." })
		end
	end
	pocket.model:Destroy()
	usedSlots[pocket.slot] = nil
	pockets[owner] = nil
end

local function showroom(owner: Player, model: Model, def, origin: Vector3)
	if not S.Monetization.hasPerk(owner, "home_showroom") then
		return
	end
	local d = data(owner)
	local shown = 0
	local ids = {}
	for id in d.vehicles.owned do
		table.insert(ids, id)
	end
	for _, id in { "lumen_gt", "coral_cruiser" } do
		table.insert(ids, id)
	end
	for _, id in ids do
		local v = vehicleById[id]
		if v and v.class ~= "boat" and shown < 3 then
			shown += 1
			local car = VehicleFactory.build(
				v,
				{
					cframe = CFrame.new(origin + Vector3.new(-def.size[1] / 2 + 12 + (shown - 1) * 14, 4, 0))
						* CFrame.Angles(0, math.rad(90), 0),
					ownerId = owner.UserId,
					wheelDirection = 1,
				}
			)
			for _, p in car:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored = true
				elseif p:IsA("Seat") or p:IsA("VehicleSeat") then
					p:Destroy()
				end
			end
			car:RemoveTag("PlayerVehicle")
			car.Parent = model
		end
	end
end

local function buildPocket(owner: Player, propertyId: string): Pocket
	local existing = pockets[owner]
	if existing and existing.propertyId == propertyId then
		return existing
	end
	destroyPocket(owner)
	local def = byId[propertyId]
	local d = data(owner)
	local slot = allocateSlot()
	local o = PropertiesConfig.InteriorOrigin
	local origin = Vector3.new(o[1] + (slot - 1) * PropertiesConfig.InteriorSpacing, o[2], o[3])
	local model, spawn, exit =
		InteriorBuilder.build(def, d.properties.theme[propertyId], origin, owner.DisplayName, {
			lights = S.Monetization.hasPerk(owner, "host_lights"),
		})
	showroom(owner, model, def, origin)
	model.Parent = folder
	local pocket =
		{ model = model, spawn = spawn, propertyId = propertyId, slot = slot, guests = {}, liked = {} }
	pockets[owner] = pocket
	local prompt = exit:FindFirstChildOfClass("ProximityPrompt") :: ProximityPrompt
	prompt.Triggered:Connect(function(who)
		insideOf[who] = nil
		pocket.guests[who] = nil
		local entrance = S.World.location(def.entrance)
		teleport(who, CFrame.new((entrance or Vector3.zero) + Vector3.new(0, 0, -10)))
	end)
	return pocket
end

function PropertyService.enter(player: Player, propertyId: string): (boolean, string?)
	if not PropertyService.owns(player, propertyId) then
		return false, "You don't own this home."
	end
	local pocket = buildPocket(player, propertyId)
	teleport(player, pocket.spawn)
	local d = data(player)
	d.properties.home = propertyId
	S.State.dirty(player)
	return true
end

function PropertyService.openHouses()
	local list = {}
	for owner, pocket in pockets do
		local d = data(owner)
		if d and d.properties.openHouse then
			local def = byId[pocket.propertyId]
			local cap = def.guests * (if S.Monetization.hasPerk(owner, "host_double_guests") then 2 else 1)
			local guests = 0
			for _ in pocket.guests do
				guests += 1
			end
			table.insert(
				list,
				{
					userId = owner.UserId,
					name = owner.DisplayName,
					home = def.name,
					tier = def.tier,
					guests = guests,
					capacity = cap,
					likes = d.properties.likes,
				}
			)
		end
	end
	table.sort(list, function(a, b)
		return a.likes > b.likes
	end)
	return list
end

function PropertyService:Init(services)
	S = services
end

function PropertyService:Start()
	local Schema = S.Net.Schema

	local function hookDoor(door: Instance)
		local prompt = door:FindFirstChildOfClass("ProximityPrompt")
		if not prompt then
			return
		end
		prompt.Triggered:Connect(function(player)
			local ids = string.split(door:GetAttribute("Properties") or "", ",")
			for _, id in ids do
				if PropertyService.owns(player, id) then
					PropertyService.enter(player, id)
					return
				end
			end
			S.Net.push(player, "OpenPhone", "homes", ids[1])
		end)
	end
	for _, door in CollectionService:GetTagged("PropertyDoor") do
		hookDoor(door)
	end

	S.Net.handle("BuyProperty", { Schema.id() }, 0.5, 2, function(player, propertyId)
		local def = byId[propertyId]
		local d = data(player)
		if not def or not d or not def.price then
			return false, "Not for sale."
		end
		if d.properties.owned[propertyId] then
			return false, "You already own this."
		end
		if def.unlockLevel and S.Economy.level(player) < def.unlockLevel then
			return false, "Reach level " .. def.unlockLevel .. " first."
		end
		local ok, err = S.Economy.spendCash(player, def.price, "property", propertyId)
		if not ok then
			return false, if err == "not enough cash" then "Not enough cash." else err
		end
		d.properties.owned[propertyId] = true
		S.State.notify(
			player,
			{
				kind = "purchase",
				title = def.name,
				text = "The keys are yours. Use the front door or Phone > Homes.",
			}
		)
		if def.tier >= 5 then
			S.News.post(
				string.format("NEW NEIGHBOURS: %s just moved into the %s", player.DisplayName, def.name),
				"people"
			)
		end
		S.Quests.refresh(player)
		S.State.dirty(player)
		return true
	end)

	S.Net.handle("EnterHome", { Schema.id() }, 0.5, 2, function(player, propertyId)
		return PropertyService.enter(player, propertyId)
	end)

	S.Net.handle("SetTheme", { Schema.id(), Schema.id() }, 0.5, 2, function(player, propertyId, themeId)
		local d = data(player)
		local theme = themeById[themeId]
		if not d or not theme or not PropertyService.owns(player, propertyId) then
			return false, "Unavailable."
		end
		if theme.price > 0 and not d.cosmetics[themeId] then
			local price = math.floor(theme.price * S.Events.shopMultiplier())
			local ok, err = S.Economy.spendCash(player, price, "theme", themeId)
			if not ok then
				return false, err
			end
			d.cosmetics[themeId] = true
		end
		d.properties.theme[propertyId] = themeId
		local pocket = pockets[player]
		if pocket and pocket.propertyId == propertyId then
			destroyPocket(player)
			PropertyService.enter(player, propertyId)
		end
		S.State.dirty(player)
		return true
	end)

	S.Net.handle("SetOpenHouse", { Schema.boolean() }, 0.5, 2, function(player, open)
		local d = data(player)
		if not d then
			return false
		end
		d.properties.openHouse = open
		S.State.dirty(player)
		return true
	end)

	S.Net.handle("ListOpenHouses", {}, 0.5, 3, function()
		return true, PropertyService.openHouses()
	end)

	S.Net.handle("VisitHome", { Schema.integer(1, 2 ^ 53) }, 0.5, 2, function(player, userId)
		local host = Players:GetPlayerByUserId(userId)
		if not host or host == player then
			return false, "Not available."
		end
		local d = data(host)
		local pocket = pockets[host]
		if not d or not pocket or not d.properties.openHouse then
			return false, "That home isn't open right now."
		end
		local def = byId[pocket.propertyId]
		local cap = def.guests * (if S.Monetization.hasPerk(host, "host_double_guests") then 2 else 1)
		local count = 0
		for _ in pocket.guests do
			count += 1
		end
		if count >= cap then
			return false, "This Open House is full."
		end
		pocket.guests[player] = true
		insideOf[player] = host
		teleport(player, pocket.spawn)
		local vd = data(player)
		if vd then
			vd.stats.toursTaken += 1
		end
		d.stats.toursGiven += 1
		S.Economy.addRep(host, 1 * S.Events.openHouseMultiplier())
		S.Quests.event(player, { type = "open_house" })
		S.State.notify(
			host,
			{ kind = "social", title = "Visitor", text = player.DisplayName .. " is touring your home." }
		)
		return true
	end)

	S.Net.handle("LikeHome", {}, 0.5, 2, function(player)
		local host = insideOf[player]
		local pocket = host and pockets[host]
		if not host or not pocket or pocket.liked[player.UserId] then
			return false, "Already liked."
		end
		pocket.liked[player.UserId] = true
		local d = data(host)
		d.properties.likes += 1
		d.stats.likesReceived += 1
		S.Economy.addRep(host, PropertiesConfig.OpenHouseLikeReputation * S.Events.openHouseMultiplier())
		S.State.notify(
			host,
			{ kind = "social", title = "♥ +1", text = player.DisplayName .. " loved your home." }
		)
		return true
	end)

	S.Net.handle("HostFireworks", {}, 0.1, 1, function(player)
		local pocket = pockets[player]
		if not pocket or not S.Monetization.hasPerk(player, "host_fireworks") then
			return false, "Requires the Party Host Kit, at home."
		end
		local everyone = { player }
		for guest in pocket.guests do
			table.insert(everyone, guest)
		end
		for _, p in everyone do
			S.Net.push(p, "Fireworks", pocket.spawn.Position + Vector3.new(0, 10, 20))
		end
		return true
	end)

	Players.PlayerRemoving:Connect(function(player)
		destroyPocket(player)
		local host = insideOf[player]
		if host and pockets[host] then
			pockets[host].guests[player] = nil
		end
		insideOf[player] = nil
	end)
end

return PropertyService
