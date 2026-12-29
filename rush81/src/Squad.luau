-- One authoritative six-slot arena. Coordinates and shot sweeps use studs.
local D = if script then require(script.Parent.Duel) else require("./Duel")
local M = if script then require(script.Parent.Motion) else require("./Motion")
local N = if script then require(script.Parent.Pursuit) else require("./Pursuit")
local L = if script then require(script.Parent.Yard) else require("./Yard")
local G = if script then require(script.Parent.Gems) else require("./Gems")
local R = if script then require(script.Parent.Roles) else require("./Roles")
local T = if script then require(script.Parent.Tuning) else require("./Tuning")
local S = { dt = D.stepTime }
S.__index = S
local function dist(a, b)
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end
local function spawn(s, i, shield)
	local a = D.fighter(s.map, 1)
	a.id, a.team, a.role = i, i <= 3 and 1 or 2, (i - 1) % 3 + 1
	local c = s.config[a.role]
	a.cfg = c
	a.gems = 0
	a.x, a.z = R.spawn(i)
	a.yaw = a.team == 1 and 0 or math.pi
	a.hp, a.maxHp, a.ammo = c.Health, c.Health, c.Capacity
	a.dead, a.shield, a.reveal, a.think, a.buffer = 0, shield, 0, s.t + i * 0.013, 0
	s.units[i] = a
	return a
end
function S:reset()
	self.map = table.clone(L)
	self.map.walls = {}
	self.byId = {}
	for _, template in L.walls do
		if template.kind == "drill" then
			continue
		end
		local w = table.clone(template)
		if w.kind == "crate" then
			w.hp = T.CrateHP
		end
		table.insert(self.map.walls, w)
		self.byId[w.id] = w
	end
	self.graph = N.build(self.map)
	self.units, self.events, self.shots, self.score = {}, {}, {}, { 0, 0 }
	self.t, self.serial, self.live = 0, 0, false
	G.reset(self)
	self.stats = {}
	for i = 1, 6 do
		spawn(self, i, 0)
		self.stats[i] = {
			shots = 0,
			hits = 0,
			kills = 0,
			deaths = 0,
			casts = 0,
			pulses = 0,
			dealt = 0,
			taken = 0,
			healing = 0,
			boxes = 0,
		}
	end
end
function S.new()
	local s = setmetatable({ config = table.clone(R.defaults), difficulty = 2 }, S)
	s:reset()
	return s
end
function S:seen(team, a)
	if a.team == team or a.hp <= 0 then
		return true
	end
	local concealed = R.bush(a) and a.reveal <= 0
	for _, b in self.units do
		if b.team == team and b.hp > 0 and (not concealed or dist(a, b) <= 9) and N.clear(self.map, a, b, 0) then
			return true
		end
	end
	return false
end
function S:target(a, bot)
	local best, cost = nil, math.huge
	for _, b in self.units do
		if b.hp <= 0 or b.team == a.team or b.shield > 0 or not self:seen(a.team, b) then
			continue
		end
		local d = dist(a, b)
		local visible = N.clear(self.map, a, b, a.cfg.BoltRadius)
		if not bot and (not visible or d > a.cfg.Range + b.cfg.Radius) then
			continue
		end
		local value = d
		if bot then
			value += visible and 0 or 21
			if self.difficulty > 1 then
				value += b.hp / b.maxHp * 8
				-- Prefer finishing a teammate's nearby target, spread across lanes at range.
				for _, mate in self.units do
					if mate ~= a and mate.team == a.team and mate.hp > 0 and mate.targetId == b.id then
						value += d < 32 and -4 or 8
					end
				end
			end
		end
		if value < cost then
			cost, best = value, b
		end
	end
	return best
end
function S:event(kind, a, x, z, angle)
	table.insert(
		self.events,
		{ kind = kind, x = x or a.x, z = z or a.z, y = 2.5, team = a.team, amount = angle or 0, id = a.id }
	)
