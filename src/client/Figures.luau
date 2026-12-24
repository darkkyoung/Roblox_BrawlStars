local C = require(game.ReplicatedStorage.Rush.Catalog)
local S = require(script.Parent.Shapes)
local cf, rot = CFrame.new, CFrame.Angles
local box, ball, axis, disc = S.box, S.ball, S.axis, S.disc
local dark, white, brass = "19324D", "FFF4DE", "FFBA28"
local Figures = {}
local function eye(m, x, y, z)
	ball(m, x, y, z, 0.15, 0.41, 0.13, dark)
	ball(m, x + 0.02, y + 0.09, z - 0.04, 0.07, 0.09, 0.05, white)
end
local function lens(m, x, y, z, r)
	axis(m, x, y, z, r, 0.3, dark, true)
	axis(m, x, y, z - 0.16, r * 0.78, 0.1, "76E8F2", true)
	ball(m, x - 0.08, y + 0.09, z - 0.22, 0.17, 0.15, 0.08, white)
end
function Figures.make(parent, k, skin)
	local cfg = C.heroes[k]
	local color = skin and skin > 1 and C.paints[skin][2] or cfg.color
	local m = S.model(parent, cfg.name)
	local rig = { m = m, feet = {}, hero = k }
	local head = 3.25
	local suit = if k == 3 then "45306F" elseif k == 5 then "14639B" else dark
	for i, side in { -1, 1 } do
		local foot = S.model(m, "Boot")
		local fx = side * 0.55
		ball(foot, fx, 0.48, 0, 0.94, 0.77, 1.18, suit)
		box(foot, fx, 0.32, -0.1, 0.81, 0.24, 1.05, dark)
		disc(foot, fx, 0.78, 0, 0.38, 0.33, color)
		if k == 3 then
			for _, z in { -0.35, 0.35 } do
				axis(foot, fx, 0.2, z, 0.22, 0.83, brass)
			end
		end
		rig.feet[i] = foot
	end
	ball(m, 0, 1.62, 0, 2.12, 2.03, 1.86, color)
	disc(m, 0, 1.24, 0, 1.01, 0.31, suit)
	box(m, 0, 1.26, -0.99, 0.56, 0.34, 0.1, brass)
	disc(m, 0, 2.29, 0, 1.02, 0.32, if k == 1 or k == 4 then "FF6040" else white)
	box(m, 0, 1.68, 0.97, 1.49, 1.31, 0.7, suit)
	S.parcel(m, 0, 1.75, 1.34, 0.88, brass, white)
	-- Keep the face readable at the steep overhead angle without changing the collider.
	local body = m
	local face = S.model(body, "Head")
	rig.head = face
	m = face
	if k == 1 or k == 4 then
		ball(m, 0, head, 0, 2.96, 2.65, 2.76, color)
		ball(m, 0, head - 0.1, -0.775, 2.47, 2, 1.48, white)
		ball(m, 0, head - 0.12, -0.99, 2.05, 1.58, 1.2, "FFCE93")
		eye(m, -0.36, head - 0.07, -1.54)
		eye(m, 0.36, head - 0.07, -1.54)
		if k == 1 then
			ball(m, 0, head + 0.12, 0, 0.58, 2.56, 2.88, white)
			for _, side in { -1, 1 } do
				axis(m, 1.41 * side, head - 0.04, 0, 0.5, 0.35, brass)
				local x = side * 0.43
				axis(m, x, 3.15, 1.61, 0.53, 0.26, brass, true)
				axis(m, x, 3.15, 1.62, 0.266, 0.29, "B45B27", true)
			end
			box(m, 0, 2.64, 1.61, 0.24, 0.92, 0.23, brass)
		else
			for _, side in { -1, 1 } do
				local ear = ball(m, side * 0.72, 4.51, 0.1, 0.87, 2.32, 0.68, white)
				ear.CFrame *= rot(0, 0, -side * 0.29)
				local inner = ball(m, side * 0.72, 4.59, -0.22, 0.46, 1.63, 0.19, color)
				inner.CFrame *= rot(0, 0, -side * 0.29)
			end
			box(m, 0, 4.01, -1.15, 0.76, 0.25, 0.18, "E55261")
			box(m, 0, 4.01, -1.15, 0.25, 0.76, 0.18, "E55261")
		end
	elseif k == 2 then
		ball(m, 0, 2.32, 0, 3.75, 3.58, 3.18, color)
		ball(m, 0, 2.87, -1.13, 2.64, 1.45, 1.04, dark)
		for _, x in { -0.52, 0.52 } do
			ball(m, x, 2.87, -1.61, 0.26, 0.55, 0.17, "BCFFDD", nil, true)
		end
		disc(m, 0, 4.2, 0, 0.13, 0.74, dark)
		ball(m, 0, 4.68, 0, 0.72, 0.72, 0.72, brass)
		for _, x in { -0.32, 0, 0.32 } do
			ball(m, x, 1.87, -1.52, 0.62, 0.56, 0.23, white)
		end
	elseif k == 3 then
		ball(m, 0, head - 0.2, -0.22, 2.49, 2.02, 2.24, "A85E43")
		ball(m, 0, head + 0.51, 0, 3.02, 2.34, 2.71, color)
		ball(m, 0, head + 0.18, -1.08, 2.7, 0.4, 1.55, suit)
		for _, x in { -0.45, 0.45 } do
			eye(m, x, head - 0.18, -1.27)
			ball(m, x * 0.7, 4.52, -0.69, 0.84, 0.58, 0.79, white)
		end
		for _, side in { -1, 1 } do
			axis(m, 1.28 * side, head, 0, 0.63, 0.5, suit)
			axis(m, 1.5 * side, head, 0, 0.4, 0.15, "FD8DD9")
		end
		box(m, 0, 1.92, 1.31, 2.2, 0.21, 2.05, color, rot(0.35, 0, 0))
	elseif k == 5 then
		ball(m, 0, 2.72, 0, 3.45, 3.65, 3.24, color)
		for i = 0, 5 do
			local t = i * math.pi / 3
			ball(body, 1.34 * math.sin(t), 1, 1.34 * math.cos(t), 0.92, 1.17, 1.03, color)
		end
		for _, x in { -0.58, 0.58 } do
			lens(m, x, 3.25, -1.42, 0.58)
		end
		axis(m, 0, 2.24, -1.5, 0.34, 0.4, suit, true)
		disc(m, 0, 4.48, 0, 0.81, 0.27, brass)
	else
		ball(m, 0, head, 0, 3.16, 2.76, 2.97, color)
		ball(m, 0, head - 0.27, -1.02, 2.78, 1.5, 1.31, dark)
		for _, side in { -1, 1 } do
			ball(m, side * 0.56, head - 0.23, -1.6, 0.23, 0.42, 0.14, white, nil, true)
			box(m, side * 0.75, 4.6, 0, 0.14, 1.37, 0.16, dark, rot(0, 0, -side * 0.27))
			ball(m, side * 0.98, 5.23, 0, 0.47, 0.47, 0.47, dark)
			ball(m, side * 0.8, 2.59, 1.18, 1.3, 1.83, 0.83, "34485D")
		end
		box(m, 0, 4.47, 0.05, 0.26, 0.28, 1.36, dark)
	end
	m = body
	local hands = S.model(m, "Arms")
	rig.hands = hands
	for _, side in { -1, 1 } do
		local x = side * (k == 2 and 1.81 or 1.08)
		ball(hands, x, 1.94, -0.4, 1.07, 1.05, 1.51, color)
		if k == 2 then
			ball(hands, x, 1.97, -1.1, 1.47, 1.48, 1.48, color)
			axis(hands, x, 1.97, -1.39, 0.62, 0.25, dark, true)
		else
			ball(hands, x, 1.86, -1.05, 0.86, 0.84, 0.98, white)
		end
	end
	if k ~= 2 then
		local length = k == 6 and 3.12 or k == 3 and 1.55 or 2.27
		local r = k == 5 and 0.68 or k == 6 and 0.37 or 0.55
		axis(hands, 0.88, 1.99, -1.47, r + 0.1, 1.08, dark, true)
		axis(hands, 0.88, 2, -1.1 - length / 2, r, length, color, true)
		axis(hands, 0.88, 2, -1.1 - length, r + 0.09, 0.39, brass, true)
		axis(hands, 0.88, 2, -1.31 - length, r * 0.78, 0.09, "AEFCFF", true, true)
		if k == 6 then
			lens(hands, 0.88, 2.56, -2.04, 0.32)
		end
	end
	return rig
