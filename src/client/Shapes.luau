-- All art is generated locally from anchored Roblox primitives. Local forward is -Z.
local S = {}
local cf, vec, ang = CFrame.new, Vector3.new, CFrame.Angles
local pi = math.pi
local cache = {}
function S.col(c)
	if type(c) ~= "string" then
		return c
	end
	if not cache[c] then
		cache[c] = Color3.fromHex(c)
	end
	return cache[c]
end
function S.model(parent, name)
	local m = Instance.new("Model")
	m.Name = name or "Kit"
	m.WorldPivot = cf()
	m.Parent = parent
	return m
end
function S.part(m, pose, size, c, shape, alpha, lit)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = not alpha and not lit
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
	p.Color = S.col(c)
	p.Size = size
	p.CFrame = pose
	p.Transparency = alpha or 0
	p.Parent = m
	return p
end
function S.box(m, x, y, z, w, h, d, c, rot, alpha, lit)
	return S.part(m, cf(x, y, z) * (rot or cf()), vec(w, h, d), c, nil, alpha, lit)
end
function S.ball(m, x, y, z, w, h, d, c, alpha, lit)
	return S.part(m, cf(x, y, z), vec(w, h, d), c, Enum.PartType.Ball, alpha, lit)
end
function S.disc(m, x, y, z, r, h, c, alpha, lit)
	return S.part(m, cf(x, y, z) * ang(0, 0, pi / 2), vec(h, 2 * r, 2 * r), c, Enum.PartType.Cylinder, alpha, lit)
end
function S.axis(m, x, y, z, r, l, c, alongZ, lit)
	return S.part(
		m,
		cf(x, y, z) * ang(0, alongZ and pi / 2 or 0, 0),
		vec(l, 2 * r, 2 * r),
		c,
		Enum.PartType.Cylinder,
		nil,
		lit
	)
end
function S.round(m, x, y, z, w, h, d, r, c, alpha, lit)
	r = math.min(r, w * 0.48, d * 0.48)
	S.box(m, x, y, z, w - 2 * r, h, d, c, nil, alpha, lit)
	for _, side in { -1, 1 } do
		local sx = x + side * (w - r) * 0.5
		S.box(m, sx, y, z, r, h, d - 2 * r, c, nil, alpha, lit)
		for _, dir in { -1, 1 } do
			S.disc(m, x + side * (w / 2 - r), y, z + dir * (d / 2 - r), r, h, c, alpha, lit)
		end
	end
end
function S.beam(m, x, z, u, v, y, w, h, c, alpha, lit)
	return S.box(
		m,
		(x + u) / 2,
		y,
		(z + v) / 2,
		w,
		h,
		math.max(0.01, math.sqrt((x - u) ^ 2 + (z - v) ^ 2)),
		c,
		ang(0, math.atan2(u - x, v - z), 0),
		alpha,
		lit
	)
end
function S.ring(m, x, y, z, r, w, c, num, alpha, lit)
	local n = num or 32
	local a = pi / n
	local length = 2 * r * math.tan(a) + 0.035
	for i = 1, n do
		local t = 2 * i * a
		S.box(m, x + math.sin(t) * r, y, z + math.cos(t) * r, length, 0.06, w, c, ang(0, t, 0), alpha, lit)
	end
end
function S.parcel(m, x, y, z, size, c, ribbon)
	local b = ribbon or "FFF2CF"
	S.box(m, x, y, z, size, size * 0.87, size, c)
	S.box(m, x, y, z, size * 1.012, size * 0.88, size * 0.18, b)
	S.box(m, x, y, z, size * 0.18, size * 0.89, size * 1.012, b)
end
function S.flag(m, x, z, c)
	S.disc(m, x, 2.6, z, 0.115, 5.2, "294564")
	S.ball(m, x, 5.2, z, 0.56, 0.56, 0.56, "FFCC60")
	S.box(m, x + 1.36, 4.08, z, 2.65, 1.86, 0.15, c)
	S.box(m, x + 1.36, 4.08, z, 0.88, 0.88, 0.18, "FFF8DB", ang(0, 0, 0.785))
	S.box(m, x + 1.36, 4.08, z, 0.45, 0.45, 0.2, c, ang(0, 0, 0.785))
end
function S.arrows(m, x, z, dir, c, y)
	for _, sign in { -1, 1 } do
		S.beam(m, x - dir * 1.2, z + sign * 1.5, x + dir * 0.4, z, y or 0.09, 0.57, 0.055, c)
	end
end
return S
