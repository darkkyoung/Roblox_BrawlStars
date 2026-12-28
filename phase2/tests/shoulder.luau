-- Project the world into the viewport using independent camera basis vectors.
local D = require("../src/Duel")
local M = require("../src/Motion")
local L = require("../src/Layout")
local sin, cos = math.sin, math.cos
local function near(x, y)
	assert(math.abs(x - y) < 1e-5, x .. " vs " .. y)
end
local function project(c, aspect, x, y, z)
	local dx, dy, dz = x - c.x, y - c.y, z - c.z
	local lateral = dx * cos(c.yaw) + dz * sin(c.yaw)
	local ahead = dx * sin(c.yaw) - dz * cos(c.yaw)
	local up = dy * cos(c.pitch) + ahead * sin(c.pitch)
	local depth = ahead * cos(c.pitch) - dy * sin(c.pitch)
	local h = 2 * depth * math.tan(math.rad(c.fov) / 2)
	return 0.5 + lateral / (aspect * h), 0.5 - up / h
end
local s = D.new(L)
local a = s.player
M.view(a, 3)
local n = 0
for _, aspect in { 4 / 3, 16 / 9, 21 / 9 } do
	for yaw = 0, 345, 15 do
		for _, distance in { 3.2, 5, 8, 14, 22, 33, 45 } do
			a.yaw = math.rad(yaw)
			a.tilt = math.deg(math.asin(2 / math.sqrt(distance ^ 2 - 2.05 ^ 2))) - M.lenses[3].angle
			local p = M.camera(a, aspect)
			local dx, dy, dz, _, reach = s:aim()
			local _, _, _, b, elev = s:guide()
			near(dx * dx + dy * dy + dz * dz, 1)
			near(sin(elev), dy)
			local x, y = project(p, aspect, a.x + dx * reach, 2 + dy * reach, a.z + dz * reach)
			near(x, 0.5)
			near(y, 0.5)
			local u, v = project(p, aspect, a.x, 2, a.z)
			assert(u > 0.30 and u < 0.42 and v > 0.70 and v < 0.76)
			local old = a.yaw
			local x0, z0 = a.x, a.z
			M.step(L, a, 1, 0, 1 / 60)
			near(a.x - x0, L.speed * cos(p.yaw) / 60)
			near(a.z - z0, L.speed * sin(p.yaw) / 60)
			near(a.yaw, old)
			a.x, a.z = x0, z0
			a.cool = 0
			a.ammo = 4
			assert(s:fire(false, false))
			local q = table.remove(s.shots)
			near(q.dx, dx)
			near(q.dy, dy)
			near(q.dz, dz)
			M.view(a, 2, b)
			near(a.yaw, b)
			M.view(a, 3)
			n += 1
		end
	end
end
-- The camera can see around cover. The projectile still starts at the player.
s:reset()
a = s.player
a.x, a.z = 3, 4
a.yaw = math.pi / 2
s.bot.x, s.bot.z = 12, 4
s.nextThink = 100
local _, _, kind = s:guide()
assert(kind == "wall")
s:step(0, 0, false, true, false)
for _ = 1, 18 do
	s:step(0, 0, false, false, false)
end
assert(s.bot.hp == 120 and s.stats[3].hits == 0)

-- Hold the bot still and trace real shots to the end of flight.
local function trial(pitch, big)
	s:reset()
	a = s.player
	M.view(a, 3)
	a.tilt = pitch - M.lenses[3].angle
	s.phase = "live"
	s.nextThink = 100
	a.energy = 100
	assert(s:fire(false, big))
	local q = s.shots[1]
	local x, y, z = q.dx, q.dy, q.dz
	local _, _, kind, bearing = s:guide()
	M.view(a, 1, bearing)
	for _ = 1, 60 do
		s:step(0, 0, false, false, false)
		if #s.shots == 0 then
			break
		end
		near(q.dx, x)
		near(q.dy, y)
		near(q.dz, z)
		near(q.y, 2 + y * (D.range - q.left))
	end
	assert(#s.shots == 0)
	return q, s.events[#s.events], kind
end
for _, big in { false, true } do
	local up, _, uk = trial(-18, big)
	assert(up.dy > 0 and up.y > 14 and uk == "range" and s.bot.hp == 120)
	local down, ground, dk = trial(55, big)
	near(ground.y, 0)
	local c = M.camera({ mode = 3, x = 0, z = 23, yaw = 0, tilt = 55 - M.lenses[3].angle }, 16 / 9)
	local u, v = project(c, 16 / 9, ground.x, ground.y, ground.z)
	near(u, 0.5)
	near(v, 0.5)
	assert(down.dy < 0 and ground.kind == "wall" and dk == "floor" and ground.y < 1 and s.bot.hp == 120)
	local high, hit, hk = trial(3, big)
	assert(high.dy > 0 and hk == "hit" and hit.kind == "hit" and hit.y > 3)
	assert(s.bot.hp == (big and 76 or 98))
	local low, feet, lk = trial(13, big)
	assert(low.dy < 0 and lk == "hit" and feet.kind == "hit" and feet.y < 1.5)
	assert(s.bot.hp == (big and 76 or 98))
end
-- A wall that is only visible below the reticle may obstruct the barrel.
-- Changing only wall height must change the result of the swept test.
local course = {
	walls = { { x = 0, z = 12, w = 10, h = 3, d = 1, kind = "low" } },
	radius = L.radius,
	speed = L.speed,
	w = L.w,
	h = L.h,
	start = L.start,
}
local cover = D.new(course)
M.view(cover.player, 3)
cover.player.tilt = 3 - M.lenses[3].angle
local _, _, _, focus = cover:aim()
local _, _, label, _, _, _, obstructed = cover:guide()
assert(focus == "hit" and label == "wall" and obstructed)
cover.map.walls[1].h = 2
local _, _, over = cover:guide()
assert(over == "hit")
cover.map.walls[1].h = 3
cover.player.tilt = 0 - M.lenses[3].angle
local _, _, headshot = cover:guide()
assert(headshot == "hit")
cover.nextThink = 100
cover:step(0, 0, false, true, false)
for _ = 1, 16 do
	cover:step(0, 0, false, false, false)
end
assert(cover.bot.hp == 98)
cover.player.tilt = -12 - M.lenses[3].angle
local _, _, overhead = cover:guide()
assert(overhead == "range")
-- Height of a bot, a low wall, the floor, and interior of a slab all matter.
local B = require("../src/Ballistics")
local function sweep(y, dy)
	return B.trace(course, cover.bot, 0, y, 23, 0, dy, -23, 0.36, false)
end
local _, side = sweep(2, 0)
local _, above = sweep(6, 0)
local _, top = sweep(9, -12)
local _, face = sweep(4, 0)
assert(side == "wall" and above == "range" and top == "wall" and face == "hit")
-- Enemy rounds and original lenses stay planar even when switching mid-flight.
for mode = 1, 3 do
	s:reset()
	M.view(s.player, mode)
	s.player.tilt = mode == 1 and 0 or -12
	s.phase = "live"
	s.nextThink = 100
	assert(s:fire(true, false))
	assert(not s.shots[1].spatial and s.shots[1].dy == 0)
	if mode ~= 3 then
		assert(s:fire(false, false))
		assert(not s.shots[2].spatial and s.shots[2].dy == 0)
		M.view(s.player, 3)
	end
	for _ = 1, 4 do
		s:step(0, 0, false, false, false)
		for _, shot in s.shots do
			near(shot.y, 2)
		end
	end
end
print("Shoulder OK:", n, "projections, strafing, elevation, cover, carryover, pulse, floor, high and low hits")
