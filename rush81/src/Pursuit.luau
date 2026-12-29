local M = if script then require(script.Parent.Motion) else require("./Motion")
local T = if script then require(script.Parent.Tuning) else require("./Tuning")
local N = {}
local function distance(a, b)
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end
local function clear(map, a, b, r)
	for _, w in map.walls do
		if M.enter(w, a.x, a.z, b.x - a.x, b.z - a.z, r) then
			return false
		end
	end
	return true
end
N.clear = clear
-- Use the arena cell size for both graph construction and queries. Rebuild links only when a parcel disappears.
function N.build(map)
	local nodes = {}
	local cell = map.cell or 6
	for i = -math.floor(map.w/cell), math.floor(map.w/cell) do
		for j = -math.floor(map.h/cell), math.floor(map.h/cell) do
			local node = { x = i * cell, z = j * cell, links = {} }
			if clear(map, node, node, map.radius) then
				nodes[i * 40 + j] = node
			end
		end
	end
	for k, n in nodes do
		for _, offset in { 1, -1, 40, -40 } do
			if nodes[k + offset] then
				table.insert(n.links, nodes[k + offset])
			end
		end
	end
	return nodes
end
local function nearest(map, graph, a)
	local cell = map.cell or 6
	local n = graph[math.round(a.x/cell)*40 + math.round(a.z/cell)]
	if n then
		return n
	end
	local best = math.huge
	for _, p in graph do
		local d = distance(a, p)
		if d < best then
			best = d
			n = p
		end
	end
	return n
end
-- Breadth-first search for a reachable hiding spot or the target's tile.
function N.next(map, graph, a, b, hide)
	local start, goal = nearest(map, graph, a), nearest(map, graph, b)
	local q, prev = { start }, { [start] = start }
	local i = 1
	while i <= #q do
		local n = q[i]
		if (hide and distance(n, b) > 15 and not clear(map, n, b, T.BoltRadius)) or (not hide and n == goal) then
			if n == start then
				return hide and n or b
			end
			while prev[n] ~= start and not clear(map, a, n, map.radius - 0.02) do
				n = prev[n]
			end
			if not clear(map, a, n, map.radius - 0.02) then
				return start
			end
			return n
		end
		for _, p in n.links do
			if not prev[p] then
				prev[p] = n
				table.insert(q, p)
			end
		end
		i += 1
	end
	return b
end
local function move(a, x, z, speed, state)
	local k = speed / math.max(1, math.sqrt(x * x + z * z))
	a.mx, a.mz, a.state = x * k, z * k, state
end
local function dodge(s, a)
	if s.t < a.nextDodge then
		return false
	end
	for _, q in s.shots do
		if q.enemy then
			continue
		end
		local x, z = a.x - q.x, a.z - q.z
		local along = x * q.dx + z * q.dz
		local cross = x * q.dz - z * q.dx
		if along > 0 and along < math.min(q.left, q.speed * 0.37) and math.abs(cross) < s.map.radius + q.r + 0.5 then
			local sign = cross >= 0 and 1 or -1
			for _, dir in { sign, -sign } do
				local dx, dz = q.dz * dir, -q.dx * dir
				if clear(s.map, a, { x = a.x + dx * 5, z = a.z + dz * 5 }, s.map.radius - 0.01) then
					move(a, dx, dz, 1, "dodge")
					a.dodgeUntil = s.t + 0.22
					a.nextDodge = s.t + (s.difficulty == 3 and 0.85 or 1.55)
					return true
				end
			end
		end
	end
	return false
end
function N.think(s)
	local a, b = s.bot, s.player
	local level = s.difficulty
	local hard = level == 3
	local d = math.max(0.001, distance(a, b))
	local x, z = (b.x - a.x) / d, (b.z - a.z) / d
	if a.wind > 0 or a.cast > 0 or a.push > 0 then
		move(a, 0, 0, 0, "commit")
		return
	end
	if level > 1 and (s.t < a.dodgeUntil or dodge(s, a)) then
		return
	end
	local visible = clear(s.map, a, b, T.BoltRadius)
	if level > 1 and a.charge >= 100 and d <= T.PulseRange and visible then
		M.face(a, b.x, b.z)
		if s:cast(true) then
			return
		end
	end
	if
		level > 1
		and not a.retreat
		and s.t >= a.nextRetreat
		and (a.hp < a.maxHp * 0.33 or a.ammo == 0)
		and b.hp > T.Damage
	then
		a.retreat = s.t + 5.5
		a.recover = a.hp < a.maxHp * 0.33
	end
	if a.retreat then
		if s.t > a.retreat or (a.ammo >= math.min(T.Capacity, 2) and (not a.recover or a.hp >= a.maxHp * 0.54)) then
			a.retreat = nil
			a.nextRetreat = s.t + 2.2
		else
			if not visible and d > 14 then
				move(a, 0, 0, 0, "heal")
				return
			end
			local p = N.next(s.map, s.graph, a, b, true)
			move(a, p.x - a.x, p.z - a.z, 1, "retreat")
			return
		end
	end
	local _, _, wall = s:trace(a.x, a.z, b.x - a.x, b.z - a.z, T.BoltRadius, b)
	local breach = wall and wall.hp and (s.exercise == 4 or hard) and a.ammo > 0
	if (d > T.Range * 0.9 and not (breach and distance(a, wall) < T.Range)) or (not visible and not breach) then
		local p = N.next(s.map, s.graph, a, b, false)
		move(a, p.x - a.x, p.z - a.z, level == 1 and 0.62 or 0.96, "chase")
		M.face(a, b.x, b.z)
		return
	end
	local strafe = level == 1 and 0 or (math.sin(s.t * 2.8) > 0 and 0.62 or -0.62)
	local approach = math.clamp((d - (a.charge >= 100 and level > 1 and 8 or T.Range * 0.49)) / 10, -0.7, 0.8)
	move(a, x * approach - z * strafe, z * approach + x * strafe, 1, "aim")
	if s.t < 0.65 or a.cool > 0 or a.ammo == 0 or s.t < a.nextAttack then
		return
	end
	local delay = ({ 0.44, 0.26, 0.16 })[level]
	local lead = hard and math.min(0.55, delay + d / T.BoltSpeed) * 0.88 or 0
	local errorAngle = ({ 0.16, 0.078, 0.025 })[level] * math.sin(s.t * 5.2)
	a.yaw = math.atan2(b.x - a.x + b.vx * lead, a.z - b.z - b.vz * lead) + errorAngle
	a.wind = delay
	a.nextAttack = s.t + ({ 1.38, 0.77, 0.56 })[level]
	move(a, 0, 0, 0, "aim")
end
return N
