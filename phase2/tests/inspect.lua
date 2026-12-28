local place = fs.read("../builds/ParcelRush-Phase2-v0.3.2.rbxl", "rbxl")
local function child(a, s)
	return assert(a:FindFirstChild(s), s .. " missing")
end
local function check(root, name, class, path)
	local sc = child(root, name)
	assert(sc.ClassName == class)
	assert(not sc.Disabled)
	assert(tostring(sc.Source) == tostring(fs.read(path, "txt")), name .. " source mismatch")
end
local course = child(child(place, "Workspace"), "TestCourse")
local scripts = child(child(child(place, "StarterPlayer"), "StarterPlayerScripts"), "Phase2")
check(child(place, "ServerScriptService"), "Setup", "Script", "Setup.server.luau")
check(scripts, "Play", "LocalScript", "src/Play.client.luau")
for _, name in ipairs({ "Panel", "Proxy", "Motion", "Layout", "Duel", "Ballistics", "Pursuit" }) do
	check(scripts, name, "ModuleScript", "src/" .. name .. ".luau")
end
local count = 0
for _, part in ipairs(course:GetDescendants()) do
	if part.ClassName == "Part" then
		assert(part.Anchored and not part.CanCollide and part.size.X > 0 and part.size.Z > 0)
		count = count + 1
	end
end
assert(count == 472)
for i = 1, 18 do
	local w = child(course, string.format("W%02d", i))
	assert(#w:GetChildren() == (i <= 14 and 6 or 4))
end
print("Place OK: 9 scripts matched, 18 wall groups, " .. count .. " static parts")
