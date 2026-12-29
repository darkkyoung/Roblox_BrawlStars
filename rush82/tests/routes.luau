local D = require("../src/Duel")
local L = require("../src/Layout")
local M = require("../src/Motion")
local N = require("../src/Pursuit")
local s = D.new(L)
local points = {}
for k, p in s.graph do
	table.insert(points, k)
end
table.sort(points)
local stuck = 0
for i = 1, 60 do
	local a, b = s.bot, s.player
	local start = s.graph[points[(i * 47) % #points + 1]]
	local goal = s.graph[points[(i * 107 + 4) % #points + 1]]
	a.x, a.z = start.x, start.z
	b.x, b.z = goal.x, goal.z
	local reached = false
	for t = 1, 330 do
		if N.clear(s.map, a, b, 0.58) and (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 < 37 ^ 2 then
			reached = true
			break
		end
		local p = N.next(s.map, s.graph, a, b, false)
		M.step(s.map, a, p.x - a.x, a.z - p.z, 0.1)
	end
	if not reached then
		stuck += 1
		print("stuck", i, start.x, start.z, a.x, a.z, b.x, b.z)
	end
end
print(stuck, "stuck of 60")
assert(stuck == 0)