end
function S:hit(a, b, damage, group)
	if a.team == b.team or b.hp <= 0 or b.shield > 0 or group.victims[b.id] then
		return
	end
	group.victims[b.id] = true
	local stat = self.stats[a.id]
	local dealt = math.min(damage, b.hp)
	b.hp -= dealt
	b.flash, b.popup, b.damage, b.quiet, b.regen, b.reveal = 0.16, 0.45, math.ceil(dealt), 0, false, 1
	self:event("hit", b)
	stat.dealt += dealt
	self.stats[b.id].taken += dealt
	if not group.scored then
		if group.ult then
			stat.pulses += 1
		else
			stat.hits += 1
			if a.hp > 0 then
				a.charge = math.min(100, a.charge + T.Charge)
			end
		end
		group.scored = true
	end
	if b.hp == 0 then
		b.dead, b.cast, b.wind, b.charge = T.Respawn, 0, 0, 0
		G.drop(self,b)
		self.score[a.team] += 1
		stat.kills += 1
		self.stats[b.id].deaths += 1
		self:event("ko", b)
	end
end
function S:wall(a, w, amount, group)
	if not w.hp or group.victims[w.id] then
		return
	end
	group.victims[w.id] = true
	w.hp -= amount
	if w.hp > 0 then
		return
	end
	self.stats[a.id].boxes += 1
	self.byId[w.id] = nil
	table.remove(self.map.walls, table.find(self.map.walls, w))
	self.dirty = true
	self:event("break", a, w.x, w.z)
end
local function launch(s, a, heading, group)
	local c = a.cfg
	s.serial += 1
	table.insert(s.shots, {
		id = s.serial,
		x = a.x,
		z = a.z,
		dx = math.sin(heading),
		dz = -math.cos(heading),
		owner = a,
		speed = group.ult and 110 or c.BoltSpeed,
		left = group.ult and 72 or c.Range,
		r = group.ult and 1.05 or c.BoltRadius,
		damage = group.ult and 72 or c.Damage,
		group = group,
	})
end
function S:fire(a, auto)
	if a.hp <= 0 or a.cast > 0 or a.push > 0 or a.cool > 0 or a.ammo < 1 then
		return false
	end
	if auto then
		local b = self:target(a, false)
		if not b then
			return false
		end
		M.face(a, b.x, b.z)
	end
	a.ammo -= 1
	a.shield, a.kick, a.cool, a.quiet, a.regen, a.reveal = 0, 0.12, a.cfg.Interval, 0, false, 1
	self.stats[a.id].shots += 1
	local group = { victims = {} }
	local n = a.role == 2 and 2 or 0
	for j = -n, n do
		launch(self, a, a.yaw + math.rad(j * 10), group)
	end
	self:event("muzzle", a, a.x + math.sin(a.yaw) * 3, a.z - math.cos(a.yaw) * 3)
	return true
end
function S:cast(a, quick)
	if a.hp <= 0 or a.charge < 100 or a.cast > 0 or a.push > 0 then
		return
	end
	if quick then
		local b = self:target(a, false)
		if b then
			M.face(a, b.x, b.z)
		end
	end
	a.charge, a.heading, a.cast, a.wind, a.shield, a.reveal = 0, a.yaw, T.PulseDelay, 0, 0, 1
	a.quiet, a.regen, a.mx, a.mz = 0, false, 0, 0
	self.stats[a.id].casts += 1
end
local function ultimate(s, a)
	local group = { ult = true, victims = {} }
	a.cool, a.quiet = math.max(a.cool, 0.16), 0
	if a.role == 3 then
		launch(s, a, a.heading, group)
		s:event("muzzle", a)
		return
	end
	local tank = a.role == 2
	s:event(tank and "shock" or "pulse", a, nil, nil, a.heading)
	for _, b in s.units do
		local d = dist(a, b)
		if b.team == a.team or b.hp <= 0 or b.shield > 0 or d < 0.001 or d > (tank and 15 or T.PulseRange) then
			continue
		end
		local x, z = (b.x - a.x) / d, (b.z - a.z) / d
		if
			not tank
			and x * math.sin(a.heading) - z * math.cos(a.heading) < math.cos(math.rad(T.PulseArc / 2)) - 1e-8
		then
			continue
		end
		if N.clear(s.map, a, b, 0) then
			s:hit(a, b, tank and 55 or T.PulseDamage, group)
			b.push, b.kx, b.kz, b.force = T.PushTime, x, z, tank and 7 or T.Push
		end
	end
	if tank then
		local list = {}
		for _, w in s.map.walls do
			if w.hp and dist(a, w) <= 15 then
				local blocked = false
				for _, other in s.map.walls do
					if other ~= w and M.enter(other, a.x, a.z, w.x - a.x, w.z - a.z, 0) then
						blocked = true
						break
					end
				end
				if not blocked then
					table.insert(list, w)
				end
			end
		end
		for _, w in list do
			s:wall(a, w, 55, group)
		end
	end
