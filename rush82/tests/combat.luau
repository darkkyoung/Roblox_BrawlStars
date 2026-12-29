local D = require("../src/Duel")
local L = require("../src/Layout")
local T = require("../src/Tuning")
local N = require("../src/Pursuit")
local s = D.new(L)
local function near(x, y)
	assert(math.abs(x - y) < 0.0001, tostring(x) .. " != " .. tostring(y))
end
local function ticks(n, shoot, special)
	for i = 1, n do
		s:step(0, 0, false, false, i == 1 and shoot, i == 1 and special)
	end
end
assert(T.Angles[1] == 60 and #T.Angles == 1 and L.w == 63 and L.h == 99 and T.Depth == 66 and T.Fov == 9)
for i, w in L.walls do
	for j, v in L.walls do
		if j <= i then
			continue
		end
		assert(
			math.abs(w.x - v.x) >= (w.w + v.w) / 2 or math.abs(w.z - v.z) >= (w.d + v.d) / 2,
			w.id .. " overlaps " .. v.id
		)
	end
end
for _, exercise in { 1, 4 } do
	s:reset(exercise)
	local visited = { [s.graph[3]] = true }
	local q = { s.graph[3] }
	local k = 1
	while k <= #q do
		for _, p in q[k].links do
			if not visited[p] then
				visited[p] = true
				table.insert(q, p)
			end
		end
		k += 1
	end
	for _, p in s.graph do
		assert(visited[p], "isolated cell")
	end
	print(exercise, "reachable floor tiles", #q)
end
s:reset(1)
local a = s.player
for _ = 1, 3 do
	ticks(60, true)
end
assert(s.bot.hp == 42 and a.ammo == 0 and a.charge == 75 and not s:cast(false))
ticks(130)
assert(a.ammo == 0)
ticks(2)
assert(a.ammo == 1)
ticks(60, true)
assert(a.charge == 100 and s.bot.hp == 16)
a.z = -5
ticks(23, false, true)
assert(s.bot.hp == 16 and a.charge == 0)
ticks(1)
assert(s.bot.hp == 0 and s.phase == "ko" and s.row.kills == 1 and s.row.hits == 4 and s.row.pulses == 1)
ticks(212)
assert(s.phase == "ready" and s.player.charge == 0 and s.bot.hp == 120)
print("Reload, four hits, charge, cast, KO and respawn OK")
s:reset(1)
s.phase = "live"
s.player.hp = 60
ticks(360)
near(s.player.hp, 60)
ticks(120)
near(s.player.hp, 72)
near(s.row.healing, 12)
assert(s:fire(false, true))
ticks(120)
near(s.player.hp, 72)
for _, degrees in { 0, 35, 36, 180 } do
	s:reset(5)
	s.player.yaw = math.rad(degrees)
	ticks(55, false, true)
	assert(s.player.ammo == 3 and s.player.charge == 0)
	near(s.bot.hp, degrees <= 35 and 102 or 120)
	near(s.bot.z, degrees <= 35 and -9 or -5)
end
s:reset(5)
s.bot.z = -7.01
ticks(60, false, true)
assert(s.bot.hp == 120)
s:reset(5)
-- Aim horizontally through a steel wall.
s.player.x, s.bot.x = 12, 24
s.player.z, s.bot.z = 0, 0
s.player.yaw = math.pi / 2
ticks(60, false, true)
assert(s.bot.hp == 120)
s:reset(5)
s.player.x, s.bot.x = 2, 11
s.player.z, s.bot.z = 0, 0
s.player.yaw = math.pi / 2
ticks(60, false, true)
near(s.bot.x, 15 - T.Radius)
assert(s.bot.hp == 102)
print("Heal delay, arc, range, wall blocking, clipped push OK")
s:reset(4)
s.nextThink = 999
ticks(60, true)
assert(s.byId.W41.hp == 26 and s.bot.hp == 120)
ticks(60, true)
assert(not s.byId.W41 and s.graph[0] and s.row.boxes == 1 and s.player.charge == 0)
s.nextThink = 999
s.bot.mx, s.bot.mz = 0, 0
ticks(60, true)
assert(s.bot.hp == 94 and s.row.hits == 1 and s.player.charge == 25)
s:reset()
assert(s.byId.W41.hp == 52 and not s.graph[0])
print("Box collision, route update and reset OK")
for level = 1, 3 do
	s.difficulty = level
	for _, course in { 3, 4 } do
		s:reset(course)
		s.phase = "live"
		for _ = 1, 120 * 30 do
			ticks(1)
			if s.phase == "ko" then
				break
			end
		end
		print("Bot", level, course, s.t, s.row.taken, s.bot.state)
		assert(s.row.taken > 0)
	end
end
s:reset(3)
s.bot.hp = 29
N.think(s)
assert(s.bot.state == "retreat")
s:reset(3)
s.bot.z = 8
s.bot.charge = 100
N.think(s)
assert(s.bot.cast > 0)
s:reset(3)
s:fire(false, true)
s.shots[1].z = -1
N.think(s)
assert(s.bot.state == "dodge")
print("Bot reactions OK")
