local Windy = require(script.Parent:WaitForChild("Windy"))
local P = {}
local v, cf, rot = Vector3.new, CFrame.new, CFrame.Angles
local function model(parent, name)
	local o = Instance.new("Model")
	o.Name = name
	o.WorldPivot = cf()
	o.Parent = parent
	return o
end
local function part(parent, shape, c, x, y, z, w, h, d, angle)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Shape = shape
	p.Material = Enum.Material.SmoothPlastic
	p.Size = v(w, h, d)
	p.Color = Color3.fromHex(c)
	p.CFrame = cf(x, y, z) * (angle or cf())
	p.Parent = parent
	return p
end
local box, ball, cyl = Enum.PartType.Block, Enum.PartType.Ball, Enum.PartType.Cylinder
local dark = "182C40"
local orange = "FF8B29"
local white = "FFF6DF"
local function ring(parent, r, n, width, y, c)
	for i = 1, n do
		local t = i * 2 * math.pi / n
		local p = part(
			parent,
			box,
			c,
			math.sin(t) * r,
			y,
			math.cos(t) * r,
			2 * r * math.tan(math.pi / n) + 0.01,
			0.055,
			width,
			rot(0, t, 0)
		)
		p.CastShadow = false
	end
end
function P.create(enemy)
	local paint = enemy and "ED415F" or orange
	local parent = model(workspace, enemy and "PracticeBot" or "LocalTest")
	local body = model(parent, enemy and "Dummy" or "SightLine")
	local feet = {}
	local cap, visor, windy
	if not enemy then
		windy = Windy.create(parent)
	else
		local side = rot(0, 0, math.pi / 2)
		part(body, cyl, dark, 0, 1.28, 0, 0.63, 1.6, 1.6, side)
		part(body, cyl, paint, 0, 2, 0, 1.14, 1.85, 1.85, side)
		part(body, cyl, white, 0, 1.62, 0, 0.18, 1.88, 1.88, side)
		part(body, ball, paint, 0, 2.41, 0, 1.85, 0.83, 1.85)
		part(body, ball, dark, 0, 3.18, 0, 2.18, 1.95, 2.18)
		cap = part(body, ball, paint, 0, 3.52, 0.08, 2.22, 1.52, 2.17)
		visor = part(body, ball, enemy and "FFE7CA" or "83E8EA", 0, 3.36, -0.81, 1.64, 0.65, 0.68)
		part(body, box, white, 0, 4.25, -0.06, 0.28, 0.065, 0.59)
		for i, s in { -1, 1 } do
			part(body, ball, dark, s * 1.08, 2.02, -0.27, 0.65, 1.08, 0.76, rot(0.36, 0, 0))
			part(body, ball, white, s * 1.08, 1.8, -0.72, 0.7, 0.74, 0.79)
			feet[i] = model(parent, "Foot")
			part(feet[i], ball, dark, 0.48 * s, 0.50, -0.10, 0.77, 0.89, 1.12)
			part(feet[i], box, dark, 0.48 * s, 0.24, -0.10, 0.69, 0.30, 0.95)
		end
	end
	local base = model(parent, "Bearing")
	ring(base, 1.68, 32, 0.14, 0.09, dark)
	ring(base, 1.86, 32, 0.12, 0.095, enemy and paint or "45D6D9")
	for _, s in { -1, 1 } do
		part(base, box, paint, 0.37 * s, 0.14, -2.48, 0.31, 0.12, 1.18, rot(0, 0.80 * s, 0))
	end
	local rig = {
		body = body,
		windy = windy,
		feet = feet,
		base = base,
		cap = cap,
		visor = visor,
		paint = paint,
		enemy = enemy,
		root = parent,
	}
	local gun = part(body, cyl, dark, 0, 2, -1.15, 1.04, 0.62, 0.62, rot(0, math.pi / 2, 0))
	rig.gun = gun
	gun.CastShadow = false
	rig.lamp = part(body, ball, white, 0, 2, -1.67, 0.44, 0.44, 0.44)
	rig.lamp.Material = Enum.Material.Neon
	if not enemy then
		gun.Transparency = 1
		rig.lamp.Transparency = 1
		gun.Name = "BarrelGuide"
		rig.lamp.Name = "AimGuide"
		rig.lamp.CastShadow = false
	end
	if enemy then
		local tag = Instance.new("BillboardGui")
		tag.Size = UDim2.fromOffset(64, 7)
		tag.SizeOffset = Vector2.new(0, 3.5)
		tag.Adornee = cap
		tag.Parent = cap
		local back = Instance.new("Frame")
		back.BackgroundColor3 = Color3.fromHex(dark)
		back.Size = UDim2.fromScale(1, 1)
		back.BorderSizePixel = 0
		back.Parent = tag
		local hp = Instance.new("Frame")
		hp.BackgroundColor3 = Color3.fromHex("FF5170")
		hp.BorderSizePixel = 0
		hp.Parent = back
		rig.bar = hp
		local amount = Instance.new("TextLabel")
		amount.Size = UDim2.fromOffset(64, 22)
		amount.BackgroundTransparency = 1
		amount.TextColor3 = Color3.fromHex("FFF1B9")
		amount.TextStrokeTransparency = 0.18
		amount.Font = Enum.Font.GothamBold
		amount.TextSize = 19
		amount.Visible = false
		amount.Parent = back
		rig.amount = amount
		return rig
	end
	local cursor = model(parent, "Aim")
	ring(cursor, 0.65, 16, 0.18, 0.115, dark)
	ring(cursor, 0.65, 16, 0.105, 0.18, white)
	local dot = part(cursor, ball, white, 0, 0.15, 0, 0.39, 0.26, 0.39)
	local path = {}
	for i = 1, 12 do
		path[i] = part(parent, box, white, 0, -2, 0, 0.115, 0.065, 0.42)
		path[i].CastShadow = false
	end
	rig.cursor, rig.dot, rig.path = cursor, dot, path
	rig.bolts, rig.sparks = {}, {}
	return rig
