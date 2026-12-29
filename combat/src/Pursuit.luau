-- Deterministic visibility graph. Nodes and links are computed once per course.
local M = if script then require(script.Parent.Motion) else require("./Motion")
local T = if script then require(script.Parent.Tuning) else require("./Tuning")
local N = {}
local function distance(a, b)
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end
local function clear(map, a, b, r)
	for _, w in map.walls do
		if w.kind ~= "edge" and M.enter(w, a.x, a.z, b.x - a.x, b.z - a.z, r) then
			return false
		end
	end
	return true
end
function N.build(map)
	local nodes = {}
	local r = map.radius + 0.22
	for _, w in map.walls do
		if w.kind == "edge" then
			continue
		end
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				local n = { x = w.x + x * (w.w / 2 + r), z = w.z + z * (w.d / 2 + r) }
				if clear(map, n, n, map.radius) then
					table.insert(nodes, n)
				end
			end
		end
	end
	local costs = {}
	for i, p in nodes do
		costs[i] = {}
		for j, q in nodes do
			costs[i][j] = clear(map, p, q, map.radius) and distance(p, q) or math.huge
		end
	end
	for k in nodes do
		for i in nodes do
			for j in nodes do
				costs[i][j] = math.min(costs[i][j], costs[i][k] + costs[k][j])
			end
		end
	end
	return { nodes = nodes, costs = costs }
end
-- A player leaning against a corner can be inside an expanded rectangle.
-- Only require slim clearance on the last segment; switch to combat when visible.
function N.next(map, graph, a, b)
	if clear(map, a, b, map.radius - 0.01) then
		return b
	end
	local from, to = {}, {}
	for i, p in graph.nodes do
		if clear(map, a, p, map.radius - 0.015) then
			from[i] = distance(p, a)
		end
		if clear(map, b, p, 0.5) then
			to[i] = distance(p, b)
		end
	end
	local best, goal = math.huge, nil
	for i, d in from do
		if d < 0.17 then
			continue
		end
		for j, e in to do
			local score = d + graph.costs[i][j] + e
			if score < best then
				goal = graph.nodes[i]
				best = score
			end
		end
	end
	if goal then
		return goal
	end
	-- Walk out of a rounded corner to a visible clearance point.
	for _, p in graph.nodes do
		local d = distance(a, p)
		if d > 0.15 and d < best and clear(map, a, p, 0.7) then
			best = d
			goal = p
		end
	end
	return goal or b
end
function N.think(s)
	local a, b = s.bot, s.player
	local d = math.max(0.001, distance(a, b))
	local u, v = (b.x - a.x) / d, (b.z - a.z) / d
	local chase = d > T.Range * 0.87 or not clear(s.map, a, b, T.BoltRadius + 0.04)
	if a.wind > 0 then
		a.mx, a.mz = 0, 0
		return
	end

	if chase then
		local p = N.next(s.map, s.graph, a, b)
		local n = math.max(0.2, distance(a, p))
		a.mx, a.mz = (p.x - a.x) / n * 0.81, (p.z - a.z) / n * 0.81
		a.wind = 0
		a.yaw = math.atan2(u, -v)
	else
		local sign = math.sin(s.t * 2.43 + 0.25) > 0 and 1 or -1
		local approach = math.clamp((d - T.Range * 0.56) / 9, -0.68, 0.58)
		if a.ammo == 0 and d < 15 then
			approach = -0.40
		end
		local strafe = 0.49 * sign
		if not clear(s.map, a, { x = a.x - v * sign * 3.1, z = a.z + u * sign * 3.1 }, s.map.radius - 0.03) then
			strafe = -strafe
		end
		a.mx = u * approach - v * strafe
		a.mz = v * approach + u * strafe
		if a.wind <= 0 then
			local lead = math.min(0.31, d / T.BoltSpeed) * 0.6
			local error = 0.085 * math.sin(s.t * 5.35) + 0.04 * math.sin(s.t * 9.1)
			a.yaw = math.atan2(b.x - a.x + b.vx * lead, a.z - b.z - b.vz * lead) + error
			if s.t >= 0.7 and a.cool <= 0 and a.ammo > 0 then
				a.wind = T.Windup
				a.mx, a.mz = 0, 0
			end
		end
	end
end
return N
