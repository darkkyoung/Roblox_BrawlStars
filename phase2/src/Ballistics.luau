-- Only player shots fired from the shoulder view use these 3D tests.
-- Coordinates match Layout and Proxy. The course parts have CanQuery disabled.
local B = {}
local abs, min, max, sqrt = math.abs, math.min, math.max, math.sqrt
local huge = math.huge
local height = 4.3

-- The interval of the segment inside a slab. Parallel motion may stay
-- inside for the entire step or miss it altogether.
local function slab(p, v, low, high)
	if abs(v) < 1e-10 then
		if p < low or p > high then
			return huge, -huge
		end
		return -huge, huge
	end
	local a, b = (low - p) / v, (high - p) / v
	return min(a, b), max(a, b)
end
local function box(w, x, y, z, dx, dy, dz, r)
	local hx, hz = w.w * 0.5 + r, w.d * 0.5 + r
	local l, u = slab(x - w.x, dx, -hx, hx)
	local b, t = slab(y, dy, -r, w.h + r)
	local n, f = slab(z - w.z, dz, -hz, hz)
	return max(l, b, n), min(u, t, f)
end
local function cylinder(bot, x, y, z, dx, dy, dz, r, bodyRadius)
	local low, high = slab(y, dy, -r, height + r)
	local px, pz = x - bot.x, z - bot.z
	local a = dx * dx + dz * dz
	local b = px * dx + pz * dz
	local c = px * px + pz * pz - (bodyRadius + r) ^ 2
	if a < 1e-12 then
		if c > 0 then
			return huge
		end
	else
		local det = b * b - a * c
		if det < 0 then
			return huge
		end
		local root = sqrt(det)
		low = max(low, (-b - root) / a)
		high = min(high, (-b + root) / a)
	end
	low = max(low, 0)
	return if low <= high then low else huge
end

-- Clip a finite segment. Solid surfaces win exact ties. The sight ray
-- starts on the player plane, so ignore a faded wall enclosing that origin
-- only while picking a point. The barrel trace always includes that wall.
function B.trace(map, bot, x, y, z, dx, dy, dz, r, sight)
	local best, kind = huge, "range"
	-- Stop the center at the marked floor point. Offsetting this plane by
	-- the pulse radius would cut a shallow downward shot short by 41%.
	if y <= 0 then
		best, kind = 0, "floor"
	elseif dy < 0 then
		best, kind = -y / dy, "floor"
	end
	for _, wall in map.walls do
		local lo, hi = box(wall, x, y, z, dx, dy, dz, r)
		if sight and lo < 0 then
			continue
		end
		lo = max(lo, 0)
		if lo <= hi and lo < best then
			best, kind = lo, "wall"
		end
	end
	local contact = cylinder(bot, x, y, z, dx, dy, dz, r, map.radius)
	if contact < best then
		best, kind = contact, "hit"
	end
	if best > 1 then
		return 1, "range"
	end
	return best, kind
end

-- Use the analytic center ray of the same camera pose used to render.
-- The far endpoint lies on the range sphere centered at the barrel pivot.
function B.aim(map, bot, a, cam, range)
	local cp = math.cos(cam.pitch)
	local vx, vy, vz = math.sin(cam.yaw) * cp, -math.sin(cam.pitch), -math.cos(cam.yaw) * cp
	local ox, oy, oz = cam.x - a.x, cam.y - 2, cam.z - a.z
	local start = -(ox * vx + oy * vy + oz * vz)
	ox += vx * start
	oy += vy * start
	oz += vz * start
	local far = sqrt(range ^ 2 - ox ^ 2 - oy ^ 2 - oz ^ 2)
	local t, kind = B.trace(map, bot, a.x + ox, 2 + oy, a.z + oz, vx * far, vy * far, vz * far, 0, true)
	local x, y, z = ox + vx * far * t, oy + vy * far * t, oz + vz * far * t
	local distance = sqrt(x * x + y * y + z * z)
	return x / distance, y / distance, z / distance, kind, distance
end
return B
