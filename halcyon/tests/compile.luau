-- Compiles every .luau file in src/ with the real Luau compiler (syntax + compile errors).
-- Usage: luaurun tests/compile.luau <file list...> is not available, so the list is passed
-- via the HALCYON_FILES file written by tests/check.sh.
local list = __readfile(__root .. "/../build/files.txt")
assert(list, "run tests/check.sh")
local ok, bad = 0, 0
for path in list:gmatch("[^\n]+") do
	local src = __readfile(path)
	local fn, err = pcall(__load, src, path)
	if fn then
		ok += 1
	else
		bad += 1
		print("COMPILE ERROR " .. tostring(err))
	end
end
print(string.format("%d files compiled, %d errors", ok, bad))
if bad > 0 then
	error("compile errors")
end
