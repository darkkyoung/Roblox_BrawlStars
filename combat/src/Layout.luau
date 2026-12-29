local T = if script then require(script.Parent.Tuning) else require("./Tuning")
local L = { w = 36, h = 30, start = { x = 0, z = 12 }, radius = T.Radius, speed = T.MoveSpeed, walls = {} }
local function add(x, z, w, d, h, kind)
	table.insert(L.walls, { x = x, z = z, w = w, d = d, h = h, kind = kind, id = string.format("W%02d", #L.walls + 1) })
end
-- Straight centre lane with two staggered alternate routes.
for _, s in { -1, 1 } do
	add(17 * s, 15 * s, 12, 5, 4.1, "low")
	add(13 * s, -5 * s, 5, 12, 5.4, "tall")
end
for _, s in { -1, 1 } do
	add(37 * s, 0, 2, 60, 2.25, "edge")
	add(0, 31 * s, 76, 2, 2.25, "edge")
end
return L
