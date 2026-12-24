-- Inspect the final binary place with an independent deserializer.
local d = fs.read("builds/ParcelRush-v0.1.rbxl", "rbxl")
local rep = d:FindFirstChild("ReplicatedStorage"):FindFirstChild("Rush")
local srv = d:FindFirstChild("ServerScriptService"):FindFirstChild("Arena")
local cli = d:FindFirstChild("StarterPlayer"):FindFirstChild("StarterPlayerScripts"):FindFirstChild("RushClient")
assert(rep:FindFirstChild("Link").ClassName == "RemoteEvent")
local function check(parent, dir, scripts)
	for _, name in ipairs(scripts) do
		local kind, ext = "ModuleScript", ".luau"
		if name == "Service" then
			kind, ext = "Script", ".server.luau"
		elseif name == "Play" then
			kind, ext = "LocalScript", ".client.luau"
		end
		local sc = parent:FindFirstChild(name)
		assert(sc and sc.ClassName == kind, name)
		assert(
			tostring(sc.Source) == tostring(fs.read("src/" .. dir .. "/" .. name .. ext, "txt")),
			name .. " differs"
		)
		if kind ~= "ModuleScript" then
			assert(not sc.Disabled, name .. " disabled")
		end
	end
	print("verified", dir, #scripts)
end
check(rep, "shared", { "Catalog", "Geo", "Fields", "Wire" })
check(srv, "server", { "Service", "Bots", "Nav", "Rules", "Match" })
check(cli, "client", { "Play", "Courts", "Figures", "Hud", "Menu", "Shapes", "Stage", "View", "Widgets" })
local set = d:FindFirstChild("Workspace"):FindFirstChild("StudioPreview")
local parts = set:GetChildren()
assert(#parts > 750)
for _, obj in ipairs(parts) do
	assert(obj.ClassName == "Part" and obj.Anchored and not obj.CanCollide)
end
print("Preview", #parts, "parts")
