-- A single-client practice simulation. All views share projectile speed, collision and damage.
local M = if script then require(script.Parent.Motion) else require("./Motion")
local N = if script then require(script.Parent.Pursuit) else require("./Pursuit")
local B = if script then require(script.Parent.Ballistics) else require("./Ballistics")
local D = {}
D.__index = D
D.stepTime = 1 / 60
D.capacity = 4
D.health = 120
D.range = 46
local function fighter(map, mode)
	local a = M.new(map, mode)
	a.maxHp = D.health
	a.hp = D.health
	a.ammo = D.capacity
	a.cool = 0
	a.reload = 0
	a.energy = 40
	a.mx, a.mz, a.vx, a.vz = 0, 0, 0, 0
	a.wind = 0
	a.kick = 0
	a.flash = 0
	a.popup = 0
	a.damage = 0
	return a
end
function D:clearStats()
	self.stats = {}
	for i = 1, 3 do
		self.stats[i] = { seconds = 0, shots = 0, hits = 0, dealt = 0, taken = 0, kills = 0, deaths = 0 }
	end
end
function D:reset()
	local mode = self.player and self.player.mode or 1
	self.player = fighter(self.map, mode)
	self.bot = fighter(self.map, 1)
	self.bot.x, self.bot.z = 0, 9
	self.bot.yaw = math.pi
	self.shots = {}
	self.events = {}
	self.t = 0
	self.nextThink = 0
	self.phase = "ready"
	self.wait = 0
	self.buffer = 0
	self.hitmark = 0
	self.result = nil
end
function D.new(map)
	local self = setmetatable({ map = map, graph = N.build(map) }, D)
	self:clearStats()
	self:reset()
	return self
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
	local wall = math.huge
	for _, w in self.map.walls do
		local t = M.enter(w, x, z, dx, dz, r)
		if t and t < wall then
			wall = t
		end
	end
	local hit = impact(x, z, dx, dz, target, self.map.radius + r)
	if hit <= 1 and hit < wall then
		return hit, "hit"
	end
	if wall <= 1 then
		return wall, "wall"
	end
	return 1, "range"
end
function D:aim()
	local a = self.player
	-- Aspect only changes the top-down pose, not the shoulder center ray.
	return B.aim(self.map, self.bot, a, M.camera(a, 1), D.range)
end
function D:guide()
	local a = self.player
	if a.mode == 3 then
		local x, y, z, focus = self:aim()
		local t, kind =
			B.trace(self.map, self.bot, a.x, 2, a.z, x * D.range, y * D.range, z * D.range, 0.36, false)
		local d = t * D.range
		return a.x + x * d,
			a.z + z * d,
			kind,
			math.atan2(x, -z),
			math.asin(y),
			d,
			focus == "hit" and kind == "wall"
	end
	local yaw = a.yaw
	local dx, dz = math.sin(yaw) * D.range, -math.cos(yaw) * D.range
	local t, kind = self:trace(a.x, a.z, dx, dz, 0.36, self.bot)
	return a.x + dx * t, a.z + dz * t, kind, yaw, 0, D.range * t, false
end
function D:event(k, x, z, enemy, big, amount, y)
	table.insert(self.events, { kind = k, x = x, y = y or 2, z = z, enemy = enemy, big = big, amount = amount })
end
function D:fire(enemy, big)
	local a = enemy and self.bot or self.player
	if big then
		if a.energy < 100 then
			return false
		end
		a.energy = 0
	elseif a.cool > 0 or a.ammo < 1 then
		return false
	else
		a.ammo -= 1
	end
	local mode = self.player.mode
	a.kick = 0.12
	a.cool = enemy and 0.54 or big and 0.36 or 0.245
	if not enemy then
		self.stats[mode].shots += 1
	end
	local spatial = not enemy and mode == 3
	local x, y, z = math.sin(a.yaw), 0, -math.cos(a.yaw)
	if spatial then
		x, y, z = self:aim()
	end
	local speed = enemy and 41 or big and 80 or 62
	table.insert(self.shots, {
		x = a.x,
		y = 2,
		dy = y,
		spatial = spatial,
		z = a.z,
		dx = x,
		dz = z,
		speed = speed,
		left = D.range,
		r = big and 0.82 or 0.36,
		damage = enemy and 16 or big and 44 or 22,
		enemy = enemy,
		big = big,
		mode = mode,
	})
	local barrel = 1.28
	if spatial then
		local clearance = B.trace(self.map, self.bot, a.x, 2, a.z, x * 1.67, y * 1.67, z * 1.67, 0, false)
		barrel = 1.67 * clearance
	end
	self:event("muzzle", a.x + x * barrel, a.z + z * barrel, enemy, big, nil, 2 + y * barrel)
	return true
