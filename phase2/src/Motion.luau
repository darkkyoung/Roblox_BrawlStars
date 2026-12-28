-- Pure XZ motion, camera poses and obstruction queries. +X east, -Z north.
local M = {}
local abs, sqrt, sin, cos, clamp = math.abs, math.sqrt, math.sin, math.cos, math.clamp
local rad = math.rad
-- The shoulder boom sits in the image plane. The neutral crosshair
-- intersects the original horizontal fire line at the opening duel range.
local shoulder, lift, zero = 2.05, 2.0, 14
local toe = math.asin(shoulder / zero)
local neutral = math.deg(math.asin(lift / (zero * cos(toe))))
local lenses = {
	{ name = "탑다운", angle = 83, fov = 0, min = 83, max = 83 },
	{ name = "높은 3인칭", angle = 40, fov = 55, min = 27, max = 55, range = 28, offset = 11 },
	{ name = "일반 3인칭", angle = neutral, fov = 56, min = -18, max = 58, range = 8.2 },
}
M.lenses = lenses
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
function M.view(a, n)
	if n ~= a.mode then
		a.yaw = M.bearing(a)
		a.mode = n
		a.tilt = 0
	end
end
function M.rotate(a, dx, dy)
	if a.mode == 1 then
		return
	end
	local v = lenses[a.mode]
	local sx = if a.mode == 3 then 0.0035 else 0.004
	local sy = if a.mode == 3 then 0.17 else 0.15
	a.yaw = (a.yaw + dx * sx) % (math.pi * 2)
	a.tilt = clamp(a.tilt + dy * sy, v.min - v.angle, v.max - v.angle)
end
function M.face(a, x, z)
	local dx, dz = x - a.x, z - a.z
	if dx * dx + dz * dz > 0.12 then
		a.yaw = math.atan2(dx, -dz)
	end
end
function M.lookYaw(a)
	return if a.mode == 3 then a.yaw - toe else a.yaw
end
-- Only the distance to the horizontal battle plane affects parallax.
-- No bot positions or target attraction are used.
function M.bearing(a)
	if a.mode ~= 3 or a.tilt == 0 then
		return a.yaw
	end
	local pitch = rad(neutral + a.tilt)
	local depth = clamp(lift / math.max(0.001, sin(pitch)), 2.2, 46)
	return M.lookYaw(a) + math.atan2(shoulder, depth)
end
function M.axes(a)
	if a.mode == 1 then
		return 0, -1
	end
	local yaw = M.lookYaw(a)
	return sin(yaw), -cos(yaw)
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
function M.step(map, a, right, forward, dt)
	dt = clamp(dt, 0, 0.1)
	local ux, uz = M.axes(a)
	local r = map.speed * dt / math.max(1, sqrt(right * right + forward * forward))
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
function M.aim(map, a, range)
	local dx, dz = sin(a.yaw) * range, -cos(a.yaw) * range
	local t = 1
	for _, w in map.walls do
		local hit = M.enter(w, a.x, a.z, dx, dz, 0.15)
		if hit and hit < t then
			t = hit
		end
	end
	return a.x + dx * t, a.z + dz * t, t < 1
end
-- Ease tracking toward the inside near the perimeter. No input-axis change.
local function shift(value, edge, width)
	local over = math.max(0, abs(value) - math.max(0, edge + 4 - width * 0.5))
	local cap = width * 0.217
	return math.sign(value) * cap * (1 - math.exp(-over / cap))
end
function M.camera(a, aspect)
	local v = lenses[a.mode]
	local u, w = M.axes(a)
	local pitch = rad(v.angle + a.tilt)
	local back, y, fov
	local cx, cz = a.x, a.z
	if a.mode == 1 then
		-- Long focal length approximates an overhead orthographic camera.
		local span = clamp(84 / math.max(aspect, 0.5), 52, 81)
		cx -= shift(cx, a.w, span * aspect)
		cz -= shift(cz, a.h, span)
		back, y = 111 * cos(pitch), 111 * sin(pitch)
		fov = math.deg(2 * math.atan(span / 222))
	elseif a.mode == 3 then
		-- Keep the player at the same screen anchor while pitching.
		back = v.range * cos(pitch) - lift * sin(pitch)
		y = 2 + v.range * sin(pitch) + lift * cos(pitch)
		cx -= w * shoulder
		cz += u * shoulder
		fov = v.fov
	else
		-- Orbit around the torso so vertical look never pushes the player off screen.
		local orbit = pitch + rad(v.offset)
		back, y = v.range * cos(orbit), 2 + v.range * sin(orbit)
		fov = v.fov
	end
	return {
		x = cx - u * back,
		y = y,
		z = cz - w * back,
		pitch = pitch,
		yaw = a.mode == 1 and 0 or M.lookYaw(a),
		fov = fov,
		ground = if pitch > 0 then y / math.tan(pitch) - back else math.huge,
	}
end
function M.occludes(w, a, cam)
	local t = M.enter(w, a.x, a.z, cam.x - a.x, cam.z - a.z, 1.18)
	if t ~= nil and 0.55 + (cam.y - 0.55) * t < w.h + 0.22 then
		return true
	end
	if a.mode == 3 then
		-- The sightline behind the player is offset from the body-to-camera path.
		local x, z = M.axes(a)
		local back = (a.x - cam.x) * x + (a.z - cam.z) * z
		local f = M.enter(w, cam.x, cam.z, x * back, z * back, 0.14)
		return f ~= nil and cam.y - f * back * math.tan(cam.pitch) < w.h + 0.22
	end
	return false
end
return M
