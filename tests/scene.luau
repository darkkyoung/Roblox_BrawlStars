local id, kind = ...
local C = require(kit.Catalog)
local S = require(server.Match)
local W = require(kit.Wire)
local Stage = require(client.Stage)
moveModels = true
if id == "lobby" then
	local scene = Stage.lobby(1, 1)
	scene:update(0, cam)
	exportParts(scene.root)
else
	local humans = {}
	for i = 1, C.modes[id].n do
		humans[i] = { name = tostring(i), hero = (i - 1) % 6 + 1, paint = 1 }
	end
	local s = S.new(id, humans, 1127)
	local roster = W.roster(s)
	local stage = Stage.new(id, roster, 1)
	s.freeze = 0
	if id == "clash" then
		local loc = { { -14, 15 }, { -25, -10 }, { -35, 8 }, { 24, -11 }, { 29, 14 }, { 9, -13 } }
		for i, a in s.actors do
			a.x, a.z = table.unpack(loc[i])
			a.ax, a.az = require(kit.Geo).toward(a, { x = 0, z = 0 })
			a.invuln = 0
			s:shot(a, a.ax, a.az, 22, 42, 30, "shot", 0.91)
		end
		for _ = 1, 5 do
			s:step(C.tick)
		end
	else
		for _, a in s.actors do
			a.bot = true
		end
		for _ = 1, 80 do
			s:step(C.tick)
			table.clear(s.fx)
		end
	end
	local w = W.read(W.write(s), roster)
	stage:snapshot(w)
	stage:update(1 / 30, tonumber(kind) or 1)
	local View = require(client.View)
	local v = View.new()
	local a = s.actors[1]
	v:set(tonumber(kind) or 1, a.ax, a.az)
	cam.ViewportSize = vec(1280, 720)
	v:update(cam, stage.rigs[1], s.map, 1 / 30)
	if kind == "preview" then
		stage.cursor:Destroy()
		for _, p in stage.aim do
			p:Destroy()
		end
	else
		stage:guide(a, a.ax, a.az, 23, cam, v.goal)
	end
	exportParts(stage.root)
end
local cp = cam.CFrame
for _, a in { cp.Position, cp.x, cp.y, cp.z } do
	print("Camera", a.X, a.Y, a.Z)
end
print("FOV", cam.FieldOfView)
