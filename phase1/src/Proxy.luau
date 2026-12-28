-- Temporary rig. Pivot and head bearing match the solver even when strafing.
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
function P.create()
	local parent = model(workspace, "LocalTest")
	local body = model(parent, "Dummy")
	local feet = {}
	local side = rot(0, 0, math.pi / 2)
	part(body, cyl, dark, 0, 1.28, 0, 0.63, 1.6, 1.6, side)
	part(body, cyl, orange, 0, 2, 0, 1.14, 1.85, 1.85, side)
	part(body, cyl, white, 0, 1.62, 0, 0.18, 1.88, 1.88, side)
	part(body, ball, orange, 0, 2.41, 0, 1.85, 0.83, 1.85)
	part(body, ball, dark, 0, 3.18, 0, 2.18, 1.95, 2.18)
	part(body, ball, orange, 0, 3.52, 0.08, 2.22, 1.52, 2.17)
	part(body, ball, "83E8EA", 0, 3.36, -0.81, 1.64, 0.65, 0.68)
	part(body, box, white, 0, 4.25, -0.06, 0.28, 0.065, 0.59)
	for i, s in { -1, 1 } do
		part(body, ball, dark, s * 1.08, 2.02, -0.27, 0.65, 1.08, 0.76, rot(0.36, 0, 0))
		part(body, ball, white, s * 1.08, 1.8, -0.72, 0.7, 0.74, 0.79)
		feet[i] = model(parent, "Foot")
		part(feet[i], ball, dark, 0.48 * s, 0.50, -0.10, 0.77, 0.89, 1.12)
		part(feet[i], box, dark, 0.48 * s, 0.24, -0.10, 0.69, 0.30, 0.95)
	end
	local base = model(parent, "Bearing")
	ring(base, 1.68, 32, 0.14, 0.09, dark)
	ring(base, 1.86, 32, 0.12, 0.095, white)
	for _, s in { -1, 1 } do
		part(base, box, orange, 0.37 * s, 0.14, -2.48, 0.31, 0.12, 1.18, rot(0, 0.80 * s, 0))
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
	return { body = body, feet = feet, base = base, cursor = cursor, dot = dot, path = path }
end
function P.draw(p, a, x, z, blocked)
	local stride = math.min(1, a.speed / 16) * math.sin(a.walk)
	local root = cf(a.x, 0, a.z) * rot(0, -a.yaw, 0)
	p.base:PivotTo(root)
	p.body:PivotTo(root * cf(0, 0.08 * math.abs(stride), 0))
	for i, leg in p.feet do
		local vstep = stride * (i == 1 and 1 or -1)
		leg:PivotTo(root * cf(0, 0.28 * math.max(0, vstep), 0.43 * vstep))
	end
	local d = math.sqrt((x - a.x) ^ 2 + (z - a.z) ^ 2)
	p.cursor:PivotTo(d > 1.3 and cf(x, 0, z) or cf(0, -8, 0))
	if p.blocked ~= blocked then
		p.dot.Color = Color3.fromHex(blocked and "FF7634" or "F5FFFF")
		p.blocked = blocked
	end
	for i, b in p.path do
		local t = 2.7 + i * math.max(0.95, (d - 3) / 13)
		b.CFrame = t < d - 0.9 and root * cf(0, 0.134, -t) or cf(0, -8, 0)
	end
end
return P
