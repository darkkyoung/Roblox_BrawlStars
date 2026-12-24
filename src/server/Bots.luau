local G = if script then require(game.ReplicatedStorage.Rush.Geo) else require("../shared/Geo")
local C = if script then require(game.ReplicatedStorage.Rush.Catalog) else require("../shared/Catalog")
local Nav = if script then require(script.Parent.Nav) else require("./Nav")
local B = {}
local function closest(a, list)
	local d, b = math.huge, nil
	for _, p in list do
		local k = G.dist(a, p)
		if p.kind == "med" and a.hp >= a.max * 0.92 then
			continue
		end
		if k < d then
			b, d = p, k
		end
	end
	return b, d
end
local function enemy(s, a)
	if s.boss then
		return s.boss
	end
	local best, b = nil, math.huge
	for _, p in s.actors do
		if p == a or p.hp <= 0 or p.team == a.team then
			continue
		end
		local k = G.dist(a, p)
		if k < 60 and a.hero ~= 5 and not G.clear(s.map, a, p, 0.32) then
			k += 20
		end
		if p.invuln > 0 then
			k += 20
		end
		if p.carry > 0 then
			k -= 10
		end
		if p.hp < 30 then
			k -= 4
		end
		if k < b then
			best, b = p, k
		end
	end
	return best
end
local function objective(s, a, t)
	local id = s.id
	local lane = (a.i - 1) % 3 - 1
	if s.storm and (G.dist(a, s.storm) > s.storm.r - 5 or (s.storm.r < 13 and G.dist(a, s.storm) > 2)) then
		local q = { x = s.storm.x, z = s.storm.z }
		G.move(s.map, q, 0, 0, 2.3)
		return q, true
	end
	if s.map.island then
		local q, d = closest(a, s.items)
		if q and d < (s.t < 15 and 30 or 17) and G.dist(q, s.storm) < s.storm.r - 2 then
			return q, true
		end
		if id == "duo" then
			local mate = s.actors[a.i % 2 == 0 and a.i - 1 or a.i + 1]
			if mate.hp > 0 and G.dist(a, mate) > 19 and (not t or G.dist(a, t) > 13) then
				return mate, true
			end
		end
	elseif id == "relay" then
		if a.carry > 0 then
			return s.map.docks[a.team], true
		end
		local b = closest(a, s.items)
		if b then
			return b, true
		end
		return { x = a.team == 1 and -12 or 12, z = lane * 8 }, true
	elseif id == "zone" or id == "beacon" or id == "push" then
		local r = s.ring or s.cart
		local side = a.team == 1 and -1 or 1
		local p = { x = r.x + side * 3, z = r.z + lane * 4 }
		G.move(s.map, p, 0, 0, 2.1)
		return p, true
	elseif id == "flag" or id == "raid" then
		local flag = (id == "flag")
		local theirs = flag and s.flags[3 - a.team] or s.pulse
		local ours = flag and s.flags[a.team] or nil
		if a.carry > 0 then
			return s.map.docks[flag and a.team or 3 - a.team], true
		end
		if ours and (lane == 1 or (ours.ttl > 0 and G.dist(a, ours) < 11)) and (ours.ttl > 0 or ours.owner > 0) then
			return ours, true
		end
		if theirs.owner ~= 0 and s.actors[theirs.owner].team == a.team then
			local dest = s.map.docks[flag and a.team or 3 - a.team]
			local p = { x = theirs.x * 0.65 + dest.x * 0.35, z = theirs.z * 0.7 + (lane == 1 and -7 or 7) }
			G.move(s.map, p, 0, 0, 2)
			return p, true
		end
		return theirs, true
	elseif id == "ball" then
		local ball = s.ball
		if a.carry > 0 then
			return s.map.goals[3 - a.team], true
		end
		if ball.owner > 0 and s.actors[ball.owner].team == a.team then
			return { x = math.clamp(ball.x + (a.team == 1 and 13 or -13), -48, 48), z = lane * 11 }, true
		end
		if lane == 1 and ball.owner ~= a.i and math.abs(ball.x) < 25 and G.dist(a, ball) > 15 then
			return { x = a.team == 1 and -30 or 30, z = ball.z * 0.35 }, true
		end
		return ball, true
	elseif id == "boss" then
		for _, b in s.blasts do
			if b.team ~= 0 then
				continue
			end
			local x, z = G.closest(a.x, a.z, b.x, b.z, b.x + b.dx, b.z + b.dz)
			local d = G.len(x - a.x, z - a.z)
			if d < b.r + 2 then
				local u, v = G.unit(a.x - x, a.z - z)
				if d < 0.1 then
					u, v = 1, 0
				end
				local p = { x = x + u * (b.r + 4), z = z + v * (b.r + 4) }
				G.move(s.map, p, 0, 0, 2)
				return p, true
			end
		end
	end
	return t, false
end
function B.think(s, a)
	local cfg = C.heroes[a.hero]
	local ctrl = a.input
	local t = enemy(s, a)
	local target, rush = objective(s, a, t)
	local ball = s.ball and a.carry > 0
	local d = if t then G.dist(a, t) else math.huge
	local sign = if math.sin(s.t * 1.83 + a.i * 2.5) > 0 then 1 else -1
	local visible = t and (a.hero == 5 or G.clear(s.map, a, t, 0.48))
	if t then
		local lead = math.min(0.44, d / cfg.vel) * 0.67
		local tx, tz = t.x - a.x + (t.vx or 0) * lead, t.z - a.z + (t.vz or 0) * lead
		local u, v = G.unit(tx, tz)
		local err = (s:random() - 0.5) * (s.map.island and 0.34 or 0.245)
		ctrl.ax, ctrl.az = G.unit(u - v * err, v + u * err)
		ctrl.dist = math.clamp(G.len(tx, tz), 2, cfg.range)
		ctrl.fire = visible
			and d < cfg.range * (if s.map.island and s.t < 15 then 0.68 else 1) + (s.boss and 5 or 0)
			and (not t.invuln or t.invuln < 0.25)
			and s:random() > (s.map.island and 0.39 or 0.19)
		ctrl.special = a.energy >= 100
			and (
				a.hero == 4 and a.hp < a.max * 0.8
				or a.hero == 2 and d < 30
				or a.hero == 3 and d < 17
				or (a.hero ~= 3 and d < cfg.range and visible)
			)
	else
		ctrl.fire, ctrl.special = false, false
	end
	if ball then
		local goal = s.map.goals[3 - a.team]
		ctrl.ax, ctrl.az = G.toward(a, goal)
		ctrl.special = false
		ctrl.fire = (G.dist(a, goal) < 39 and G.clear(s.map, a, goal, 1.25)) or s.ball.hold > 3.4
	end
	local u, v = 0, 0
	if target then
		local p = Nav.point(s, a, target)
		u, v = G.toward(a, p)
		if not rush and visible and d < cfg.range * (s.map.island and 0.93 or 0.8) then
			local f = if d < cfg.range * (s.map.island and 0.64 or 0.37) then -0.52 else 0.11
			u, v = G.unit(u * f + v * sign * 0.82, v * f - u * sign * 0.82)
		elseif rush and G.dist(a, target) < 1.1 then
			u, v = 0, 0
		elseif rush and d < 20 and visible and p == target and G.dist(p, a) > 9 and not s.boss then
			u, v = G.unit(u + v * sign * 0.19, v - u * sign * 0.19)
		end
	end
	ctrl.x, ctrl.z = u, v
	ctrl.dash = a.dashCd <= 0 and rush and target ~= nil and G.dist(a, target) > 12 and s:random() < 0.115
end
return B
