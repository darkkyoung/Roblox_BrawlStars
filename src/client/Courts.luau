local C = require(game.ReplicatedStorage.Rush.Catalog)
local S = require(script.Parent.Shapes)
local box, ball, disc, round, beam = S.box, S.ball, S.disc, S.round, S.beam
local rot = CFrame.Angles
local pi = math.pi
local D = {}
local ink, water, teal, gold, pearl = "253C59", "58C7E9", "29A9A9", "FFBB3F", "FFF4DD"
local function leaf(m, x, y, z, r, seed)
	local c = ({ "5EB454", "85C948", "55AF73", "ACD943", "4F9B55" })[(seed % 5) + 1]
	ball(m, x, y, z, r * 2, r * 1.76, r * 2, c)
	if seed % 3 == 1 then
		for j = 1, 4 do
			ball(
				m,
				x + 0.32 * math.sin(j * pi / 2),
				y + r * 0.8,
				z + 0.32 * math.cos(j * pi / 2),
				0.6,
				0.43,
				0.6,
				pearl
			)
		end
		ball(m, x, y + r * 0.93, z, 0.38, 0.41, 0.38, gold)
	end
end
local function factory(m, x, z, i)
	local c = ({ teal, "FA8652", "6DC4B1", "6989AD" })[1 + i % 4]
	local h = 6 + (i * 7) % 5
	box(m, x, h / 2 - 1, z, 16, h + 1, 14, "F1D2A0")
	box(m, x, h, z, 17, 1.4, 15, c)
	box(m, x, h + 0.83, z, 13, 0.42, 11, c)
	local side = math.sign(z)
	for k = -1, 1 do
		box(m, x + k * 4.3, h * 0.56, z - side * 7, 3.5, 2.6, 0.2, "427195")
		box(m, x + k * 4.3, h * 0.56 + 0.25, z - side * 7.19, 3.3, 1.6, 0.2, "87DDE4")
	end
	box(m, x + 3, h + 1.88, z, 4, 2, 3, "F7EBD6")
	for a = 1, 4 do
		box(m, x + 1.9 + a * 0.45, h + 2.91, z, 0.25, 0.1, 2, ink)
	end
	if i % 2 == 0 then
		disc(m, x - 3, h + 2.43, z, 0.21, 3, ink)
		local p = disc(m, x - 3, h + 4.16, z, 2.2, 0.58, pearl)
		p.CFrame *= rot(0, 0, 0.67)
		ball(m, x - 3, h + 5.43, z, 0.62, 0.62, 0.62, gold)
	end
end
local function surroundings(m, f)
	box(m, 0, -7, 0, 1100, 1, 1100, water)
	for i = 1, 28 do
		local t = 2 * pi * i / 28
		local r = 104 + 18 * math.sin(5 * t)
		local h = 11 + 7 * math.cos(3 * t)
		disc(m, r * math.cos(t), h / 2 - 8, r * math.sin(t), 13, h, "80BFD4")
		ball(m, r * math.cos(t), h - 8, r * math.sin(t), 27, 8, 27, "8BD2A8")
	end
	for i = 1, 14 do
		local t = 2 * pi * i / 14
		for j = -1, 1 do
			ball(
				m,
				math.cos(t) * 175 + j * 11,
				27 + (i % 4) * 6 - math.abs(j) * 3,
				math.sin(t) * 175,
				24,
				12,
				19,
				"F4FDFF",
				0
			)
		end
	end
	if f.island then
		for i = 1, 12 do
			local t = i * pi / 6
			local x, z = math.cos(t) * 65, math.sin(t) * 65
			disc(m, x, -4, z, 5.3, 7.4, "4EACC6")
			disc(m, x, -0.15, z, 5, 0.65, "FFEAC7")
			leaf(m, x, 1.35, z, 2.75, i)
		end
		return
	end
	for _, side in { -1, 1 } do
		local z = side * (f.h + 12)
		for i = -2, 2 do
			if i % 2 == 0 then
				factory(m, i * 21, z, i + 5 + side)
			else
				disc(m, i * 21, 2, z, 1.08, 8, "986745")
				for j = 1, 4 do
					leaf(m, i * 21 + 3 * math.cos(j * 1.57), 7, z + 3 * math.sin(j * 1.57), 4, j)
				end
				leaf(m, i * 21, 11, z, 3.5, 4)
			end
		end
		for j = -2, 2 do
			local x, z2 = side * (f.w + 11), j * 13
			disc(m, x, -3, z2, 8, 7, "4CAEB3")
			if j ~= 0 then
				leaf(m, x, 3, z2, 4.3, j + 6)
				leaf(m, x + 3, 3, z2 + 4, 3.2, j + 7)
			end
		end
	end
	if f.id == "beacon" or f.id == "push" then
		for _, side in { -1, 1 } do
			local x, z = side * (f.w + 9), -10
			disc(m, x, 9, z, 0.8, 18, pearl)
			for i = 0, 2 do
				local a = i * 2 * pi / 3 + 0.2
				box(m, x, 18 + math.cos(a) * 4, z + math.sin(a) * 4, 0.74, 7.9, 1.2, pearl, rot(a, 0, 0))
			end
			ball(m, x, 18, z, 2.8, 2.8, 2.8, gold)
		end
	end
