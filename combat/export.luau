local L = require("./src/Layout")
local function box(name, c, x, y, z, w, h, d, a)
	print(name, c, x, y, z, w, h, d, a or 0)
end
local function mark(c, x, z, w, d, a)
	box("Floor", c, x, 0.02, z, w, 0.04, d, a)
end
-- Parcel sorting court. Recessed tile joints, painted landing marks and two loading bays.
box("Floor", "304962", 0, -1.4, 0, 600, 1, 600)
box("Floor", "568B88", 0, -0.56, 0, 76, 0.94, 64)
for i = -6, 5 do
	for j = -5, 4 do
		local tint = if (i + j) % 2 == 0 then "82BDA7" else "86C0AA"
		box("Floor", tint, i * 6 + 3, -0.14, j * 6 + 3, 5.963, 0.28, 5.963)
	end
end
for _, s in { -1, 1 } do
	local c = s == 1 and "B2F5EC" or "FFD3B4"
	mark(c, 0, 28.5 * s, 69, 0.17)
	mark("BEDDCA", 34.5 * s, 0, 0.17, 57)
	for i = -2, 2 do
		mark(c, i * 1.5, 24 * s, 0.75, 2, -0.45)
	end
	for i = -5, 5 do
		mark("BEDDCA", i * 6, 0, 1.95, 0.14)
	end
	for i = 1, 28 do
		local t = math.pi * 2 * i / 28
		mark(c, 3.6 * math.sin(t), 12 * s + 3.6 * math.cos(t), 0.77, 0.185, t)
	end
end
for i = 1, 36 do
	local t = math.pi * 2 * i / 36
	mark("D3EAD4", 5 * math.sin(t), 5 * math.cos(t), 0.81, 0.19, t)
end
local ink = "254558"
local cyan = "51DEDC"
local amber = "FFB854"
for _, w in L.walls do
	local x, z, h, dx, dz = w.x, w.z, w.h, w.w, w.d
	local edge = w.kind == "edge"
	local band = if edge then "5E7185" elseif w.kind == "tall" then amber elseif w.kind == "low" then cyan else "A1B6C6"
	local col = if edge then "395774" elseif w.kind == "tall" then "865148" else "34637A"
	local cap = if edge then "82909B" elseif w.kind == "tall" then "EB9558" else "80CDDD"
	box(w.id, ink, x, 0.18, z, dx, 0.36, dz)
	box(w.id, col, x, h / 2 - 0.19, z, dx - 0.03, h - 1.10, dz - 0.03)
	box(w.id, band, x, h - 0.57, z, dx, 0.34, dz)
	box(w.id, cap, x, h - 0.20, z, dx - 0.015, 0.40, dz - 0.015)
	if not edge then
		for _, side in { -1, 1 } do
			local along = dx > dz
			local px = x + (along and side * (dx * 0.5 - 0.57) or 0)
			local pz = z + (along and 0 or side * (dz * 0.5 - 0.57))
			box(w.id, band, px, h + 0.025, pz, along and 0.46 or dx - 0.52, 0.05, along and dz - 0.52 or 0.46)
		end
	end
end
