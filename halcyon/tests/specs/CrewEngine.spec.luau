local CrewEngine = use("src/shared/Domain/CrewEngine")

describe("CrewEngine", function()
	it("validates names and tags", function()
		local ok, name, tag = CrewEngine.validate("  Harbor   Hounds ", "hh")
		expect(ok).toBeTruthy()
		expect(name).toBe("Harbor Hounds")
		expect(tag).toBe("HH")
		expect((CrewEngine.validate("ab", "HH"))).toBeFalsy()
		expect((CrewEngine.validate(string.rep("a", 30), "HH"))).toBeFalsy()
		expect((CrewEngine.validate("Good Name", "TOOLONG"))).toBeFalsy()
		expect((CrewEngine.validate("Good Name", "H"))).toBeFalsy()
		expect((CrewEngine.validate("Bad<script>", "HH"))).toBeFalsy()
		expect((CrewEngine.validate(nil, {}))).toBeFalsy()
	end)

	it("handles joining, limits, roles, kicking and ownership hand-over", function()
		local crew = CrewEngine.new("c1", "Crew", "CR", 1, "Owner", 0)
		expect((CrewEngine.join(crew, 2, "Two", 1))).toBeTruthy()
		expect((CrewEngine.join(crew, 3, "Three", 2))).toBeTruthy()
		expect((CrewEngine.join(crew, 2, "Two", 3))).toBeFalsy()
		expect(CrewEngine.canInvite(crew, 2)).toBeFalsy()
		expect((CrewEngine.promote(crew, 2, 3))).toBeFalsy()
		expect((CrewEngine.promote(crew, 1, 3))).toBeTruthy()
		expect(CrewEngine.canInvite(crew, 3)).toBeTruthy()
		expect((CrewEngine.remove(crew, 2, 3))).toBeFalsy() -- member can't kick officer
		expect((CrewEngine.remove(crew, 3, 1))).toBeFalsy() -- officer can't kick owner
		-- owner leaves: the officer (3) inherits even though 2 joined earlier
		local ok, _, disband = CrewEngine.remove(crew, 1, 1)
		expect(ok and not disband).toBeTruthy()
		expect(crew.owner).toBe("3")
		expect(CrewEngine.role(crew, 3)).toBe("owner")
		expect((CrewEngine.remove(crew, 3, 2))).toBeTruthy()
		local _, _, last = CrewEngine.remove(crew, 3, 3)
		expect(last).toBeTruthy()
	end)

	it("caps membership", function()
		local crew = CrewEngine.new("c2", "Big", "BIG", 1, "O", 0)
		for i = 2, CrewEngine.MaxMembers do
			expect((CrewEngine.join(crew, i, "m", i))).toBeTruthy()
		end
		expect((CrewEngine.join(crew, 999, "x", 99))).toBeFalsy()
	end)

	it("stores only string keys (DataStore-safe)", function()
		local crew = CrewEngine.new("c3", "Keys", "KY", 42, "O", 0)
		CrewEngine.join(crew, 7, "m", 1)
		for k in crew.members do
			expect(type(k)).toBe("string")
		end
	end)
end)