end
local function fly(s, dt)
	for i = #s.shots, 1, -1 do
		local q = s.shots[i]
		local length = math.min(q.left, q.speed * dt)
		local dx, dz = q.dx * length, q.dz * length
		local limit, block, target = math.huge, nil, nil
		for _, w in s.map.walls do
			local t = M.enter(w, q.x, q.z, dx, dz, q.r)
			if t and t < limit then
				limit, block = t, w
			end
		end
		for _, b in s.units do
			if b.team == q.owner.team or b.hp <= 0 or q.group.victims[b.id] then
				continue
			end
			local t = D.impact(q.x, q.z, dx, dz, b, b.cfg.Radius + q.r)
			if t <= 1 and t < limit then
				if q.group.ult then
					s:hit(q.owner, b, q.damage, q.group)
				else
					limit, target = t, b
				end
			end
		end
		q.x += dx * math.min(1, limit)
		q.z += dz * math.min(1, limit)
		q.left -= length
		if target then
			s:hit(q.owner, target, q.damage, q.group)
		elseif block then
			s:event("wall", q.owner, q.x, q.z)
			s:wall(q.owner, block, q.damage, q.group)
		elseif q.left > 0 then
			continue
		end
		table.remove(s.shots, i)
	end
	if s.dirty then
		s.graph = N.build(s.map)
		s.dirty = false
	end
end
local function steer(s, a, b, hide)
	s.map.radius = a.cfg.Radius
	local p = N.next(s.map, s.graph, a, b, hide)
	local r = math.max(1, dist(a, p))
	a.mx, a.mz = (p.x - a.x) / r, (p.z - a.z) / r
end
local function think(s, a)
	local level = s.difficulty
	local c = a.cfg
	local b = s:target(a, true)
	a.targetId = b and b.id
	if not b then
		local sign = a.team == 1 and 1 or -1
		local waypoints = {
			{ x = ({ 0, -24, 24 })[a.role] * sign, z = 0 },
			{ x = 0, z = -24 * sign },
			{ x = -30 * sign, z = -12 * sign },
			{ x = 24 * sign, z = 6 * sign },
		}
		a.patrol = a.patrol or 1
		local dest = waypoints[a.patrol]
		if dist(a, dest) < 3 then
			a.patrol = a.patrol % #waypoints + 1
		end
		steer(s, a, dest, false)
		return
	end
	local d = math.max(0.01, dist(a, b))
	local x, z = (b.x - a.x) / d, (b.z - a.z) / d
	local visible = N.clear(s.map, a, b, c.BoltRadius)
	if level > 1 and (a.hp < a.maxHp * 0.28 or a.ammo == 0) and b.hp > c.Damage and d < 28 then
		steer(s, a, b, true)
		return
	end
	local wind = a.charge == 100 and a.role == 1
	local desired = wind and 9 or c.Range * ({ 0.5, 0.58, 0.71 })[a.role]
	local breach = false
	if not visible and d < c.Range and level == 3 then
		local min = 2
		for _, w in s.map.walls do
			local t = M.enter(w, a.x, a.z, b.x - a.x, b.z - a.z, c.BoltRadius)
			if t and t < min then
				min, breach = t, w.hp ~= nil
			end
		end
	end
	if not visible and not breach or d > c.Range * 0.93 then
		steer(s, a, b, false)
		M.face(a, b.x, b.z)
		return
	end
	local approach = math.clamp((d - desired) / 7, -0.75, 1)
	local strafe = level == 1 and 0 or math.sin(s.t * 2.7 + a.id * 1.3) * 0.76
	a.mx, a.mz = x * approach - z * strafe, z * approach + x * strafe
	if visible and a.charge == 100 and d <= ({ 12, 15, 65 })[a.role] then
		M.face(a, b.x, b.z)
		s:cast(a)
		return
	end
	if a.ammo > 0 and a.cool <= 0 and s.t >= a.nextAttack then
		local delay = ({ 0.44, 0.26, 0.16 })[level]
		local lead = level == 3 and math.min(0.62, delay + d / c.BoltSpeed) * 0.88 or 0
		a.yaw = math.atan2(b.x - a.x + b.vx * lead, a.z - b.z - b.vz * lead)
			+ math.sin(s.t * 5 + a.id) * ({ 0.16, 0.078, 0.025 })[level]
		a.wind = delay
		a.nextAttack = s.t + ({ 1.38, 0.77, 0.56 })[level]
	else
		M.face(a, b.x, b.z)
	end