end
function Figures.pose(r, root, time: number, gait: number, kick: number, view: number?)
	local walk = math.sin(time * 13) * gait
	local base = root * cf(0, math.abs(walk) * 0.15, 0)
	r.m:PivotTo(base)
	if r.lastView ~= view then
		local height = if r.hero == 2 or r.hero == 5 then 2.6 else 3.25
		local look = if view == 1 then 0.78 elseif view == 2 then 0.30 else 0
		r.head:PivotTo(base * cf(0, height, 0) * rot(look, 0, 0) * cf(0, -height, 0))
		r.lastView = view
	end
	r.hands:PivotTo(root * cf(0, 0.06 + math.abs(walk) * 0.12, kick * 0.28) * rot(kick * 0.125, 0, 0))
	for i, boot in r.feet do
		local f = i == 1 and walk or -walk
		boot:PivotTo(root * cf(0, math.max(0, f) * 0.32, f * 0.55))
	end
end
function Figures.truck(parent)
	local m = S.model(parent, "Express")
	S.round(m, 0, 1.12, 0, 7.5, 1.34, 4.35, 0.68, "277FCF")
	box(m, 2.23, 2.39, 0, 2.75, 1.85, 4.14, "FBAE27")
	box(m, 2.73, 2.8, 0, 1.91, 0.94, 4.22, "165174")
	box(m, 2.26, 3.4, 0, 2.95, 0.28, 4.35, white)
	for _, x in { -2.36, 2.36 } do
		for _, s in { -1, 1 } do
			axis(m, x, 0.87, s * 2.1, 0.86, 0.6, dark, true)
			axis(m, x, 0.87, s * 2.43, 0.41, 0.1, white, true)
		end
	end
	for _, z in { -1, 1 } do
		S.parcel(m, -1.3, 2.7, z, 1.89, "EE9432")
	end
	return m
