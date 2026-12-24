-- Each scenario exercises real match rules with controlled positions, independent
-- of how well the planner happens to play in a random match.
local S = require("../src/server/Match")
local C = require("../src/shared/Catalog")
local G = require("../src/shared/Geo")
local W = require("../src/shared/Wire")
local function make(id)
	local s = S.new(id, nil, 37)
	for _, a in s.actors do
		a.bot = false
		a.invuln = 0
	end
	s.freeze = 0
	return s, s.actors[1], s.actors[4]
end
local function advance(s, n)
	for _ = 1, n or 1 do
		s:step(C.tick)
	end
end
local function win(s, team)
	assert(s.finished and s.winner == team, s.id .. " wrong result")
	local stop = s.t
	advance(s, 2)
	assert(s.t == stop and s.winner == team)
	local w = W.read(W.write(s), W.roster(s))
	assert(#w.actors == s.mode.n and w.scores[1] == s.scores[1])
	print("OK", s.id, s.reason, team)
end
local function warp(a, p)
	a.x, a.z = p.x, p.z
end
local s, a, b = make("relay")
s.scores[1] = 6
for _ = 1, 4 do
	s:pickup(a.x, a.z, "box", 10)
end
advance(s)
assert(a.carry == 3)
warp(a, s.map.docks[1])
advance(s)
win(s, 1)
for _, id in { "zone", "beacon" } do
	s, a, b = make(id)
	a.x, a.z = s.ring.x + 3, s.ring.z
	b.x, b.z = s.ring.x - 3, s.ring.z
	advance(s)
	assert(s.ring.team == 3 and s.scores[1] == 0)
	b.x, b.z = 42, -10
	s.scores[1] = s.mode.limit - 0.02
	advance(s)
	win(s, 1)
end
s, a, b = make("ball")
a.x, a.z = 0, 0
advance(s)
assert(s.ball.owner == 1)
a.x, a.z = 50, 0
a.delay = 0
a.input.ax = 1
a.input.az = 0
a.input.fire = true
advance(s, 3)
assert(s.scores[1] == 1 and s.freeze > 0 and s.ball.owner == 0)
s.freeze = 0
s.scores[1] = 2
s.ball.x = 51
s.ball.vx = 70
advance(s)
win(s, 1)
s, a, b = make("push")
a.x, a.z = -3, 0
b.x, b.z = 3, 0
advance(s)
assert(s.cart.team == 3 and s.cart.p == 0.5)
s.cart.p = 0.9999
b.x = 33
advance(s)
win(s, 1)
s, a, b = make("clash")
s:hurt(b, 500, a)
assert(a.kills == 1 and s.scores[1] == 1 and b.hp == 0)
advance(s, 95)
assert(b.hp == b.max and b.invuln > 0)
s.scores[1] = 19
b.invuln = 0
s:hurt(b, 500, a)
win(s, 1)
s, a = make("squad")
for i = 1, 3 do
	for j = 4, 6 do
		s:hurt(s.actors[j], 500, a, true)
	end
	advance(s)
	if i < 3 then
		assert(s.round == i + 1 and s.scores[1] == i and s.actors[4].hp > 0)
		s.freeze = 0
	end
end
win(s, 1)
for _, id in { "solo", "duo" } do
	s, a = make(id)
	s:pickup(a.x, a.z, "cell", 3)
	advance(s)
	assert(a.bonus == 1)
	s.roundTime = 41
	advance(s)
	assert(s.storm.r < 31)
	for _, p in s.actors do
		if p.team ~= 1 then
			s:hurt(p, 500, a, true)
			assert(p.respawn < 0)
		end
	end
	advance(s)
	win(s, 1)
end
s, a, b = make("raid")
warp(a, s.pulse)
advance(s)
assert(s.pulse.owner == 1)
s:hurt(a, 500, b)
assert(s.pulse.owner == 0 and s.pulse.ttl > 0)
warp(b, s.pulse)
advance(s)
assert(s.pulse.owner == 4)
s.scores[2] = 1
warp(b, s.map.docks[1])
advance(s)
win(s, 2)
s, a, b = make("flag")
warp(a, s.map.docks[2])
advance(s)
assert(s.flags[2].owner == 1)
s.scores[1] = 2
warp(a, s.map.docks[1])
advance(s)
win(s, 1)
s, a = make("boss")
advance(s, 56)
assert(#s.blasts == 3 and s.boss.phase == 1)
s:damageBoss(a, 6000)
advance(s)
assert(s.boss.phase == 3)
s:damageBoss(a, 2000)
win(s, 1)
s = make("boss")
for _, p in s.actors do
	s:hurt(p, 999, nil, true)
end
advance(s)
win(s, 2)
s, a = make("clash")
assert(not G.clear(s.map, { x = -9, z = 0 }, { x = 9, z = 0 }, 0.6))
assert(G.clear(s.map, { x = -9, z = 6 }, { x = 9, z = 6 }, 0.6))
s.t = s.mode.time
advance(s)
win(s, 0)
for i = 1, #C.heroes do
	s, a = make("clash")
	a.hero = i
	a.max = C.heroes[i].hp
	s:spawn(a)
	a.input.fire = true
	advance(s)
	assert(a.ammo == C.heroes[i].ammo - 1)
	a.energy = 100
	a.input.special = true
	advance(s)
	assert(a.energy == 0 and a.delay > 0)
end
print("Objectives, combat and six specials OK")