end
local function displace(s, a, x, z, step)
	local speed, walk = a.speed, a.walk
	s.map.radius = a.cfg.Radius
	M.step(s.map, a, x, -z, 0.1, step * 10)
	a.speed, a.walk = speed, walk
end
local function separate(s)
	for i, a in s.units do
		if a.hp <= 0 then
			continue
		end
		for j = i + 1, 6 do
			local b = s.units[j]
			if b.hp <= 0 then
				continue
			end
			local d = dist(a, b)
			local overlap = a.cfg.Radius + b.cfg.Radius - d
			if overlap <= 0.0001 then
				continue
			end
			local x, z = 1, 0
			if d > 0.0001 then
				x, z = (b.x - a.x) / d, (b.z - a.z) / d
			end
			displace(s, a, -x, -z, overlap / 2)
			displace(s, b, x, z, overlap / 2)
		end
	end
end
function S:step(inputs)
	if self.winner then return end
	self.inputs = inputs
	local dt = S.dt
	self.t += dt
	for i, a in self.units do
		if a.hp <= 0 then
			a.dead -= dt
			if a.dead <= 0 then
				spawn(self, i, 2)
			end
			continue
		end
		local before = a.hp
		D.recharge(a, dt, a.cfg)
		self.stats[i].healing += a.hp - before
		a.spark -= dt
		if a.regen and a.spark <= 0 then
			self:event("heal", a)
			a.spark = 0.25
		end
		a.shield = math.max(0, a.shield - dt)
		a.reveal = math.max(0, a.reveal - dt)
		local input = inputs[i]
		if input then
			a.mx, a.mz, a.yaw = input.x, -input.f, input.yaw
			a.wind = 0
			if input.special then
				self:cast(a, input.quick)
			end
			if input.tap or input.auto then
				a.buffer, a.quick = 0.12, input.auto
			end
		elseif self.t >= a.think and a.push <= 0 and a.cast <= 0 and a.wind <= 0 then
			think(self, a)
			local goal = G.goal(self,a)
			if goal then steer(self,a,goal,false) end
			a.think = self.t + ({ 0.2, 0.10, 0.075 })[self.difficulty]
		end
		local x, z = a.x, a.z
		self.map.radius = a.cfg.Radius
		if a.push > 0 then
			M.step(self.map, a, a.kx, -a.kz, math.min(dt, a.push), a.force / T.PushTime)
			a.push = math.max(0, a.push - dt)
		else
			M.step(self.map, a, a.mx, -a.mz, dt, a.cfg.MoveSpeed)
		end
		a.vx, a.vz = (a.x - x) / dt, (a.z - z) / dt
		if a.cast > 0 then
			a.cast -= dt
			if a.cast <= 1e-8 then
				a.cast = 0
				ultimate(self, a)
			end
		elseif input then
			if (a.buffer > 0 or input.held) and self:fire(a, a.buffer > 0 and a.quick) then
				a.buffer = 0
			end
			a.buffer = math.max(0, a.buffer - dt)
		elseif a.wind > 0 then
			a.wind -= dt
			if a.wind <= 0 then
				a.wind = 0
				self:fire(a, false)
			end
		end
	end
	separate(self)
	fly(self, dt)
	G.step(self,dt)
end
return S
