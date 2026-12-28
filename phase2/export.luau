-- Produce only static test geometry. Each wall is a separate visibility group.
local L = require("./src/Layout")
local function box(group, c, x, y, z, w, h, d, angle)
	print(group, c, x, y, z, w, h, d, angle or 0)
end
local function flat(c, x, z, w, d, angle)
	box("Floor", c, x, 0.018, z, w, 0.036, d, angle)
end
local ink = "263443"
local white = "ECF2F3"
local cyan = "42C9CC"
local amber = "FFB139"
local pale = "A1ADB8"
box("Floor", "394653", 0, -1.51, 0, 900, 1, 900)
box("Floor", "566371", 0, -0.52, 0, 96, 0.96, 78)
for i = -8, 7 do
	for j = -6, 5 do
		local col = if i == -1 or i == 0 then "8996A2" elseif (3 * i + j) % 5 == 0 then "96A2AB" else "939FA8"
		box("Floor", col, 6 * i + 3, -0.12, 6 * j + 3, 5.95, 0.24, 5.95)
	end
end
for _, s in { -1, 1 } do
	box("Floor", pale, 0, -0.12, s * 36.5, 92, 0.24, 1)
	flat(white, s * 44.6, 0, 0.15, 71)
	flat(white, 0, s * 35.5, 89.4, 0.15)
	flat(white, s * 2.57, -3, 0.11, 34)
	flat(cyan, s * 4.18, 4, 0.22, 16)
	flat(amber, s * 2.73, -13, 0.17, 10)
	for i = -5, 5 do
		flat(white, s * 44.1, i * 6, 0.87, 0.14)
	end
	for j = -6, 6 do
		flat(white, j * 6, s * 35, 0.14, 0.86)
	end
	-- Dashed edge around the side test areas.
	for i = -6, 6 do
		flat("C8D4DC", s * 10, i * 4, 0.11, 2)
	end
	for j = 0, 5 do
		flat(white, s * (14 + 5 * j), 27, 3, 0.14)
	end
	for j = 0, 2 do
		flat(white, s * 0.72, 17 - j * 2, 0.38, 1.97, s * 0.9)
		flat(amber, s * 0.72, -24 - j * 2, 0.38, 1.97, s * -0.9)
	end
	for j = -2, 2 do
		flat(s == 1 and amber or cyan, s * 24 + 1.15 * j, 30, 0.56, 2.6, -0.45)
	end
end
for i = -6, 3 do
	flat("CDD8DE", 0, i * 3, 0.14, 1.1)
end
for i = 1, 48 do
	local t = i * math.pi / 24
	flat(i % 12 < 3 and cyan or white, math.sin(t) * 4, 23 + math.cos(t) * 4, 0.51, 0.18, t)
end
for _, w in L.walls do
	local x, z, h, dx, dz = w.x, w.z, w.h, w.w, w.d
	local edge = w.kind == "edge"
	local band = if edge
		then "5E7185"
		elseif w.kind == "tall" then amber
		elseif w.kind == "low" then cyan
		else "A1B6C6"
	local col = if edge then "4D6172" elseif w.kind == "tall" then "475565" else "697B8D"
	local cap = if edge then "82909B" elseif w.kind == "tall" then "98A6B1" else "C5CFD6"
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
