local L = require("./src/Layout")
local function box(name, c, x, y, z, w, h, d, a)
	print(name, c, x, y, z, w, h, d, a or 0)
end
local function mark(c, x, z, w, d, a)
	box("Floor", c, x, 0.02, z, w, 0.04, d, a)
end
-- Parcel sorting court. Recessed tile joints, painted landing marks and two loading bays.
box("Floor", "304962", 0, -1.4, 0, 600, 1, 600)
box("Floor", "54898A", 0, -0.6, 0, 130, 1, 202)
for i = -10, 10 do
	for j = -16, 16 do
		box("Floor", (i + j) % 2 == 0 and "8DD2BD" or "86CCB8", i * 6, -0.14, j * 6, 5.95, 0.28, 5.95)
	end
end
for _, s in { -1, 1 } do
	local c = s == 1 and "D2F7EC" or "FFE5BD"
	mark(c, 60 * s, 0, 0.23, 192)
	mark(c, 0, 96 * s, 120, 0.23)
	for j = -7, 7 do
		mark("CBECDE", 48 * s, j * 12, 0.19, 7)
	end
	for i = 1, 32 do
		local t = math.pi * 2 * i / 32
		mark(c, 4.3 * math.sin(t), (s > 0 and 18 or -15) + 4.3 * math.cos(t), 0.85, 0.19, t)
	end
	for j = -3, 3 do
		for _, x in { -1, 1 } do
			mark(c, 0.65 * x, j * 24 + 6 * s, 0.38, 1.75, x * s * 0.85)
		end
	end
end
local ink = "254558"
local cyan = "51DEDC"
local amber = "FFB854"
-- The apron sits outside the collision rectangle and fills wide displays.
for _, side in { -1, 1 } do
	box("Floor", "335B6F", side * 82, -0.52, 0, 34, 0.8, 202)
	box("Floor", "426D7E", 0, -0.52, side * 116, 195, 0.8, 30)
	for j = -8, 8 do
		box("Floor", "477788", side * 73, -0.09, j * 12, 13.6, 0.11, 11.65)
		box("Floor", "70949A", side * 66, 0.025, j * 12, 0.36, 0.16, 9)
		for k = -1, 1 do
			box("Floor", "F8C454", side * 68, 0.04, j * 12 + k * 1.45, 1.5, 0.12, 0.69, side * 0.5)
		end
	end
end
local function scaledBox(id, c, x, y, z, w, h, d, a)
	local ratio = 1
	local wall = L.walls[tonumber(string.sub(id, 2))]
	if wall.kind == "sorter" then
		ratio = wall.h / 6.2
	elseif wall.kind == "crate" or wall.kind == "drill" then
		ratio = wall.h / 4.585
	end
	box(id, c, x, y * ratio, z, w, h * ratio, d, a)
end
for _, w in L.walls do
	local x, z, h, dx, dz = w.x, w.z, w.h, w.w, w.d
	if w.kind == "crate" or w.kind == "drill" then
		scaledBox(w.id, "915839", x, 0.24, z, 5.94, 0.48, 5.94)
		scaledBox(w.id, "D89656", x, 2.25, z, 5.89, 4.1, 5.89)
		scaledBox(w.id, "F5B96C", x, 4.32, z, 5.98, 0.32, 5.98)
		scaledBox(w.id, "FFE2A7", x, 4.51, z, 1.0, 0.08, 5.98)
		scaledBox(w.id, "FFE2A7", x, 3.72, z + 2.96, 1.0, 1.5, 0.08)
		scaledBox(w.id, "FFF6DA", x + 1.7, 4.51, z + 1.4, 1.4, 0.07, 1.0, 0.12)
		scaledBox(w.id, ink, x + 1.7, 4.56, z + 1.4, 0.85, 0.05, 0.29, 0.12)
		continue
	end
	if w.kind == "sorter" then
		scaledBox(w.id, ink, x, 1.8, z, dx, 3.6, dz)
		local n = dx / 2 - 3
		for i = -n, n do
			scaledBox(w.id, "66859A", x + i, 3.76, z, 0.86, 0.32, 5.7)
		end
		for _, side in { -1, 1 } do
			scaledBox(w.id, "FC8933", x + side * (dx / 2 - 1.25), 4.27, z, 2.5, 2.6, 6)
			scaledBox(w.id, "FFCF59", x + side * (dx / 2 - 1.25), 5.64, z, 1.8, 0.18, 4.2)
			scaledBox(w.id, "FFC454", x + side * (dx / 2 - 4), 2, z + 2.98, 2.7, 0.48, 0.1)
		end
		scaledBox(w.id, "EEAA60", x, 5, z, 2.8, 2.2, 2.6)
		scaledBox(w.id, "FFF0BD", x, 6.15, z, 0.65, 0.1, 2.6)
		continue
	end
	if w.kind == "hedge" then
		box(w.id, "3F6772", x, 1.4, z, dx, 2.8, dz)
		box(w.id, "FFF1CE", x, 2.8, z, dx, 0.6, dz)
		for j = -3, 3 do
			for _, k in { -1, 1 } do
				box(
					w.id,
					(j + k) % 3 == 0 and "93CE44" or "5EAD54",
					x + 2.39 * j,
					3.95,
					z + 1.1 * k,
					2.65,
					1.9 + 0.4 * math.sin(j * k),
					2.71,
					0.19 * k
				)
			end
		end
		continue
	end
	local edge = w.kind == "edge"
	local band = if edge then "5E7185" elseif w.kind == "tall" then amber elseif w.kind == "low" then cyan else "A1B6C6"
	local col = if edge then "395774" elseif w.kind == "tall" then "865148" else "34637A"
	local cap = if edge then "82909B" elseif w.kind == "tall" then "FF9939" else "39C5C4"
	box(w.id, ink, x, 0.18, z, dx, 0.36, dz)
	box(w.id, col, x, h / 2 - 0.19, z, dx - 0.03, h - 1.10, dz - 0.03)
	box(w.id, band, x, h - 0.57, z, dx, 0.34, dz)
	box(w.id, cap, x, h - 0.20, z, dx - 0.015, 0.40, dz - 0.015)
	if w.kind == "low" then
		box(w.id, "143A50", x, h - 1.35, z + dz / 2, dx * 0.73, 0.82, 0.11)
		for _, sign in { -1, 1 } do
			box(w.id, "FFC942", x + sign * dx * 0.22, h - 1.35, z + dz / 2 + 0.07, dx * 0.16, 0.33, 0.09)
		end
	end
	if not edge then
		for _, side in { -1, 1 } do
			local along = dx > dz
			local px = x + (along and side * (dx * 0.5 - 0.57) or 0)
			local pz = z + (along and 0 or side * (dz * 0.5 - 0.57))
			box(w.id, band, px, h + 0.025, pz, along and 0.46 or dx - 0.52, 0.05, along and dz - 0.52 or 0.46)
		end
	end
end