end
local function boundary(m, f)
	local w, h = f.w, f.h
	for _, n in { -1, 1 } do
		local z = n * (h + 1.5)
		box(m, 0, 1.6, z, 2 * w + 5, 3.2, 3, "B18465")
		box(m, 0, 3.31, z, 2 * w + 5, 0.57, 3.2, teal)
		for i = -5, 5 do
			local x = i * w / 5
			box(m, x, 2.1, z, 1.25, 4.2, 3.45, i % 2 == 0 and teal or gold)
			box(m, x, 4.3, z, 1.7, 0.44, 3.56, i % 2 == 0 and pearl or gold)
			if i % 2 == 0 then
				leaf(m, x, 2, z + 4 * n, 2.6, i + 9)
			end
		end
		local x = n * (w + 1.5)
		local c = C.teamColors[n < 0 and 1 or 2]
		for _, sign in { -1, 1 } do
			box(m, x, 1.68, sign * (h + 10) * 0.5, 3, 3.4, h - 10, c)
			box(m, x, 3.5, sign * (h + 10) * 0.5, 3.2, 0.52, h - 10, pearl)
			box(m, x, 2.2, sign * 11, 3.38, 4.4, 2, gold)
		end
		if f.id ~= "ball" then
			box(m, x, 1, 0, 3, 2.03, 20, c)
			box(m, x, 2.15, 0, 3.15, 0.41, 20, pearl)
		end
	end
