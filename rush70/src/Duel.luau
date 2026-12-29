-- A single-client practice simulation. The display reads the same obstacles as the combat solver.
local M = if script then require(script.Parent.Motion) else require("./Motion")
local N = if script then require(script.Parent.Pursuit) else require("./Pursuit")
local T = if script then require(script.Parent.Tuning) else require("./Tuning")
local D = {}
D.__index = D
D.stepTime = 1 / 120

local function fighter(map, mode)
	local a = M.new(map, mode)
	a.maxHp, a.hp, a.ammo = T.Health, T.Health, T.Capacity
	a.cool, a.reload, a.quiet, a.regen = 0, 0, 0, false
	a.mx, a.mz, a.vx, a.vz = 0, 0, 0, 0
	a.wind, a.kick, a.flash, a.popup, a.damage = 0, 0, 0, 0, 0
	a.charge, a.push, a.cast, a.nextAttack, a.nextDodge, a.nextRetreat, a.dodgeUntil = 0, 0, 0, 0, 0, 0, 0
	a.spark = 0
	return a
end
function D:clearStats()
	local rows = {}
	for i = 1, 3 do
		rows[i] = {
			seconds = 0,
			shots = 0,
			hits = 0,
			dealt = 0,
			taken = 0,
			kills = 0,
			deaths = 0,
			casts = 0,
			pulses = 0,
			healing = 0,
			boxes = 0,
			killTime = 0,
		}
	end
	self.records[self.exercise] = rows
	self.stats = rows
end
function D:reset(exercise)
	self.exercise = exercise or self.exercise or T.DefaultExercise
	if not self.records[self.exercise] then
		self:clearStats()
	end
	self.stats = self.records[self.exercise]
	local mode = 1
	self.row = self.stats[self.difficulty]
	self.map.walls = {}
	self.byId = {}
	for _, template in self.layout.walls do
		if template.kind == "drill" and self.exercise ~= 4 then
			continue
		end
		local w = table.clone(template)
		if w.kind == "crate" or w.kind == "drill" then
			w.hp = T.CrateHP
		end
		self.byId[w.id] = w
		table.insert(self.map.walls, w)
	end
	self.graph = N.build(self.map)
	self.player = fighter(self.map, mode)
	self.bot = fighter(self.map, mode)
	self.bot.x, self.bot.z = 0, -15
	self.bot.yaw = math.pi
	if self.exercise == 5 then
		self.player.charge = 100
		self.player.z, self.bot.z = 5, -5
	end

	self.shots, self.events = {}, {}
	self.t, self.nextThink, self.wait, self.buffer, self.hitmark = 0, 0, 0, 0, 0
	self.phase = "ready"
	self.result = nil
end
function D:configure()
	self.map.speed, self.map.radius = T.MoveSpeed, T.Radius
	self.health = T.Health

	local key = T.key()
	self.profiles[key] = self.profiles[key] or {}
	self.records = self.profiles[key]
	self:reset()
end
function D.new(map)
	local s = setmetatable({ map = table.clone(map), layout = map, profiles = {}, difficulty = 2 }, D)
	s:configure()
	return s
end
-- Swept segment vs circle. Contacts behind the nearest wall never score.
local function impact(x, z, dx, dz, target, r)
	local u, v = target.x - x, target.z - z
	local c = u * u + v * v - r * r
	if c <= 0 then
		return 0
	end
	local dot = dx * u + dz * v
	local a = dx * dx + dz * dz
	local disc = dot * dot - a * c
	if dot <= 0 or disc < 0 or a < 1e-9 then
		return math.huge
	end
	return (dot - math.sqrt(disc)) / a
end
function D:trace(x, z, dx, dz, r, target)
	local wall, block = math.huge, nil
	for _, w in self.map.walls do
		local t = M.enter(w, x, z, dx, dz, r)
		if t and t < wall then
			wall, block = t, w
		end
	end
	local hit = impact(x, z, dx, dz, target, self.map.radius + r)
	if hit <= 1 and hit < wall then
		return hit, "hit"
	end
	if wall <= 1 then
		return wall, "wall", block
	end
	return 1, "range"
end

function D:guide()
	local a = self.player
	local dx, dz = math.sin(a.yaw) * T.Range, -math.cos(a.yaw) * T.Range
	local t, k = self:trace(a.x, a.z, dx, dz, T.BoltRadius, self.bot)
	return a.x + dx * t, a.z + dz * t, k
end
function D:event(kind, x, z, enemy, amount)
	table.insert(self.events, { kind = kind, x = x, y = 2.5, z = z, enemy = enemy, amount = amount })
