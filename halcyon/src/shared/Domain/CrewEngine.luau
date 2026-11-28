--!strict
-- Crews (social clubs). Pure rules, applied inside DataStore UpdateAsync transforms so
-- every change is atomic across servers. Roles: owner > officer > member.
local CrewEngine = {}

CrewEngine.MaxMembers = 20
CrewEngine.CreateCost = 25_000
CrewEngine.CreateLevel = 10
local RANK = { member = 1, officer = 2, owner = 3 }

export type Crew = {
	id: string,
	name: string,
	tag: string,
	owner: string,
	members: { [string]: { role: string, name: string, joined: number } },
	rep: number,
	created: number,
}

-- Validates a crew name (3-24 chars) and tag (2-4 letters/digits). Returns ok, cleanName, cleanTag | err.
function CrewEngine.validate(name: any, tag: any): (boolean, string?, string?)
	if type(name) ~= "string" or type(tag) ~= "string" then
		return false, "Name and tag are required."
	end
	local cleanName = name:gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " ")
	if #cleanName < 3 or #cleanName > 24 or not cleanName:match("^[%w '%-]+$") then
		return false, "Crew names are 3-24 letters, numbers, spaces, ' or -."
	end
	local cleanTag = tag:upper()
	if not cleanTag:match("^[%u%d][%u%d]%w?%w?$") or #cleanTag > 4 then
		return false, "Tags are 2-4 letters or numbers."
	end
	return true, cleanName, cleanTag
end

function CrewEngine.new(
	id: string,
	name: string,
	tag: string,
	ownerId: number,
	ownerName: string,
	now: number
): Crew
	return {
		id = id,
		name = name,
		tag = tag,
		owner = tostring(ownerId),
		members = { [tostring(ownerId)] = { role = "owner", name = ownerName, joined = now } },
		rep = 0,
		created = now,
	}
end

function CrewEngine.count(crew: Crew): number
	local n = 0
	for _ in crew.members do
		n += 1
	end
	return n
end

function CrewEngine.role(crew: Crew, userId: number): string?
	local m = crew.members[tostring(userId)]
	return m and m.role
end

function CrewEngine.canInvite(crew: Crew, userId: number): boolean
	local r = CrewEngine.role(crew, userId)
	return r == "owner" or r == "officer"
end

function CrewEngine.join(crew: Crew, userId: number, name: string, now: number): (boolean, string?)
	local key = tostring(userId)
	if crew.members[key] then
		return false, "Already a member."
	end
	if CrewEngine.count(crew) >= CrewEngine.MaxMembers then
		return false, "This crew is full."
	end
	crew.members[key] = { role = "member", name = name, joined = now }
	return true
end

-- actor removes target (or leaves when actor == target). Owner leaving passes ownership
-- to the longest-standing officer/member; the last member leaving disbands the crew.
function CrewEngine.remove(crew: Crew, actorId: number, targetId: number): (boolean, string?, boolean)
	local actor, target = tostring(actorId), tostring(targetId)
	local tm = crew.members[target]
	if not tm then
		return false, "Not a member.", false
	end
	if actor ~= target then
		local ar = RANK[CrewEngine.role(crew, actorId) or ""] or 0
		if ar < 2 or ar <= RANK[tm.role] then
			return false, "You can't remove this member.", false
		end
	end
	crew.members[target] = nil
	if CrewEngine.count(crew) == 0 then
		return true, nil, true -- disband
	end
	if target == crew.owner then
		local best, bestScore = nil, math.huge
		for id, m in crew.members do
			local score = m.joined - (RANK[m.role] * 1e12) -- officers first, then seniority
			if score < bestScore then
				best, bestScore = id, score
			end
		end
		crew.owner = best :: string
		crew.members[best :: string].role = "owner"
	end
	return true, nil, false
end

function CrewEngine.promote(crew: Crew, actorId: number, targetId: number): (boolean, string?)
	if CrewEngine.role(crew, actorId) ~= "owner" then
		return false, "Only the owner can promote."
	end
	local m = crew.members[tostring(targetId)]
	if not m or m.role ~= "member" then
		return false, "Only members can be promoted to officer."
	end
	m.role = "officer"
	return true
end

return CrewEngine
