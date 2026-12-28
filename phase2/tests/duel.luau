local D = require("../src/Duel")
local L = require("../src/Layout")
local M = require("../src/Motion")
local s = D.new(L)
local function run(n, held)
	for _ = 1, n do
		s:step(0, 0, held, false, false)
		table.clear(s.events)
	end
end
local function fresh()
	s:reset()
	s:clearStats()
end
run(180, false)
assert(s.phase == "ready" and s.t == 0 and s.player.hp == 120)
local _, _, kind = s:guide()
assert(kind == "hit")
s:step(0, 0, false, true, false)
assert(#s.shots == 1 and s.player.ammo == 3)
M.view(s.player, 2)
run(16, false)
assert(s.stats[1].hits == 1 and s.stats[1].dealt == 22 and s.stats[2].hits == 0)
assert(s.bot.hp == 98 and s.player.energy > 55)
s:reset()
assert(s.player.mode == 2 and s.bot.hp == 120 and s.stats[1].hits == 1)
fresh()
s.player.x, s.player.z = 0, 4
s.bot.x, s.bot.z = 11, 4
s.player.yaw = math.pi / 2
local x, _, blocked = s:guide()
assert(blocked == "wall" and math.abs(x - 4.14) < 0.001)
s.nextThink = 100
run(20, true)
assert(s.bot.hp == 120 and s.stats[2].shots == 2 and s.stats[2].hits == 0 and #s.shots == 0)
-- Repeat under identical fixed inputs. Lens selection must never change combat.
local stamp
for i = 1, 3 do
	fresh()
	M.view(s.player, i)
	s.nextThink = 100
	run(48, true)
	assert(s.player.ammo == 0 and s.stats[i].shots == 4 and s.player.energy < 100)
	run(4, false)
	assert(s.player.ammo == 1)
	run(10, false)
	assert(s.bot.hp == 32 and s.player.energy == 100)
	s:step(0, 0, false, false, true)
	assert(s.player.energy == 0 and s.player.ammo == 1 and s.shots[1].big)
	run(12, false)
	assert(s.phase == "ko" and s.stats[i].kills == 1 and s.stats[i].dealt == 120 and s.stats[i].hits == 5)
	run(110, false)
	assert(
		s.phase == "ready" and s.player.mode == i and s.player.hp == 120 and s.bot.hp == 120 and #s.shots == 0
	)
	fresh()
	run(300, true)
	local now = { s.bot.x, s.bot.z, s.bot.hp, s.player.hp, s.stats[i].shots, s.stats[i].hits }
	if stamp then
		for j, v in now do
			assert(v == stamp[j])
		end
	end
	stamp = now
end
-- Repeat pursuit through both lanes, corners and perimeter against a still player.
local n = 0
for x0 = -42, 42, 7 do
	for z0 = -35, 35, 7 do
		fresh()
		s.player.x, s.player.z = x0, z0
		M.step(L, s.player, 0, 0, 1 / 60)
		if s.player.x ~= x0 or s.player.z ~= z0 then
			continue
		end
		n += 1
		s.phase = "live"
		local warned = false
		for _ = 1, 1500 do
			run(1, false)
			warned = warned or s.bot.wind > 0
			if s.player.hp < 120 then
				assert(warned)
			end
			if s.phase == "ko" then
				break
			end
		end
		assert(s.phase == "ko" and s.stats[3].taken == 120 and s.stats[3].deaths == 1, x0 .. "," .. z0)
	end
end
assert(n == 113)
print("Duel OK: 3 lenses, fire attribution, cover, ammo, pulse, KO, respawn and", n, "bot pursuit positions")