end
local function makeBlock(m, b, i)
	local x, z, w, d = b.x, b.z, b.w, b.h
	local k = b.kind
	if k == "crate" then
		S.parcel(m, x, 1.92, z, math.min(w, d, 4.55), "F39E36", "FFDA89")
		box(m, x + 0.9, 3.98, z + 0.9, 0.98, 0.1, 0.72, pearl, rot(0, 0.12, 0))
	elseif k == "spool" or k == "dome" then
		disc(m, x, 1, z, 6.25, 2, ink)
		disc(m, x, 2.31, z, 6.18, 0.73, teal)
		disc(m, x, 3.8, z, 5.42, 2.6, "DF6541")
		for j = 1, 3 do
			disc(m, x, 2.47 + j * 0.69, z, 5.5, 0.19, "FF9367")
		end
		disc(m, x, 5.34, z, 6.19, 0.56, gold)
		disc(m, x, 5.7, z, 4.7, 0.3, pearl)
		disc(m, x, 5.9, z, 2.43, 0.31, ink)
		if k == "dome" then
			ball(m, x, 5.82, z, 11, 8, 11, "82EAFF", 0.52)
			disc(m, x, 6.4, z, 1.34, 2, gold)
		end
	elseif k == "press" or k == "hub" then
		round(m, x, 2, z, w, 4, d, 1.29, teal)
		round(m, x, 4.39, z, w + 0.16, 0.85, d + 0.22, 1.1, k == "hub" and "F67451" or gold)
		box(m, x, 4.88, z, 3, 0.17, 3, pearl, rot(0, 0.785, 0))
		box(m, x, 5, z, 1.9, 0.16, 1.9, k == "hub" and "D94A37" or teal, rot(0, 0.785, 0))
		for _, v in { -1, 1 } do
			box(m, x, 1.72, z + v * d / 2, 4.24, 3.4, 0.36, ink)
		end
	elseif k == "roof" then
		factory(m, x, z, i)
	else
		local green = k == "garden"
		local band = if b.x > 0 then "DC624A" else "2B999E"
		round(m, x, 1.54, z, w, 3.08, d, 1.04, green and "CC966A" or band)
		round(m, x, 2.42, z, w + 0.05, 2.35, d + 0.05, 1.06, "F2D5A9")
		round(m, x, 3.67, z, w + 0.1, 0.39, d + 0.1, 1.1, pearl)
		if green then
			local n = math.ceil(math.max(w, d) / 2.42)
			for j = 1, n do
				local f = (j - 0.5) / n - 0.5
				leaf(m, x + (w >= d and f * w or 0), 4.03, z + (w < d and f * d or 0), 1.52 + (j % 2) * 0.31, i + j)
			end
		else
			box(m, x, 3.9, z, w >= d and 1.43 or w * 0.92, 0.1, w < d and 1.43 or d * 0.92, gold)
		end
	end
end
local function route(m, f)
	local p = f.route
	for i = 2, #p do
		local a, b = p[i - 1], p[i]
		beam(m, a.x, a.z, b.x, b.z, 0.06, 14, 0.05, "95A7B8")
		disc(m, a.x, 0.07, a.z, 7, 0.05, "95A7B8")
		for j = 0, 3 do
			local dx, dz = (b.x - a.x) / 4, (b.z - a.z) / 4
			beam(
				m,
				a.x + dx * j,
				a.z + dz * j,
				a.x + dx * (j + 0.55),
				a.z + dz * (j + 0.55),
				0.115,
				0.34,
				0.04,
				pearl
			)
		end
	end
	for _, k in { 1, 2, 5, 6 } do
		local a = p[k]
		local c = k <= 2 and C.teamColors[1] or C.teamColors[2]
		disc(m, a.x, 0.135, a.z, 3, 0.07, c)
		S.ring(m, a.x, 0.22, a.z, 2.61, 0.21, pearl, 16)
		if k == 1 or k == 6 then
			for _, side in { -1, 1 } do
				box(m, a.x, 5, a.z + side * 7, 1.6, 10, 1.64, gold)
			end
			for i = -5, 5 do
				box(m, a.x, 10, a.z + i * 1.3, 1.08, 1.65, 1.3, i % 2 == 0 and c or pearl)
			end
		end
	end
end
local function pitch(m, f)
	S.ring(m, 0, 0.075, 0, 10, 0.37, pearl, 40)
	disc(m, 0, 0.08, 0, 0.69, 0.05, pearl)
	box(m, 0, 0.055, 0, 0.31, 0.05, 59, pearl)
	for _, s in { -1, 1 } do
		box(m, 0, 0.061, 29 * s, 106, 0.045, 0.28, pearl)
		local x = (f.w + 1) * s
		local c = C.teamColors[s < 0 and 1 or 2]
		for j = -5, 5 do
			box(m, x, 2.5, j * 2, 0.13, 5, 0.13, pearl)
		end
		for j = 1, 5 do
			box(m, x, 1.08 * j, 0, 0.13, 0.11, 20, pearl)
		end
		for _, d in { -1, 1 } do
			box(m, x, 3, d * 9.72, 1, 6, 1, c)
			box(m, 46 * s, 0.067, d * 12, 14, 0.04, 0.35, pearl)
		end
		box(m, 39 * s, 0.068, 0, 0.31, 0.04, 24, pearl)
		box(m, x, 6, 0, 1.2, 0.97, 20, c)
		box(m, (f.w - 1.1) * s, 0.074, 0, 2, 0.08, 19, c)
	end
	for _, p in f.pads do
		round(m, p.x, 0.18, p.z, 8, 0.32, 6, 0.85, "F88035")
		for j = -1, 1 do
			S.arrows(m, p.x + j * 2, p.z, -math.sign(p.x), pearl, 0.38)
		end
	end
