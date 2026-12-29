-- Feed both releases the same world inputs. Visual fields and camera poses may differ.
local D0 = require("../../rush61/src/Duel")
local D1 = require("../src/Duel")
local a = D0.new(require("../../rush61/src/Layout"))
local b = D1.new(require("../src/Layout"))
local function same(x, y, keys)
	for _, k in keys do
		assert(x[k] == y[k], k .. " diverged")
	end
end
local fields = { "hp", "x", "z", "yaw", "ammo", "charge", "cast", "cool", "reload", "push", "wind", "state", "regen" }
local shotFields = { "x", "z", "left", "dx", "dz", "enemy", "damage" }
for i, w in a.map.walls do
	same(w, b.map.walls[i], { "x", "z", "d", "w", "kind", "id" })
end
local frames = 0
for mode = 1, 5 do
	for level = 1, 3 do
		a.difficulty, b.difficulty = level, level
		a:reset(mode)
		b:reset(mode)
		for n = 1, 2400 do
			for _, s in { a, b } do
				s.player.yaw = 0.68 * math.sin(n / 92)
				s:step(math.sin(n / 151), math.cos(n / 143), n % 202 < 98, false, n % 123 == 0, n % 43 == 1)
			end
			same(a.player, b.player, fields)
			same(a.bot, b.bot, fields)
			same(a, b, { "t", "phase", "result" })
			assert(#a.shots == #b.shots and #a.map.walls == #b.map.walls)
			for i, q in a.shots do
				same(q, b.shots[i], shotFields)
			end
			for k, v in a.row do
				assert(b.row[k] == v, k)
			end
			frames += 1
		end
	end
end
print("v0.6.1 combat parity OK", frames, "steps")
