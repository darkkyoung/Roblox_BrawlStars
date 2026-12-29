-- Temporary rig. Pivot and head bearing match the solver even when strafing.
local P = {}
local M = require(script.Parent:WaitForChild("Motion"))
local T = require(script.Parent:WaitForChild("Tuning"))
local scale = 1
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
	p.Size = v(w * scale, h * scale, d * scale)
	p.Color = Color3.fromHex(c)
	p.CFrame = cf(x * scale, y * scale, z * scale) * (angle or cf())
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
function P.create(enemy, role, hostile)
	scale = enemy and 1.65 or 1.61
	local paint = enemy and "ED415F" or orange
	if role then
		paint = ({ orange, "437EC4", "9264CB" })[role]
		-- Shoulder widths of 5.83, 6.35 and 5.72 studs respectively.
		scale = ({2.04,1.9,2.0})[role]
	end
	local parent = model(workspace, enemy and "PracticeBot" or "LocalTest")
	local body = model(parent, "Dummy")
	local feet = {}
	local side = rot(0, 0, math.pi / 2)
	part(body, cyl, dark, 0, 1.28, 0, 0.63, 1.6, 1.6, side)
	part(body, cyl, paint, 0, 2, 0, 1.14, 1.85, 1.85, side)
	part(body, cyl, white, 0, 1.62, 0, 0.18, 1.88, 1.88, side)
	part(body, ball, paint, 0, 2.41, 0, 1.85, 0.83, 1.85)
	part(body, ball, dark, 0, 3.18, 0, 2.18, 1.95, 2.18)
	local cap = part(body, ball, paint, 0, 3.52, 0.08, 2.22, 1.52, 2.17)
	local visor = enemy and part(body, ball, "FFE7CA", 0, 3.36, -0.81, 1.64, 0.65, 0.68) or nil
	if enemy then
		part(body, box, white, 0, 4.25, -0.06, 0.28, 0.065, 0.59)
	else
		part(body, cyl, "AA4B1E", 0, 3.62, 0.08, 0.18, 2.26, 2.26, side)
		part(body, cyl, "FFBE56", 0, 4.24, 0.13, 0.14, 0.76, 0.76, side)
		part(body, ball, "FFCB84", 0, 3.12, -0.32, 2.05, 1.58, 1.89)
		for _, sign in { -1, 1 } do
			part(body, ball, "3B2432", sign * 0.39, 3.13, -1.18, 0.17, 0.37, 0.13)
			part(body, ball, "FFA23D", 1.03 * sign, 3.24, 0, 0.33, 0.74, 0.68)
		end
	end
	for i, s in { -1, 1 } do
		part(body, ball, dark, s * 1.08, 2.02, -0.27, 0.65, 1.08, 0.76, rot(0.36, 0, 0))
		part(body, ball, white, s * 1.08, 1.8, -0.72, 0.7, 0.74, 0.79)
		feet[i] = model(parent, "Foot")
		part(feet[i], ball, dark, 0.48 * s, 0.50, -0.10, 0.77, 0.89, 1.12)
		part(feet[i], box, dark, 0.48 * s, 0.24, -0.10, 0.69, 0.30, 0.95)
	end
	local bodyScale = scale
	if role then scale = 1.6 end
	local base = model(parent, "Bearing")
	ring(base, 1.68, 32, 0.14, 0.09, dark)
	ring(
		base,
		1.86,
		32,
		role and 0.19 or 0.12,
		0.095,
		hostile and "FF4263" or role and (enemy and "419EFF" or "3CDCB2") or enemy and paint or "45D6D9"
	)
	for _, s in { -1, 1 } do
		part(base, box, paint, 0.37 * s, 0.14, -2.48, 0.31, 0.12, 1.18, rot(0, 0.80 * s, 0))
	end
	scale = bodyScale
	local rig = {
		body = body,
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
	if role == 2 then
		for _, sign in { -1, 1 } do
			part(body, box, paint, sign * 1.2, 2.55, -0.24, 0.94, 1.12, 1.46)
			part(body, box, "F8C456", sign * 1.2, 3.12, -0.24, 0.4, 0.09, 1.18)
			part(body, cyl, dark, sign * 0.44, 2, -1.63, 1.18, 0.78, 0.78, rot(0, math.pi / 2, 0))
		end
		part(body, box, "FFCF59", 0, 4.26, 0, 1.72, 0.16, 0.48)
	elseif role == 3 then
		part(body, box, paint, 0, 3.77, -0.6, 2.42, 0.18, 1.97)
		part(body, cyl, dark, 0, 2, -2.08, 2.55, 0.44, 0.44, rot(0, math.pi / 2, 0))
		part(body, cyl, "BBFCFF", 0, 2, -3.28, 0.2, 0.52, 0.52, rot(0, math.pi / 2, 0))
		part(body, ball, "AFFFF9", 0, 4.32, 0, 0.58, 0.31, 0.58)
	elseif role == 1 or not enemy then
		-- Windy training silhouette: flight goggles, red scarf and twin wind-up loops.
		part(body, cyl, "D94935", 0, 2.56, 0, 0.31, 2, 2, side)
		part(body, box, "894629", 0, 2, 0.94, 1.46, 1.26, 0.56)
		part(body, box, "CF7328", 0, 2.29, 1.25, 1.37, 0.52, 0.14)
		part(body, box, "FFDA70", 0, 2.06, 1.35, 0.22, 0.28, 0.1)
		part(body, box, "FFB830", 0, 2.75, 1.23, 0.13, 0.54, 0.14)
		for _, sign in { -1, 1 } do
			part(body, ball, white, 0.49 * sign, 4.09, -0.45, 0.99, 0.48, 0.95)
			part(body, ball, "14436D", 0.49 * sign, 4.24, -0.49, 0.75, 0.32, 0.72)
			part(body, ball, "61DBF9", 0.49 * sign - 0.09, 4.37, -0.50, 0.27, 0.11, 0.32)
			part(body, cyl, "FFD14B", 0.27 * sign, 2.97, 1.24, 0.15, 0.57, 0.57, side)
			part(body, cyl, dark, 0.27 * sign, 3.05, 1.24, 0.07, 0.27, 0.27, side)
		end
		part(body, cyl, "FEA443", 0, 2, -1.49, 0.82, 0.91, 0.91, rot(0, math.pi / 2, 0))
		part(body, cyl, white, 0, 2, -1.91, 0.22, 0.85, 0.85, rot(0, math.pi / 2, 0))
		part(body, cyl, dark, 0, 2, -2.04, 0.1, 0.66, 0.66, rot(0, math.pi / 2, 0))
		part(body, cyl, "61EEFF", 0, 2, -2.12, 0.09, 0.47, 0.47, rot(0, math.pi / 2, 0)).Material = Enum.Material.Neon
	end
	if enemy then
		scale = 1
		return rig
	end
	scale = 1
	local cursor = model(parent, "Aim")
	ring(cursor, 0.65, 16, 0.18, 0.115, dark)
	ring(cursor, 0.65, 16, 0.105, 0.18, white)
	local dot = part(cursor, ball, white, 0, 0.15, 0, 0.39, 0.26, 0.39)
	local path = {}
	for i = 1, 12 do
		path[i] = part(parent, box, white, 0, -2, 0, 0.22, 0.09, 0.88)
		path[i].CastShadow = false
	end
	rig.cores = {}
	rig.cursor, rig.dot, rig.path = cursor, dot, path
	rig.bolts, rig.sparks, rig.rays, rig.trails = {}, {}, {}, {}
	return rig
end
function P.draw(p, a, x, z, blocked)
	local stride = math.min(1, a.speed / 16) * math.sin(a.walk)
	local color = Color3.fromHex
	p.cap.Color = color(a.flash > 0 and white or a.wind > 0 and "FFCD27" or p.paint)
	p.lamp.Color = color(a.wind > 0 and "FF4F14" or a.kick > 0 and white or p.paint)
	if p.visor then
		p.visor.Color = color(a.wind > 0 and "FF4F14" or "FFE7CA")
	end
	local root = cf(a.x, a.hp > 0 and 0 or -10, a.z) * rot(0, -a.yaw, 0)
	p.base:PivotTo(root)
	local bodyPose = root * cf(0, 0.08 * math.abs(stride), a.kick * 2.25)
	p.body:PivotTo(bodyPose)
	for i, leg in p.feet do
		local vstep = stride * (i == 1 and 1 or -1)
		leg:PivotTo(root * cf(0, 0.28 * math.max(0, vstep), 0.43 * vstep))
	end
	if p.enemy then
		return
	end
	if a.hp <= 0 then
		x, z = a.x, a.z
	end
	local d = math.sqrt((x - a.x) ^ 2 + (z - a.z) ^ 2)
	p.cursor:PivotTo(d > 1.3 and cf(x, 0, z) or cf(0, -8, 0))
	if a.ammo == 0 then
		blocked = "empty"
	end
	if p.blocked ~= blocked then
		local tint = color(
			blocked == "empty" and "FF6973"
				or blocked == "hit" and "41FFBD"
				or blocked == "wall" and "FF8549"
				or "F5FFFF"
		)
		p.dot.Color = tint
		for _, link in p.path do
			link.Color = tint
		end
		p.blocked = blocked
	end
	for i, b in p.path do
		local t = 3.6 + i * math.max(0.95, (d - 3) / 13)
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
	for _,core in rig.cores do core.Transparency = 1 end
	for _, b in rig.bolts do
		b.Transparency = 1
	end
	for _, r in rig.rays do
		r.Transparency = 1
	end
	for _, r in rig.trails do
		r.Transparency = 1
	end
	for _, fx in rig.sparks do
		fx.life = 0
		fx.part.Transparency = 1
	end
end
local function fan(rig, s, a, enemy)
	local offset = a.id and (a.id - 1) * 17 or enemy and 17 or 0
	for i = 1, 17 do
		local j = offset + i
		local ray = rig.rays[j]
		if a.cast <= 0 then
			if ray then
				ray.Transparency = 1
			end
			continue
		end
		if not ray then
			ray = part(rig.root, box, enemy and "FF6047" or "34EFE5", 0, 0, 0, 1, 0.1, 1)
			ray.Material = Enum.Material.Neon
			ray.CastShadow = false
			rig.rays[j] = ray
		end
		local yaw = a.heading + math.rad(a.role == 2 and 360 or a.role == 3 and 2 or T.PulseArc) * (i - 9) / 16
		local dx, dz = math.sin(yaw), -math.cos(yaw)
		local d = a.role == 2 and 15 or a.role == 3 and 72 or T.PulseRange
		for _, wall in s.map.walls do
			d *= M.enter(wall, a.x, a.z, d * dx, d * dz, 0) or 1
		end
		ray.Size = v(0.54, 0.1, math.max(0.08, d))
		ray.CFrame = cf(a.x + dx * d / 2, 0.25, a.z + dz * d / 2) * rot(0, -yaw, 0)
		ray.Transparency = (i == 1 or i == 17) and 0.15 or 0.69
	end
end
local function spark(rig)
	for _, row in rig.sparks do
		if row.life <= 0 then
			return row
		end
	end
	local fx = { part = glow(rig) }
	table.insert(rig.sparks, fx)
	return fx
end
function P.effects(rig, s, dt)
	if s.units then
		for _, ray in rig.rays do
			ray.Transparency = 1
		end
		for _, a in s.units do
			if a.cast > 0 then
				fan(rig, s, a, a.team ~= s.player.team)
			end
		end
	else
		fan(rig, s, s.player, false)
		fan(rig, s, s.bot, true)
	end
	for i, q in s.shots do
		local b = rig.bolts[i] or glow(rig)
		rig.bolts[i] = b
		b.Transparency = 0
		b.Color = Color3.fromHex(q.ult and (q.enemy and "FF7331" or "FCDA68") or q.enemy and "FF344E" or "22E6FF")
		b.Size = v(q.r * 2, q.r * 2, q.r * 2)
		b.CFrame = cf(q.x, q.y, q.z)
		local trail = rig.trails[i] or glow(rig)
		rig.trails[i] = trail
		if s.units then
			local tank, sniper = q.role == 2, q.role == 3
			local d = q.ult and 2.8 or tank and 1.8 or sniper and 2.1 or 2
			local length = q.ult and 6.8 or sniper and 5.4 or tank and 2.1 or 3.7
			local core = rig.cores[i] or glow(rig)
			rig.cores[i] = core
			b.Color = Color3.fromHex(q.ult and (q.enemy and "FF6425" or "FFBF24") or q.enemy and "FF234B" or "009FFF")
			b.Material = Enum.Material.SmoothPlastic
			b.Transparency = .17
			b.Size = v(d,d,d)
			core.Color = Color3.fromHex(q.enemy and "FFF0DD" or "DBFFFF")
			core.Transparency = 0
			core.Size = v(d*.64,d*.64,d*.64)
			core.CFrame = cf(q.x,q.y+d*.22,q.z)
			trail.Shape = box
			trail.Color = b.Color
			trail.Transparency = .26
			trail.Size = v(d*.43,d*.34,length)
			trail.CFrame = b.CFrame * rot(0,-math.atan2(q.dx,-q.dz),0) * cf(0,0,length*.5)
			continue
		end
		trail.Transparency = 0.43
		trail.Color = b.Color
		trail.Size = v(q.r, q.r, 2.9)
		trail.CFrame = cf(q.x - q.dx * 1.35, q.y, q.z - q.dz * 1.35) * rot(0, -math.atan2(q.dx, -q.dz), 0)
	end
	for i = #s.shots + 1, #rig.bolts do
		rig.bolts[i].Transparency = 1
		rig.trails[i].Transparency = 1
		if rig.cores[i] then rig.cores[i].Transparency = 1 end
	end
	for _, e in s.events do
		local pulse = e.kind == "pulse" or e.kind == "shock"
		local heal = e.kind == "heal"
		local broken = e.kind == "break"
		local ko = e.kind == "ko"
		local count = pulse and 21 or broken and 12 or ko and 16 or heal and 4 or 1
		local impact = s.units and (e.kind=="hit" or e.kind=="wall")
		if impact then count = 5 end
		for i = 1, count do
			local fx = spark(rig)
			fx.span = pulse and 0.22 or (ko or broken or heal) and 0.45 or e.kind == "muzzle" and 0.1 or 0.17
			fx.life = fx.span
			fx.max = pulse and 1.55
				or broken and 1.2
				or heal and 0.67
				or ko and 1.45
				or e.kind == "hit" and 2.65
				or 1.25
			local theta = pulse
					and e.amount + math.rad(e.kind == "shock" and 360 or T.PulseArc) * ((i - 1) / (count - 1) - 0.5)
				or i * math.pi * 2 / count
			local dx, dz = math.sin(theta), -math.cos(theta)
			local length = pulse and (e.kind == "shock" and 15 or T.PulseRange) or count > 1 and (3 + i % 4) or 0
			if pulse then
				for _, w in s.map.walls do
					length *= M.enter(w, e.x, e.z, length * dx, length * dz, 0) or 1
				end
			end
			fx.x, fx.y, fx.z = e.x, e.y, e.z
			if impact then
				fx.y = e.kind == "hit" and 5.8 or 4
				fx.max = i == 1 and 3.2 or 1.25
				length = i == 1 and 0 or 3.9
			elseif s.units and e.kind == "muzzle" then
				fx.y, fx.max, fx.span, fx.life = 4.25,2.85,.13,.13
			end
			if heal then
				fx.x += dx * 2.1
				fx.z += dz * 2.1
				fx.y = 0.8
				length = 0
			end
			fx.dx, fx.dz = length * dx, length * dz
			fx.rise = heal and 4 or (ko or broken) and 2.8 or 0
			fx.part.Shape = broken and box or ball
			fx.part.Material = broken and Enum.Material.SmoothPlastic or Enum.Material.Neon
			fx.part.Color = Color3.fromHex(
				broken and (i % 2 == 0 and "E99A53" or "FFDD9D")
					or heal and "75FF76"
					or e.kind == "wall" and white
					or e.enemy and "FF4861"
					or "59F7ED"
			)
		end
	end
	table.clear(s.events)
	for _, fx in rig.sparks do
		if fx.life <= 0 then
			continue
		end
		local u = 1 - fx.life / fx.span
		fx.part.CFrame = cf(fx.x + u * fx.dx, fx.y + u * fx.rise, fx.z + u * fx.dz)
		local r = fx.max * (0.38 + 0.62 * u)
		fx.part.Size = v(r, r, r)
		fx.life = math.max(0, fx.life - dt)
		fx.part.Transparency = fx.life == 0 and 1 or 0.13 + 0.87 * u
	end
end
return P