end
function D:damage(enemy, amount, pulse)
	local a = enemy and self.bot or self.player
	local target = enemy and self.player or self.bot
	if target.hp <= 0 then
		return
	end
	local dealt = math.min(target.hp, amount)
	target.hp -= dealt
	target.quiet, target.regen = 0, false
	target.flash, target.popup, target.damage = 0.16, 0.45, math.ceil(dealt)
	self:event("hit", target.x, target.z, enemy, dealt)
	if not pulse then
		a.charge = math.min(100, a.charge + T.Charge)
	end
	local r = self.row
	if enemy then
		r.taken += dealt
		if target.hp == 0 then
			r.deaths += 1
		end
	else
		if pulse then
			r.pulses += 1
		else
			r.hits += 1
		end
		r.dealt += dealt
		self.hitmark = 0.15
		if target.hp == 0 then
			r.kills += 1
			r.killTime += self.t
		end
	end
end
function D:cast(enemy)
	local a = enemy and self.bot or self.player
	if a.hp <= 0 or a.charge < 100 or a.cast > 0 or a.push > 0 or self.phase == "ko" then
		return false
	end
	a.cast, a.heading, a.charge = T.PulseDelay, a.yaw, 0
	a.wind, a.quiet, a.regen = 0, 0, false
	a.mx, a.mz = 0, 0
	if not enemy then
		self.row.casts += 1
	end
	return true
end
local function pulse(s, a, b, enemy, dt)
	if a.cast <= 0 then
		return
	end
	a.cast = math.max(0, a.cast - dt)
	if a.cast > 1e-8 then
		return
	end
	a.cast = 0
	a.cool = math.max(a.cool, 0.16)
	a.quiet = 0
	local dx, dz = b.x - a.x, b.z - a.z
	local dist = math.sqrt(dx ^ 2 + dz ^ 2)
	s:event("pulse", a.x, a.z, enemy, a.heading)
	if
		dist > T.PulseRange
		or dist < 0.001
		or (dx * math.sin(a.heading) - dz * math.cos(a.heading)) / dist
			< math.cos(math.rad(T.PulseArc * 0.5)) - 1e-8
	then
		return
	end
	if not N.clear(s.map, a, b, 0) then
		return
	end
	s:damage(enemy, T.PulseDamage, true)
	b.push, b.kx, b.kz = T.PushTime, dx / dist, dz / dist
end
function D:fire(enemy, auto)
	local a = enemy and self.bot or self.player
	if a.cast > 0 or a.push > 0 or a.hp <= 0 or a.cool > 0 or a.ammo < 1 or self.phase == "ko" then
		return false
	end
	if auto then
		M.face(a, self.bot.x, self.bot.z)
	end
	a.ammo -= 1
	a.kick = 0.12
	a.cool = T.Interval
	a.quiet, a.regen = 0, false
	if not enemy then
		self.row.shots += 1
	end
	local x, z = math.sin(a.yaw), -math.cos(a.yaw)
	table.insert(self.shots, {
		x = a.x,
		y = 2.5,
		z = a.z,
		dx = x,
		dz = z,
		speed = T.BoltSpeed,
		left = T.Range,
		r = T.BoltRadius,
		damage = T.Damage,
		enemy = enemy,
	})
	self:event("muzzle", a.x + x * 2.98, a.z + z * 2.98, enemy)
	return true
end
local function recharge(a, dt, cfg)
	cfg = cfg or T
	for _, k in { "flash", "kick", "popup" } do
		a[k] = math.max(0, a[k] - dt)
	end
	-- Pause partial reload progress only for the post-shot interval.
	local available = math.max(0, dt - a.cool)
	a.cool = math.max(0, a.cool - dt)
	if a.ammo < cfg.Capacity then
		a.reload += available / cfg.Reload
		if a.reload >= 1 - 1e-9 then
			a.ammo += 1
			a.reload = if a.ammo == cfg.Capacity then 0 else math.max(0, a.reload - 1)
		end
	end
	a.quiet += dt
	a.regen = cfg.RegenRate > 0 and a.quiet >= cfg.RegenDelay and a.hp < a.maxHp
	if a.regen then
		a.hp = math.min(a.maxHp, a.hp + math.clamp(a.quiet - cfg.RegenDelay, 0, dt) * cfg.RegenRate)
	end
