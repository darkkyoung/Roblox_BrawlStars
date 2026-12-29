local T = if script then require(script.Parent.Tuning) else require("./Tuning")
local L = { w = 63, h = 99, start = { x = 0, z = 18 }, radius = T.Radius, speed = T.MoveSpeed, walls = {} }
local function add(x, z, w, d, h, kind)
	table.insert(L.walls, { x = x, z = z, w = w, d = d, h = h, kind = kind, id = string.format("W%02d", #L.walls + 1) })
end
-- Parallel packing lanes flank a straight sightline. Rotate 180 degrees for the other team.
for _, s in { -1, 1 } do
	local function tile(x, z, w, d, k)
		add(
			6 * x * s,
			6 * z * s,
			w * 6,
			d * 6,
			({ tall = 5.35, low = 4.8, crate = 4.8, sorter = 5.3, hedge = 5.1 })[k],
			k
		)
	end
	tile(3, -1, 1, 3, "tall")
	tile(3.5, 2, 2, 1, "low")
	tile(3, 1, 1, 1, "crate")
	tile(3, -3, 1, 1, "crate")
	tile(6, 0, 3, 1, "sorter")
	tile(8.5, 3, 2, 1, "low")
	tile(9, -4, 3, 1, "hedge")
	tile(7, -3, 1, 1, "crate")
	tile(-2, 5, 3, 1, "low")
	tile(5.5, 6, 2, 1, "sorter")
	tile(-6, 7, 1, 3, "tall")
	tile(1, 7, 1, 1, "crate")
	tile(8, 9, 3, 1, "hedge")
	tile(3, 10, 1, 3, "tall")
	tile(-2.5, 10, 2, 1, "low")
	tile(-7, 12, 1, 1, "crate")
	tile(0, 13, 3, 1, "sorter")
	tile(6.5, 14, 2, 1, "low")
	add(64 * s, 0, 2, 198, 2.5, "edge")
	add(0, 100 * s, 130, 2, 2.5, "edge")
end
add(0, 0, 6, 6, 4.8, "drill")
return L
