local place = fs.read("../builds/ParcelRush-CombatLab-v0.7.0.rbxl", "rbxl")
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
local scripts = child(child(child(place, "StarterPlayer"), "StarterPlayerScripts"), "CombatLab")
check(child(place, "ServerScriptService"), "Setup", "Script", "Setup.server.luau")
check(scripts, "Play", "LocalScript", "src/Play.client.luau")
for _, name in ipairs({ "Squad", "SquadView","Roles","Tuning", "Panel", "Proxy", "Motion", "Layout", "Duel", "Pursuit" }) do
	check(scripts, name, "ModuleScript", "src/" .. name .. ".luau")
end
local server=child(child(place,"ServerScriptService"),"Simulation")
for _,name in ipairs({"Squad","Tuning","Motion","Layout","Pursuit","Duel","Roles"}) do
 check(server,name,"ModuleScript","src/"..name..".luau")
end
assert(child(child(child(place,"ReplicatedStorage"),"Rush"),"Link").ClassName=="RemoteEvent")
local count = 0
for _, part in ipairs(course:GetDescendants()) do
	if part.ClassName == "Part" then
		assert(part.Anchored and not part.CanCollide and part.size.X > 0 and part.size.Z > 0)
		count = count + 1
	end
end
assert(count == 1398)
for i = 1, 41 do
	local w = child(course, string.format("W%02d", i))
	assert(#w:GetChildren() >= 4)
end
print("Place OK: 19 scripts matched, 41 wall groups, " .. count .. " static parts")
