local D = require("../src/Duel")
local M = require("../src/Motion")
local L = require("../src/Layout")
local T = require("../src/Tuning")
local s = D.new(L)
local function tick(n, held)
	for _ = 1, n do
		s:step(0, 0, held, false, false)
	end
end
local function near(x, y)
	assert(math.abs(x - y) < 1e-5, tostring(x) .. " vs " .. y)
end
s:reset(1)
s:step(0, 0, false, false, true)
tick(43)
assert(s.player.ammo == 3 and s.player.reload == 0)
tick(20)
assert(s.player.reload > 0)
near(s.bot.hp, 94)
local old = s.player.reload
assert(s:fire(false, false))
tick(42)
near(s.player.reload, old)
s:reset()
tick(200, true)
near(s.bot.hp, 16)
assert(s.player.ammo == 0 and s.stats[2].shots == 6)
tick(200, true)
assert(s.phase == "ko" and s.stats[2].kills == 1)
tick(220)
assert(s.phase == "ready" and s.player.hp == 120 and s.bot.hp == 120)
s:step(0, 0, false, false, true)
tick(80)
near(s.bot.hp, 94)
tick(260)
near(s.bot.hp, 94)
tick(140)
assert(s.bot.hp > 104 and s.bot.hp < 109)
s.bot.hp = 100
s.bot.quiet = 3
assert(s:fire(true, false))
tick(60)
near(s.bot.hp, 100)
near(s.player.hp, 94)
tick(300)
near(s.player.hp, 94)
tick(120)
near(s.player.hp, 106)
s:step(0, 0, false, true, false)
tick(100)
near(s.player.hp, 106.1)
s:reset(1)
s.player.x, s.player.z = 17, 24
s.bot.x, s.bot.z = 17, 3
local _, _, kind = s:guide()
assert(kind == "wall")
s:step(0, 0, false, false, true)
tick(100)
near(s.bot.hp, 120)
assert(#s.shots == 0)
s:reset(1)
s.player.z = 20
s:step(0, 0, false, false, true)
tick(100)
assert(#s.shots == 0 and s.bot.hp == 120)
print("OK: ammo, five-hit KO, respawn, heal after silence, fire/impact interruption, walls and range")
math.randomseed(108)
local function legal(a)
	assert(math.abs(a.x) <= L.w - L.radius + 0.001 and math.abs(a.z) <= L.h - L.radius + 0.001)
	for _, w in L.walls do
		local dx = math.max(0, math.abs(w.x - a.x) - w.w / 2)
		local dz = math.max(0, math.abs(w.z - a.z) - w.d / 2)
		assert(dx * dx + dz * dz >= L.radius ^ 2 - 0.0001, w.id)
	end
end
for i = 1, 3 do
	s:reset(i)
	local x, z
	for j = 1, 12000 do
		if j % 45 == 1 then
			x, z = math.random(-1, 1), math.random(-1, 1)
		end
		s.player.mode = j % 4 + 1
		s:step(x, z, false, false, j % 85 == 0)
		legal(s.player)
		legal(s.bot)
		for _, a in { s.player, s.bot } do
			assert(a.hp >= 0 and a.hp <= T.Health and a.ammo >= 0 and a.ammo <= T.Capacity)
		end
	end
end
print("OK: 36000 movement/angle steps across 3 exercises")
for _, aspect in { 4 / 3, 16 / 9, 21 / 9, 1, 0.6 } do
	for mode = 1, 4 do
		local a = M.new(L, mode)
		for _, x in { -34, 0, 34 } do
			for _, z in { -28, 0, 28 } do
				a.x, a.z = x, z
				local c = M.camera(a, aspect)
				local t = math.tan(math.rad(c.fov * 0.5))
				local d = c.y * math.sin(c.pitch) + (c.z - z) * math.cos(c.pitch)
				local u = (x - c.x) / d / t / aspect
				local v = ((c.z - z) * math.sin(c.pitch) - c.y * math.cos(c.pitch)) / d / t
				assert(
					math.max(math.abs(u), math.abs(v)) < 0.96,
					string.format("clip %.2f %d %.2f %.2f", aspect, mode, u, v)
				)
			end
		end
	end
end
print("OK: 180 framing samples")
-- At the same input and simulation time, switching only the lens must not change combat.
local function trial(variable)
	local arena = D.new(L)
	arena:reset(3)
	local hashes = {}
	local fireCount = 0
	for i = 1, 720 do
		if variable then
			arena.player.mode = math.ceil(i / 45) % 4 + 1
		end
		arena:step(0, 0, false, false, i == 1)
		for _, event in arena.events do
			if event.enemy and event.kind == "muzzle" then
				fireCount += 1
			end
		end
		table.clear(arena.events)
		hashes[i] = string.format(
			"%f,%f,%f,%f,%f,%d",
			arena.bot.x,
			arena.bot.z,
			arena.bot.hp,
			arena.player.hp,
			arena.player.reload,
			#arena.shots
		)
	end
	assert(fireCount >= 4)
	return hashes
end
local a, b = trial(false), trial(true)
for i, v in a do
	assert(v == b[i])
end
local p = M.new(L, 1)
p.x, p.z = 0, 0
M.step(L, p, 1, 1, 1 / 60)
near(math.sqrt(p.x ^ 2 + p.z ^ 2), T.MoveSpeed / 60)
p.x, p.z = 17, 20
for _ = 1, 60 do
	M.step(L, p, 0, 1, 1 / 60)
end
near(p.z, 17.5 + T.Radius)
print("OK: deterministic bot fight, camera independence, diagonal and wall contact")