end
local function docks(m, f)
	for team, p in f.docks do
		local c = C.teamColors[team]
		local sign = math.sign(p.x)
		round(m, p.x, 0.105, p.z, 12.8, 0.17, 15, 2.5, c)
		round(m, p.x, 0.206, p.z, 11.3, 0.06, 13.5, 2, pearl)
		round(m, p.x, 0.256, p.z, 10.66, 0.055, 12.81, 1.85, c)
		S.arrows(m, p.x - sign * 9, 0, sign, pearl, 0.11)
		if f.id == "raid" then
			local x = p.x + sign * 13
			round(m, x, 3.77, 0, 6, 7.36, 17, 1.55, c)
			box(m, x, 8, 0, 6.6, 1.21, 14, ink)
			box(m, x - sign * 3.16, 3.43, 0, 0.53, 6.8, 9.6, "263F58")
			for j = -2, 2 do
				box(m, x - sign * 3.43, 3.43, j * 1.75, 0.34, 5.8, 0.34, c)
			end
		elseif f.id == "relay" then
			S.flag(m, p.x + sign * 3, -5, c)
		end
		box(m, p.x, 0.31, 0, 4, 0.07, 4, pearl, rot(0, 0.785, 0))
		box(m, p.x, 0.37, 0, 2.54, 0.06, 2.54, c, rot(0, 0.785, 0))
	end