end
function P.draw(p, a, x, z, blocked, bearing, elevation, dt)
	local stride = math.min(1, a.speed / 16) * math.sin(a.walk)
	local color = Color3.fromHex
	p.lamp.Color = color(a.wind > 0 and "FF4F14" or a.kick > 0 and white or p.paint)
	local facing = bearing or a.yaw
	local ground = cf(a.x, 0, a.z) * rot(0, -facing, 0)
	local root = if a.hp > 0 then ground else cf(0, -12, 0)
	p.base:PivotTo(root)
	if p.enemy then
		p.cap.Color = color(a.flash > 0 and white or a.wind > 0 and "FFCD27" or p.paint)
		p.visor.Color = color(a.wind > 0 and "FF4F14" or "FFE7CA")
		p.body:PivotTo(root * cf(0, 0.08 * math.abs(stride), a.kick * 2.25))
	else
		local angle = if a.mode == 3 then elevation else 0
		Windy.draw(p.windy, a, ground, angle, dt, facing)
		local pivot = root * cf(0, 2, 0) * rot(angle, 0, 0)
		p.gun.CFrame = pivot * cf(0, 0, -1.15 + a.kick * 0.72) * rot(0, math.pi / 2, 0)
		p.lamp.CFrame = pivot * cf(0, 0, -1.67)
	end
	for i, leg in p.feet do
		local vstep = stride * (i == 1 and 1 or -1)
		leg:PivotTo(root * cf(0, 0.28 * math.max(0, vstep), 0.43 * vstep))
	end
	if p.enemy then
		p.bar.Size = UDim2.fromScale(a.hp / a.maxHp, 1)
		p.amount.Visible = a.popup > 0 and a.hp > 0
		if p.amount.Visible then
			p.amount.Text = "−" .. a.damage
			p.amount.Position = UDim2.fromOffset(0, -39 + 42 * a.popup)
		end
		return
	end
	if a.hp <= 0 or a.mode == 3 then
		x, z = a.x, a.z
	end
	local d = math.sqrt((x - a.x) ^ 2 + (z - a.z) ^ 2)
	p.cursor:PivotTo(d > 1.3 and cf(x, 0, z) or cf(0, -8, 0))
	if p.blocked ~= blocked then
		local tint = color(blocked == "hit" and "41FFBD" or blocked == "wall" and "FF8549" or "F5FFFF")
		p.dot.Color = tint
		for _, link in p.path do
			link.Color = tint
		end
		p.blocked = blocked
	end
	for i, b in p.path do
		local t = 2.7 + i * math.max(0.95, (d - 3) / 13)
		b.CFrame = t < d - 0.9 and root * cf(0, 0.134, -t) or cf(0, -8, 0)
	end
end
-- Pool small, local effects. No instances are allocated per simulation tick.
local function glow(rig)
	local b = part(rig.root, ball, white, 0, -10, 0, 1, 1, 1)
	b.CastShadow = false
	b.Material = Enum.Material.Neon
	return b
end
function P.flush(rig)
	for _, b in rig.bolts do
		b.Transparency = 1
	end
	for _, fx in rig.sparks do
		fx.life = 0
		fx.part.Transparency = 1
	end
end
function P.effects(rig, s, dt)
	for i, q in s.shots do
		local b = rig.bolts[i] or glow(rig)
		rig.bolts[i] = b
		b.Transparency = 0
		b.Color = Color3.fromHex(q.enemy and "FF344E" or q.big and "FFB521" or "22E6FF")
		b.Size = v(q.r * 2, q.r * 2, q.r * 2)
		b.CFrame = cf(q.x, q.y, q.z)
	end
	for i = #s.shots + 1, #rig.bolts do
		rig.bolts[i].Transparency = 1
	end
	for _, e in s.events do
		local fx
		for _, row in rig.sparks do
			if row.life <= 0 then
				fx = row
				break
			end
		end
		if not fx then
			fx = { part = glow(rig) }
			table.insert(rig.sparks, fx)
		end
		fx.span = e.kind == "ko" and 0.42 or e.kind == "muzzle" and 0.09 or 0.17
		fx.life = fx.span
		fx.max = e.kind == "ko" and 6 or e.kind == "hit" and 2.25 or 1.1
		fx.part.CFrame = cf(e.x, e.y, e.z)
		fx.part.Color =
			Color3.fromHex(e.kind == "wall" and white or e.enemy and "FF4861" or e.big and "FFD040" or "59F7ED")
	end
	table.clear(s.events)
	for _, fx in rig.sparks do
		if fx.life <= 0 then
			continue
		end
		local u = 1 - fx.life / fx.span
		local r = fx.max * (0.38 + 0.62 * u)
		fx.part.Size = v(r, r, r)
		fx.life = math.max(0, fx.life - dt)
		fx.part.Transparency = fx.life == 0 and 1 or 0.13 + 0.87 * u
	end
end
return P
