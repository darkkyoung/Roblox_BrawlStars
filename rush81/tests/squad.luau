local S = require("../src/Squad")
local R = require("../src/Roles")
local N = require("../src/Pursuit")
local s = S.new()
local inputs = {}
for i = 1, 6 do
	inputs[i] = { x = 0, f = 0, yaw = 0 }
end
local function ticks(n)
	for _ = 1, n do
		s:step(inputs)
	end
end
local function place(i, x, z)
	local a = s.units[i]
	a.x, a.z = x, z
	return a
end
for i, c in R.defaults do
	local data = R.valid(c, i)
	for k, v in c do
		assert(data[k] == v, k)
	end
end
assert(not R.valid({ MoveSpeed = 1000 }, 1))
for _, a in s.units do
	assert(N.clear(s.map, a, a, a.cfg.Radius))
end
local a = place(1, 0, 12)
local ally = place(2, 0, 6)
local b = place(4, 0, -5)
local c = place(5, 0, -14)
assert(s:fire(a, true))
ticks(70)
assert(ally.hp == 220 and b.hp == 94 and c.hp == 220 and a.charge == 25)
assert(a.ammo == 2)
ticks(155)
assert(a.ammo == 3)
s:reset()
a = place(2, 0, 6)
b = place(4, 0, -1)
c = place(5, 4, -6)
s:fire(a, false)
assert(#s.shots == 5)
ticks(60)
assert(b.hp == 78 and c.hp == 178 and a.charge == 25 and s.stats[2].hits == 1)
a.charge = 100
s:cast(a)
ticks(30)
assert(b.hp == 23 and c.hp == 123 and a.charge == 0 and s.stats[2].pulses == 1)
s:reset()
a = place(3, 0, 13)
b = place(4, 0, 3)
c = place(5, 0, -7)
a.charge = 100
s:cast(a)
ticks(80)
assert(b.hp == 48 and c.hp == 148 and a.charge == 0)
s:reset()
a = place(1, 0, 6)
b = place(4, 0, -4)
a.charge = 100
s:cast(a)
ticks(64)
assert(b.hp == 102 and math.abs(b.z + 8) < 0.001)
s:reset()
a = place(1, 36, 10)
inputs[1].yaw = math.pi / 2
a.yaw = math.pi / 2
b = place(4, 66, 10)
assert(not s:fire(a, true))
assert(s:fire(a))
ticks(60)
assert(s.byId.W12.hp == 26)
s:fire(a)
ticks(60)
assert(not s.byId.W12 and b.hp == 120 and s.stats[1].boxes == 1)
s:reset()
inputs[1].yaw = 0
a = place(1, 0, 0)
b = place(4, 0, -8)
c = place(5, 8, -4)
s:hit(a, b, 120, { victims = {} })
assert(s.score[1] == 1 and b.dead > 0)
ticks(212)
b = s.units[4]
assert(b.hp == 120 and b.shield > 0 and c.x == 8 and a.x == 0)
s:hit(a, b, 50, { victims = {} })
assert(b.hp == 120)
s:fire(b)
assert(b.shield == 0)
s:reset()
b = place(4, 64, -8)
assert(not s:seen(1, b))
inputs[1].yaw = 0
a = place(1, 64, 0)
assert(s:seen(1, b))
a.z = 24
assert(not s:seen(1, b))
s:fire(b)
assert(s:seen(1, b))
ticks(125)
assert(not s:seen(1, b))
s:reset()
inputs[1].yaw = 0
a = place(1, 0, 0)
b = place(2, 0, 0)
ticks(4)
assert(math.abs(a.x - b.x) >= 3.799)
print("Roles, sweeps, allies, AoE, pierce, knockback, breakables, concealment, respawn and collisions OK")
for level = 1, 3 do
	s.difficulty = level
	s:reset()
	for i = 1, 120 * 90 do
		s:step({})
		if i % 6 == 0 then
			table.clear(s.events)
		end
		for _, u in s.units do
			assert(math.abs(u.x) < 76 and math.abs(u.z) < 92 and u.hp >= 0 and u.hp <= u.maxHp)
			assert(u.ammo >= 0 and u.ammo <= u.cfg.Capacity)
		end
	end
	print("90s team AI", level, s.score[1], s.score[2])
	for i, r in s.stats do
		print(i, r.shots, r.hits, r.kills, r.deaths, r.casts)
	end
	assert(s.score[1] + s.score[2] > 0)
end
