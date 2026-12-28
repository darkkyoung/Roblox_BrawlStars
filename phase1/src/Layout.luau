-- The course builder, solver and visibility tests share the same footprints in studs.
local L = {
	w = 46,
	h = 37,
	start = { x = 0, z = 23 },
	radius = 1.45,
	speed = 16,
	walls = {},
}
local function block(x, z, w, d, h, kind)
	local n = #L.walls + 1
	L.walls[n] = { x = x, z = z, w = w, d = d, h = h, id = string.format("W%02d", n), kind = kind or "mid" }
end
-- Straight run north. The clear width changes from nine to six.
for _, side in { -1, 1 } do
	block(6 * side, 4, 3, 16, 5.4)
	block(4.5 * side, -13, 3, 10, 8.6, "tall")
end
-- West: turning both ways around an L, then weaving through offset blocks.
block(-24, 12, 18, 4, 5.4)
block(-31, 4, 4, 12, 5.4)
block(-20, -7, 10, 5, 3, "low")
block(-34, -16, 10, 5, 5.4)
block(-19, -24, 10, 5, 3, "low")
-- East: a long blind corner, one low obstacle, and a tall double turn.
block(27, 14, 4, 18, 9.6, "tall")
block(19, 7, 12, 4, 9.6, "tall")
block(36, -2, 9, 5, 3, "low")
block(18, -11, 4, 15, 6.4)
block(27, -20, 22, 3, 6.4)
-- Continuous inner boundary; side pieces meet at the edge without overlap.
for _, s in { -1, 1 } do
	block(s * (L.w + 1), 0, 2, L.h * 2, 3.5, "edge")
	block(0, s * (L.h + 1), L.w * 2 + 4, 2, 3.5, "edge")
end
return L