end
function D.build(parent, f)
	local stage = S.model(parent, "Court_" .. f.id)
	local m = S.model(stage, "Architecture")
	local blocks = {}
	local w, h = f.w, f.h
	surroundings(m, f)
	if f.island then
		disc(m, 0, -2.58, 0, w + 1.7, 4.8, ink)
		disc(m, 0, -0.39, 0, w + 1, 0.48, gold)
		disc(m, 0, -0.18, 0, w, 0.36, "DAC1AB")
		S.ring(m, 0, 0.075, 0, w - 0.64, 0.42, pearl, 88)
		S.ring(m, 0, 0.078, 0, 12, 1.69, gold, 36)
		if f.id == "duo" then
			for j = 0, 1 do
				box(m, 0, 0.034, 0, 6, 0.06, 2 * w, "547D92", rot(0, j * pi / 2, 0))
				for i = -9, 9 do
					box(m, j * 5 * i, 0.08, (1 - j) * 5 * i, 0.3, 0.06, 2.41, pearl, rot(0, j * pi / 2, 0))
				end
			end
		end
	else
		local grass = f.id == "ball"
		local floors = {
			relay = "AE9FA8",
			zone = "B4AAAB",
			ball = "4EAC75",
			push = "B4ABC3",
			clash = "D6B696",
			squad = "988FA0",
			raid = "B99D8C",
			beacon = "A3BFC6",
			flag = "B5BDC6",
			boss = "858FA7",
		}
		local color = floors[f.id]
		box(m, 0, -3.12, 0, w * 2 + 6, 5.99, h * 2 + 6, teal)
		box(m, 0, -0.32, 0, w * 2, 0.64, h * 2, color)
		if grass then
			for j = -4, 4, 2 do
				box(m, 10.8 * j, 0.004, 0, 10.8, 0.01, 2 * h, "61B67A")
			end
		else
			for x = -w + 5, w, 5 do
				box(m, x, 0.012, 0, 0.092, 0.018, h * 2, "51435D", nil, 0.73)
			end
			for z = -h + 5, h, 5 do
				box(m, 0, 0.013, z, w * 2, 0.018, 0.092, "51435D", nil, 0.73)
			end
		end
		boundary(m, f)
	end
	if f.id == "ball" then
		pitch(m, f)
	elseif f.id == "push" then
		route(m, f)
	elseif f.id == "relay" then
		round(m, 0, 0.15, 0, 35, 0.28, 22, 8, ink)
		round(m, 0, 0.319, 0, 34, 0.13, 21, 8, "52687A")
		round(m, 0, 0.427, 0, 23, 0.16, 10, 4, gold)
		for _, v in { -1, 1 } do
			for j = -2, 2 do
				S.arrows(m, j * 5, v * 7.7, v, gold, 0.46)
			end
		end
	elseif f.id == "zone" then
		for i = -1, 1 do
			S.arrows(m, 2.6 * i, 0, 1, pearl)
		end
	elseif f.id == "boss" then
		for _, v in { -1, 1 } do
			box(m, v * 33, 0.057, 0, 0.28, 0.05, 62, "FFD05C")
			for j = -4, 4 do
				box(m, v * 35.4, 0.06, j * 6, 0.9, 0.06, 4, "F6E8C6", rot(0, -0.48, 0))
			end
		end
		S.ring(m, 0, 0.055, 0, 19, 0.3, pearl, 36)
	elseif f.id == "squad" or f.id == "clash" then
		for _, side in { -1, 1 } do
			for j = -1, 1 do
				S.arrows(m, side * (f.w - 8), j * 14, -side, pearl)
			end
			S.flag(m, side * (f.w - 2), -23, C.teamColors[side < 0 and 1 or 2])
		end
	end
	if f.docks then
		docks(m, f)
	end
	for i, b in f.blocks do
		local model = S.model(stage, "Cover")
		makeBlock(model, b, i)
		blocks[i] = {
			bounds = { blocks = { b } },
			top = b.kind == "roof" and 16 or b.kind == "dome" and 10 or 6,
			parts = model:GetChildren(),
		}
	end
	for _, a in f.shrubs do
		for i = 1, 6 do
			local t = i * pi / 3
			leaf(m, a.x + math.cos(t) * a.r * 0.6, 0.79, a.z + math.sin(t) * a.r * 0.6, a.r * 0.44, i)
		end
	end
	-- Cache simple footprints for the tall scenery near the chase camera.
	-- Flattened floor markings, clouds and distant islands are never in the way.
	for _, p in m:GetChildren() do
		if p.ClassName ~= "Part" then
			continue
		end
		local x, y, z = p.Position.X, p.Position.Y, p.Position.Z
		if y < 0.8 or math.abs(x) > w + 22 or math.abs(z) > h + 22 then
			continue
		end
		local size = p.Size
		local cyl = p.Shape == Enum.PartType.Cylinder
		local b = { x = x, z = z, w = cyl and size.Y or size.X, h = size.Z }
		local top = y + (cyl and size.X or size.Y) * 0.5
		table.insert(blocks, { bounds = { blocks = { b } }, top = top, parts = { p } })
	end
	return stage, blocks
end
function D.podium(parent)
	local m = S.model(parent, "Dispatch")
	disc(m, 0, 0.22, 0, 5.86, 0.58, ink)
	disc(m, 0, 0.53, 0, 5.57, 0.22, "1ECDD2")
	disc(m, 0, 0.81, 0, 5.38, 0.41, pearl)
	disc(m, 0, 1.04, 0, 4.9, 0.07, "A7D5D9")
	S.ring(m, 0, 1.105, 0, 4.52, 0.12, pearl, 44)
	for i = 1, 8 do
		local t = pi / 4 * i
		box(m, 5.65 * math.sin(t), 0.37, 5.65 * math.cos(t), 1.08, 0.5, 0.61, gold, rot(0, t, 0))
	end
	return m
end
return D