end
local function projectiles(s, dt)
	local p, b = s.player, s.bot
	for i = #s.shots, 1, -1 do
		local shot = s.shots[i]
		local target = shot.enemy and p or b
		local step = math.min(shot.left, shot.speed * dt)
		local dx, dz = shot.dx * step, shot.dz * step
		local t, kind, wall = s:trace(shot.x, shot.z, dx, dz, shot.r, target)
		shot.x += dx * t
		shot.z += dz * t
		shot.left -= step
		if kind == "range" and shot.left > 0 then
			continue
		end
		table.remove(s.shots, i)
		if kind == "hit" then
			s:damage(shot.enemy, shot.damage, false)
		elseif kind == "wall" then
			s:event("wall", shot.x, shot.z, shot.enemy)
			if wall.hp then
				wall.hp -= shot.damage
				if wall.hp <= 0 then
					s.byId[wall.id] = nil
					table.remove(s.map.walls, table.find(s.map.walls, wall))
					s.graph = N.build(s.map)
					s.nextThink = s.t
					s:event("break", wall.x, wall.z, shot.enemy)
					if not shot.enemy then
						s.row.boxes += 1
					end
				end
			end
		end
	end
	if p.hp <= 0 or b.hp <= 0 then
		s.phase = "ko"
		p.cast, b.cast = 0, 0
		s.wait = T.Respawn
		s.result = if p.hp <= 0
			then (if b.hp <= 0 then "동시 처치" else "다시 도전")
			else (if s.exercise == 3 or s.exercise == 4 then "봇 처치" else "표적 격파")
		table.clear(s.shots)
	end
end
local function separate(map, p, b)
	local x, z = b.x - p.x, b.z - p.z
	local d = math.sqrt(x * x + z * z)
	if d >= 2 * map.radius then
		return
	end
	if d < 0.001 then
		x, z, d = 1, 0, 1
	end
	local w = (map.radius * 2 - d) * 0.5
	local ax, az = x / d * w, z / d * w
	for _, a in { p, b } do
		local vx, vz = a.x, a.z
		local sign = a == p and -1 or 1
		a.x += sign * ax
		a.z += sign * az
		for _, wall in map.walls do
			local u = math.max(0, math.abs(a.x - wall.x) - wall.w / 2)
			local v = math.max(0, math.abs(a.z - wall.z) - wall.d / 2)
			if u * u + v * v < map.radius ^ 2 then
				a.x, a.z = vx, vz
				break
			end
		end
	end
end

local function motion(s, a, x, y, dt)
	if a.push > 0 then
		M.step(s.map, a, a.kx, -a.kz, math.min(dt, a.push), T.Push / T.PushTime)
		a.push = math.max(0, a.push - dt)
	else
		M.step(s.map, a, x, y, dt)
	end
end
function D:step(right, forward, held, tap, auto, usePulse)
	local dt = D.stepTime
	local p, b = self.player, self.bot
	self.hitmark = math.max(0, self.hitmark - dt)
	if self.phase == "ko" then
		self.wait -= dt
		if self.wait <= 0 then
			self:reset()
		end
		return
	end
	if self.phase == "ready" then
		if right == 0 and forward == 0 and not (tap or held or auto or (usePulse and p.charge == 100)) then
			return
		end
		self.phase = "live"
	end
	self.t += dt
	self.row.seconds += dt
	local before = p.hp
	recharge(p, dt)
	recharge(b, dt)
	self.row.healing += p.hp - before
	for _, a in { p, b } do
		a.spark -= dt
		if a.regen and a.spark <= 0 then
			self:event("heal", a.x, a.z, a == b)
			a.spark = 0.22
		end
	end
	if usePulse then
		self:cast(false)
	end
	local x, z = p.x, p.z
	motion(self, p, right, forward, dt)
	p.vx, p.vz = (p.x - x) / dt, (p.z - z) / dt
	if self.exercise == 3 or self.exercise == 4 then
		if self.t >= self.nextThink then
			N.think(self)
			self.nextThink = self.t + ({ 0.2, 0.10, 0.065 })[self.difficulty]
		end
		motion(self, b, b.mx, -b.mz, dt)
		separate(self.map, p, b)
	else
		if b.push > 0 then
			motion(self, b, 0, 0, dt)
		elseif self.exercise == 2 then
			if b.x >= 6 then
				b.direction = -1
			elseif b.x <= -6 then
				b.direction = 1
			end
			M.step(self.map, b, b.direction or 1, 0, dt, T.StrafeSpeed)
		else
			b.speed = 0
		end
		separate(self.map, p, b)
	end
	pulse(self, p, b, false, dt)
	pulse(self, b, p, true, dt)
	if tap or auto then
		self.buffer = 0.12
		self.quick = auto
	end
	if self.buffer > 0 or held then
		if self:fire(false, self.buffer > 0 and self.quick) then
			self.buffer = 0
		end
	end
	self.buffer = math.max(0, self.buffer - dt)
	if b.wind > 0 then
		b.wind -= dt
		if b.wind <= 0 then
			self:fire(true, false)
		end
	end
	projectiles(self, dt)
end
D.fighter, D.recharge, D.impact = fighter, recharge, impact
return D