end
function Figures.loader(parent)
	local m = S.model(parent, "Loader 01")
	for _, side in { -1, 1 } do
		for _, front in { -1, 1 } do
			box(m, side * 4, 1.58, front * 3.18, 3, 2.32, 3.7, dark)
			box(m, side * 4, 2.68, front * 3.18, 3.48, 1.26, 4, brass)
			for i = -1, 1 do
				axis(m, side * 5.6, 1.08, front * 3.26 + i, 0.51, 0.27, "526179")
			end
			box(m, side * 4, 1.61, front * 5.09, 2, 0.37, 0.14, "FD5847")
		end
	end
	S.round(m, 0, 3.69, 0, 10, 3.6, 9.5, 1.5, "334866")
	S.round(m, 0, 5.87, 0, 10.8, 2.1, 9.65, 1.19, brass)
	box(m, 0, 5.5, 4.79, 7.86, 3.19, 1.12, brass)
	box(m, 0, 5.5, 5.38, 6.99, 2.59, 0.33, dark)
	for _, s in { -1, 1 } do
		box(m, s * 1.63, 5.58, 5.62, 1.75, 0.46, 0.25, "FF4939", rot(0, 0, s * 0.4), nil, true)
	end
	box(m, 0, 7.2, 0.1, 7.76, 0.66, 6.28, dark)
	for i = 1, 3 do
		box(m, 2.22 * (i - 2), 7.7, 0, 1.72, 0.73, 4.69, i == 2 and "72CFBE" or "F67352")
	end
	box(m, -4, 8.98, -1, 1.75, 5.01, 2.22, brass)
	box(m, -7.5, 11.4, 0.2, 9, 1.65, 2.25, brass, rot(0, 0.25, -0.08))
	axis(m, -11.68, 11.79, 1.34, 1.19, 2.35, dark, true)
	box(m, -11.68, 9.64, 1.34, 0.23, 4.34, 0.23, dark)
	S.parcel(m, -11.68, 6.85, 1.34, 3.19, "ED8140")
	return m
end
return Figures
