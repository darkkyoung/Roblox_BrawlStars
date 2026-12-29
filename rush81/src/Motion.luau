-- Pure XZ motion, camera poses and obstruction queries. +X east, -Z north.
local M = {}
local abs, sqrt, sin, cos, clamp = math.abs, math.sqrt, math.sin, math.cos, math.clamp
local rad = math.rad
local T = if script then require(script.Parent.Tuning) else require("./Tuning")
M.lenses = T.Angles
function M.new(map, mode)
	return {
		w = map.w,
		h = map.h,
		x = map.start.x,
		z = map.start.z,
		yaw = 0,
		mode = mode or 1,
		tilt = 0,
		speed = 0,
		walk = 0,
	}
end
function M.face(a, x, z)
	local dx, dz = x - a.x, z - a.z
	if dx * dx + dz * dz > 0.12 then
		a.yaw = math.atan2(dx, -dz)
	end
end
function M.axes()
	return 0, -1
end
local function contacts(map, a)
	local r = map.radius
	a.x = clamp(a.x, -map.w + r, map.w - r)
	a.z = clamp(a.z, -map.h + r, map.h - r)
	for _, w in map.walls do
		if w.kind == "edge" then
			continue
		end
		local dx, dz = a.x - w.x, a.z - w.z
		local p, q = w.w * 0.5, w.d * 0.5
		if abs(dx) >= p + r or abs(dz) >= q + r then
			continue
		end
		local u, v = dx - clamp(dx, -p, p), dz - clamp(dz, -q, q)
		local d2 = u * u + v * v
		if d2 >= r * r then
			continue
		end
		if d2 > 1e-10 then
			local scale = r / sqrt(d2) - 1
			a.x += u * scale
			a.z += v * scale
		elseif p - abs(dx) < q - abs(dz) then
			a.x = w.x + (dx >= 0 and p + r or -p - r)
		else
			a.z = w.z + (dz >= 0 and q + r or -q - r)
		end
	end
end
function M.step(map, a, right, forward, dt, override)
	dt = clamp(dt, 0, 0.1)
	local ux, uz = M.axes(a)
	local r = (override or map.speed) * dt / math.max(1, sqrt(right * right + forward * forward))
	local dx, dz = (ux * forward - uz * right) * r, (uz * forward + ux * right) * r
	local x, z = a.x, a.z
	-- Limit individual moves even on slow frames. Resolve circle vs box, including rounded corners.
	local steps = math.max(1, math.ceil(sqrt(dx * dx + dz * dz) / (map.radius * 0.38)))
	local maxDist2 = (dx * dx + dz * dz) / (steps * steps)
	for _ = 1, steps do
		local ox, oz = a.x, a.z
		local function project(t)
			a.x = ox + dx / steps * t
			a.z = oz + dz / steps * t
			contacts(map, a)
			return (a.x - ox) ^ 2 + (a.z - oz) ^ 2
		end
		-- Projecting a shallow hit onto a round corner may add distance.
		-- Shorten that input segment, keeping the endpoint outside the wall.
		if project(1) > maxDist2 + 1e-10 then
			local lo, hi = 0, 1
			for _ = 1, 12 do
				local mid = (lo + hi) * 0.5
				if project(mid) > maxDist2 then
					hi = mid
				else
					lo = mid
				end
			end
			project(lo)
		end
	end
	local moved = sqrt((a.x - x) ^ 2 + (a.z - z) ^ 2)
	a.speed = moved / math.max(dt, 0.00001)
	a.walk += moved * 1.06
end
-- Return entry fraction for a segment through an expanded rectangular footprint.
function M.enter(w, x, z, dx, dz, pad)
	local p, q = w.w * 0.5 + pad, w.d * 0.5 + pad
	local u, v = w.x - x, w.z - z
	local lo, hi = 0, 1
	if abs(dx) < 1e-7 then
		if abs(u) > p then
			return nil
		end
	else
		local span = p / abs(dx)
		lo = math.max(lo, u / dx - span)
		hi = math.min(hi, u / dx + span)
	end
	if abs(dz) < 1e-7 then
		if abs(v) > q then
			return nil
		end
	else
		local span = q / abs(dz)
		lo = math.max(lo, v / dz - span)
		hi = math.min(hi, v / dz + span)
	end
	if lo <= hi then
		return lo
	end
	return nil
end

-- Constrain both intersections of the vertical frustum with the floor.
-- Hold the playfield depth fixed while reducing perspective distortion.
function M.camera(a, aspect)
	local p = rad(T.Angles[1])
	local t = math.tan(rad(T.Fov / 2))
	local k = t / math.tan(p)
	local depth = T.Depth * math.max(1, 1.28 / math.max(0.55, aspect))
	local distance = depth * 0.5 * sin(p) * (1 - k * k) / t
	-- Follow more closely on wide displays, with padding for the bottom controls.
	local halfWidth = distance * t * aspect
	local xLimit = math.max(0, a.w - halfWidth + 3)
	local cx = clamp(a.x, -xLimit, xLimit)
	cx = clamp(cx, a.x - halfWidth * 0.55, a.x + halfWidth * 0.55)
	local limit = math.max(8, a.h - depth * 0.5 + 18)
	local cz = clamp(a.z - 12, -limit, limit)
	return { x = cx, y = distance * sin(p), z = cz + depth * k * 0.5 + distance * cos(p), pitch = p, fov = T.Fov }
end
function M.occludes(w, a, p)
	local f = math.min(1, w.h / p.y)
	return M.enter(w, a.x, a.z, (p.x - a.x) * f, (p.z - a.z) * f, 0.68) ~= nil
end
return M
