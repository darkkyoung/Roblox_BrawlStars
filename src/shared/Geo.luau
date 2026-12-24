local G = {}
function G.len(x, z)
	return math.sqrt(x * x + z * z)
end
function G.dist(a, b)
	return G.len(a.x - b.x, a.z - b.z)
end
function G.unit(x, z)
	local n = G.len(x, z)
	if n < 1e-6 then
		return 0, 0
	end
	return x / n, z / n
end
function G.toward(a, b)
	return G.unit(b.x - a.x, b.z - a.z)
end
function G.closest(x, z, ax, az, bx, bz)
	local u, v = bx - ax, bz - az
	local t = math.clamp(((x - ax) * u + (z - az) * v) / math.max(0.00001, u * u + v * v), 0, 1)
	return ax + u * t, az + v * t
end
function G.inside(m, x, z, r)
	if math.abs(x) > m.w - r or math.abs(z) > m.h - r or (m.island and G.len(x, z) > m.w - r) then
		return false
	end
	for _, b in m.blocks do
		if math.abs(b.x - x) < b.w / 2 + r and math.abs(b.z - z) < b.h / 2 + r then
			return false
		end
	end
	return true
end
function G.move(m, a, dx, dz, r)
	local x = math.clamp(a.x + dx, -m.w + r, m.w - r)
	local z = math.clamp(a.z + dz, -m.h + r, m.h - r)
	if m.island then
		local n = G.len(x, z)
		if n > m.w - r then
			x, z = x * (m.w - r) / n, z * (m.h - r) / n
		end
	end
	for _, b in m.blocks do
		local w, h = b.w / 2 + r, b.h / 2 + r
		if math.abs(x - b.x) < w and math.abs(z - b.z) < h then
			if math.abs(a.x - b.x) >= w - 1e-5 then
				x = b.x + math.sign(a.x - b.x) * w
			elseif math.abs(a.z - b.z) >= h - 1e-5 then
				z = b.z + math.sign(a.z - b.z) * h
			elseif w - math.abs(x - b.x) < h - math.abs(z - b.z) then
				x = b.x + (x >= b.x and w or -w)
			else
				z = b.z + (z >= b.z and h or -h)
			end
		end
	end
	a.x, a.z = x, z
end
-- Slab intersection gives first contact even for shots faster than a wall is wide.
function G.wall(m, x, z, dx, dz, r)
	local first = 1.00001
	for _, b in m.blocks do
		local u, v = b.x - x, b.z - z
		local w, h = b.w * 0.5 + r, b.h * 0.5 + r
		if math.abs(u - dx * 0.5) > w + math.abs(dx) * 0.5 or math.abs(v - dz * 0.5) > h + math.abs(dz) * 0.5 then
			continue
		end
		local l, t = 0, first
		if math.abs(dx) > 1e-7 then
			local o = w / math.abs(dx)
			l = math.max(l, u / dx - o)
			t = math.min(t, u / dx + o)
		end
		if math.abs(dz) > 1e-7 then
			local o = h / math.abs(dz)
			l = math.max(l, v / dz - o)
			t = math.min(t, v / dz + o)
		end
		if l <= t then
			first = l
		end
	end
	return first
end
function G.clear(m, a, b, r)
	return G.wall(m, a.x, a.z, b.x - a.x, b.z - a.z, r) > 1
end
function G.hitCircle(x, z, dx, dz, p, r)
	local ax, az = x - p.x, z - p.z
	local c = ax * ax + az * az - r * r
	if c <= 0 then
		return 0
	end
	local b = ax * dx + az * dz
	local a = dx * dx + dz * dz
	local d = b * b - a * c
	if b >= 0 or d < 0 or a <= 0 then
		return 2
	end
	return (-b - math.sqrt(d)) / a
end
-- Equidistant movement along a polyline.
function G.route(points, t)
	local f = math.clamp(t, 0, 1) * (#points - 1)
	local i = math.min(math.floor(f) + 1, #points - 1)
	local a, b = points[i], points[i + 1]
	return a.x + (b.x - a.x) * (f - i + 1), a.z + (b.z - a.z) * (f - i + 1)
end
return G