end
local function recharge(a, dt, enemy)
	for _, k in { "cool", "flash", "kick", "popup" } do
		a[k] = math.max(0, a[k] - dt)
	end
	if a.ammo < D.capacity then
		a.reload += dt / (enemy and 1.2 or 0.82)
		if a.reload >= 1 then
			a.ammo += 1
			a.reload = a.ammo == D.capacity and 0 or a.reload - 1
		end
	end
	if not enemy then
		a.energy = math.min(100, a.energy + dt * 5)
	end
end
local function projectiles(s, dt)
	local p, b = s.player, s.bot
	for i = #s.shots, 1, -1 do
		local shot = s.shots[i]
		local target = shot.enemy and p or b
		local step = math.min(shot.left, shot.speed * dt)
		local dx, dz = shot.dx * step, shot.dz * step
		local t, kind
		if shot.spatial then
			local dy = shot.dy * step
			t, kind = B.trace(s.map, target, shot.x, shot.y, shot.z, dx, dy, dz, shot.r, false)
			shot.y += dy * t
		else
			t, kind = s:trace(shot.x, shot.z, dx, dz, shot.r, target)
		end
		shot.x += t * dx
		shot.z += t * dz
		shot.left -= step
		if kind == "range" and shot.left > 0 then
			continue
		end
		table.remove(s.shots, i)
		if kind == "hit" and target.hp > 0 then
			local amount = math.min(target.hp, shot.damage)
			target.hp -= amount
			target.flash = 0.16
			target.popup = 0.35
			target.damage = amount
			if shot.enemy then
				local row = s.stats[p.mode]
				row.taken += amount
				if target.hp == 0 then
					row.deaths += 1
				end
			else
				local row = s.stats[shot.mode]
				row.hits += 1
				row.dealt += amount
				if target.hp == 0 then
					row.kills += 1
				end
				s.hitmark = 0.15
				if not shot.big then
					p.energy = math.min(100, p.energy + 15)
				end
			end
			s:event("hit", shot.x, shot.z, shot.enemy, shot.big, amount, shot.y)
		elseif kind == "wall" or kind == "floor" then
			s:event("wall", shot.x, shot.z, shot.enemy, shot.big, nil, shot.y)
		end
	end
	if p.hp <= 0 or b.hp <= 0 then
		s.phase = "ko"
		s.wait = 1.75
		s.result = p.hp <= 0 and (b.hp <= 0 and "동시 처치" or "다시 도전") or "봇 처치"
		if b.hp <= 0 then
			s:event("ko", b.x, b.z, false, true)
		end
		if p.hp <= 0 then
			s:event("ko", p.x, p.z, true, true)
		end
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
function D:step(right, forward, held, tap, skill)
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
		if right == 0 and forward == 0 and not (tap or held) then
			return
		end
		self.phase = "live"
	end
	self.t += dt
	self.stats[p.mode].seconds += dt
	recharge(p, dt, false)
	recharge(b, dt, true)
	local x, z = p.x, p.z
	M.step(self.map, p, right, forward, dt)
	p.vx, p.vz = (p.x - x) / dt, (p.z - z) / dt
	if self.t >= self.nextThink then
		N.think(self)
		self.nextThink = self.t + 0.11
	end
	M.step(self.map, b, b.mx, -b.mz, dt)
	separate(self.map, p, b)
	if tap then
		self.buffer = 0.14
	end
	if skill and self:fire(false, true) then
		self.buffer = 0
	elseif (held or self.buffer > 0) and self:fire(false, false) then
		self.buffer = 0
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
return D
