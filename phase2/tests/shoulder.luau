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
			local b = M.bearing(a)
			local x, y = project(p, aspect, a.x + sin(b) * distance, 2, a.z - cos(b) * distance)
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
			near(q.dx, sin(b))
			near(q.dz, -cos(b))
			M.view(a, 2)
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
print("Shoulder OK:", n, "projections, strafing, firing, aim carryover and muzzle obstruction")
