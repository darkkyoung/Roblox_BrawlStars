local C = if script then require(game.ReplicatedStorage.Rush.Catalog) else require("../shared/Catalog")
local F = if script then require(game.ReplicatedStorage.Rush.Fields) else require("../shared/Fields")
local G = if script then require(game.ReplicatedStorage.Rush.Geo) else require("../shared/Geo")
local R = if script then require(script.Parent.Rules) else require("./Rules")
local Bots = if script then require(script.Parent.Bots) else require("./Bots")
local Nav = if script then require(script.Parent.Nav) else require("./Nav")
local S = {}
S.__index = S
local function down(a)
	return a.hp <= 0
end
function S:random()
	self.seed = (self.seed * 48271) % 2147483647
	return self.seed / 2147483647
end
function S:key()
	self.seq += 1
	return self.seq
end
function S:effect(kind, x, z, team, n)
	if #self.fx < 48 then
		table.insert(self.fx, { kind, x, z, team, n or 0 })
	end
end
function S:pickup(x, z, kind, ttl)
	table.insert(self.items, { id = self:key(), kind = kind, x = x, z = z, ttl = ttl })
end
function S:spawn(a)
	local x, z = F.spawn(self.map, a.i, a.team)
	a.x, a.z = x, z
	G.move(self.map, a, 0, 0, C.radius)
	a.vx, a.vz = 0, 0
	a.ax, a.az = G.unit(-a.x, -a.z)
	a.hp = a.max
	a.ammo = C.heroes[a.hero].ammo
	a.reload = 0
	a.delay = 0
	a.spin = 0
	a.dash = 0
	a.dashCd = 0
	a.shield = 0
	a.haste = 0
	a.slow = 0
	a.rest = 0
	a.carry = 0
	a.invuln = 1.35
	a.respawn = 0
	a.think = self:random() * 0.18
	a.blink = 0
	a.input = { x = 0, z = 0, ax = a.ax, az = a.az, dist = 26, fire = false }
end
function S:resetRound(wait)
	self.freeze = wait
	table.clear(self.shots)
	table.clear(self.blasts)
	for _, a in self.actors do
		self:spawn(a)
	end
end
function S.new(id, humans, seed)
	local s = setmetatable({
		id = id,
		mode = C.modes[id],
		seed = seed or 12,
		map = F.get(id),
		t = 0,
		round = 1,
		roundTime = 0,
		freeze = 3,
		finished = false,
		seq = 0,
		scores = { 0, 0 },
		actors = {},
		shots = {},
		blasts = {},
		items = {},
		fx = {},
	}, S)
	s.nodes = Nav.get(s.map)
	for i = 1, s.mode.n do
		local h = humans and humans[i]
		local k = h and h.hero or 1 + ((i - 1 + math.floor(s.seed / 23)) % #C.heroes)
		local a = {
			i = i,
			team = C.team(id, i),
			hero = k,
			bot = not h,
			name = h and h.name or C.botNames[i],
			paint = h and h.paint or 1,
			max = C.heroes[k].hp,
			energy = 38,
			kills = 0,
			deaths = 0,
			obj = 0,
			damage = 0,
			bonus = 0,
		}
		s:spawn(a)
		s.actors[i] = a
	end
	R.init(s)
	return s
end
function S:finish(winner, reason)
	if self.finished then
		return
	end
	self.finished = true
	self.winner = winner
	self.reason = reason
end
function S:timeout()
	if self.id == "boss" then
		self:finish(2, "시간 초과")
		return
	end
	local diff = self.scores[1] - self.scores[2]
	self:finish(
		math.abs(diff) < 0.001 and 0 or diff > 0 and 1 or 2,
		self.id == "squad" and "라운드 종료" or "시간 종료"
	)
end
function S:score(team, n, a)
	if self.finished then
		return
	end
	self.scores[team] = math.min(self.scores[team] + n, self.mode.limit)
	if a then
		if self.id ~= "clash" then
			a.obj += n
		end
		self:effect("score", a.x, a.z, team, n)
	end
	if self.scores[team] >= self.mode.limit - 0.00001 then
		self:finish(team, "목표 달성")
	end
end
function S:heal(a, n)
	if a.hp <= 0 or a.hp == a.max then
		return
	end
	local d = math.min(a.max - a.hp, n)
	a.hp += d
	if d > 2 then
		self:effect("heal", a.x, a.z, a.team, math.round(d))
	end
end
function S:hurt(a, n, owner, storm)
	if self.finished or a.hp <= 0 or (a.invuln > 0 and not storm) then
		return
	end
	if not storm and not self.boss then
		-- Larger survival health budget while scavenging, full pressure in the last circle.
		local scale = if self.map.island
			then 0.22 + 0.7 * math.min(1, self.t / 70)
			elseif self.id == "squad" then 0.68
			else 0.86
		n *= scale
	end
	if a.shield > 0 and not storm then
		n *= 0.4
	end
	n = math.min(n, a.hp)
	a.hp -= n
	a.rest = 0
	a.blink = 0.09
	if owner then
		owner.damage += n
		owner.energy = math.min(100, owner.energy + n * 0.47)
	end
	if not storm then
		self:effect("hit", a.x, a.z, a.team, math.floor(n + 0.5))
	end
	if a.hp <= 0 then
		a.deaths += 1
		a.respawn = (self.storm and -1 or self.boss and 5 or 3)
		a.vx, a.vz = 0, 0
		R.kill(self, a, owner)
		self:effect("ko", a.x, a.z, a.team, 5)
	end
end
function S:damageBoss(owner, n)
	if self.finished or not self.boss or self.boss.hp <= 0 then
		return
	end
	local b = self.boss
	n = math.min(n, b.hp)
	b.hp -= n
	owner.damage += n
	owner.energy = math.min(100, owner.energy + n * 0.31)
	self:effect("hit", b.x, b.z, 2, math.round(n))
	if b.hp <= 0 then
		self:finish(1, "하역장 탈환")
	end
end
function S:shot(a, x, z, n, speed, range, kind, r)
	local src = a or self.boss
	table.insert(self.shots, {
		id = self:key(),
		x = src.x,
		z = src.z,
		vx = x * speed,
		vz = z * speed,
		life = range / speed,
		team = a and a.team or 0,
		owner = a and a.i or 0,
		amount = n,
		r = r or 0.7,
		kind = kind or "shot",
		hit = {},
	})
end
function S:blast(a, x, z, r, t, n, dx, dz)
	table.insert(self.blasts, {
		id = self:key(),
		x = x,
		z = z,
		dx = dx or 0,
		dz = dz or 0,
		r = r,
		left = t,
		life = t,
		damage = n,
		owner = a and a.i or 0,
		team = a and a.team or 0,
		ox = a and a.x or x,
		oz = a and a.z or z,
	})
end
local function blastStep(s, dt)
	for i = #s.blasts, 1, -1 do
		local b = s.blasts[i]
		b.left -= dt
		if b.left > 0 then
			continue
		end
		local a = s.actors[b.owner]
		for _, p in s.actors do
			if p.hp <= 0 or b.team == p.team then
				continue
			end
			local x, z = G.closest(p.x, p.z, b.x, b.z, b.x + b.dx, b.z + b.dz)
			if G.len(p.x - x, p.z - z) <= b.r + 0.65 then
				s:hurt(p, b.damage, a)
				if a and a.hero == 3 then
					p.slow = 1.7
				end
			end
		end
		if a and s.boss and G.dist(s.boss, b) < b.r + 5 then
			s:damageBoss(a, b.damage)
		end
		s:effect("burst", b.x, b.z, b.team, b.r)
		if b.dx ~= 0 or b.dz ~= 0 then
			for j = 1, 6 do
				s:effect("burst", b.x + b.dx * j / 7, b.z + b.dz * j / 7, b.team, b.r)
			end
		end
		table.remove(s.blasts, i)
	end
end
local function shotStep(s, dt)
	for i = #s.shots, 1, -1 do
		local b = s.shots[i]
		local dx, dz = b.vx * math.min(dt, b.life), b.vz * math.min(dt, b.life)
		local wall = G.wall(s.map, b.x, b.z, dx, dz, b.r * 0.68)
		local t = math.min(1, wall)
		local target = nil
		local owner = s.actors[b.owner]
		local pierce = b.kind == "pierce"
		for _, p in s.actors do
			if p.hp <= 0 or p.i == b.owner or b.hit[p.i] then
				continue
			end
			if p.team == b.team and (b.kind ~= "aid" or p.hp == p.max) then
				continue
			end
			local impact = G.hitCircle(b.x, b.z, dx, dz, p, b.r + C.radius)
			if impact <= t then
				if pierce then
					s:hurt(p, b.amount, owner)
					b.hit[p.i] = true
				else
					target = p
					t = impact
				end
			end
		end
		if s.boss and owner and G.hitCircle(b.x, b.z, dx, dz, s.boss, 5.5 + b.r) <= t then
			s:damageBoss(owner, b.amount)
			table.remove(s.shots, i)
			continue
		end
		b.x += dx * t
		b.z += dz * t
		b.life -= dt
		if target then
			if target.team == b.team then
				s:heal(target, 18)
			else
				s:hurt(target, b.amount, owner)
			end
		elseif wall <= 1 then
			s:effect("spark", b.x, b.z, b.team, 1.2)
		end
		if target or wall <= 1 or b.life <= 0 or math.abs(b.x) > s.map.w or math.abs(b.z) > s.map.h then
			table.remove(s.shots, i)
		end
	end
end
local function spread(s, a, count, theta, damage, vel, range, rad)
	local phi = math.atan2(a.az, a.ax)
	for k = 1, count do
		local angle = phi + theta * (k - (count + 1) * 0.5)
		s:shot(a, math.cos(angle), math.sin(angle), damage, vel, range, "shot", rad)
	end
end
local function dash(a, x, z, length)
	a.dash = length / 60
	a.dx, a.dz = x, z
end
local function special(s, a)
	local k = a.hero
	a.energy = 0
	a.delay = 0.25
	a.rest = 0
	a.invuln = 0
	s:effect("charge", a.x, a.z, a.team, 5)
	if k == 1 then
		spread(s, a, 5, 0.22, 23, 55, 33, 1)
		dash(a, a.ax, a.az, 7)
	elseif k == 2 or k == 4 then
		local r = k == 2 and 16 or 26
		s:effect("wave", a.x, a.z, a.team, r)
		for _, p in s.actors do
			if p.team == a.team and G.dist(a, p) <= r and p.hp > 0 then
				s:heal(p, k == 2 and 28 or 70)
				p.shield = math.max(p.shield, k == 2 and 3.8 or 1)
			end
		end
	elseif k == 3 then
		dash(a, a.ax, a.az, 13)
		a.spin = 0.32
		s:blast(a, a.x, a.z, 8, 0.08, 37)
	elseif k == 5 then
		local d = math.clamp(a.input.dist, 2, 37)
		for i = 1, 4 do
			local x = a.x + a.ax * d + math.cos(i * math.pi / 2) * 3
			local z = a.z + a.az * d + math.sin(i * math.pi / 2) * 3
			s:blast(a, x, z, 8, 0.45 + i * 0.31, 32)
		end
	else
		s:shot(a, a.ax, a.az, 96, 96, 71, "pierce", 1.85)
	end
end
local function normal(s, a, h)
	if a.delay > 0 then
		return
	end
	if s.ball and a.carry > 0 then
		R.kick(s, a, 70)
		return
	end
	if a.ammo <= 0 then
		return
	end
	a.ammo -= 1
	a.delay = h.cd
	a.rest = 0
	a.invuln = 0
	local damage = h.damage * (1 + 0.12 * a.bonus)
	if a.hero == 5 then
		local d = math.clamp(a.input.dist, 1, h.range)
		s:blast(a, a.x + a.ax * d, a.z + a.az * d, 6.7, 0.26 + d / 75, damage)
	elseif a.hero == 2 then
		spread(s, a, 4, 0.215, damage, h.vel, h.range, 0.91)
	else
		s:shot(a, a.ax, a.az, damage, h.vel, h.range, a.hero == 4 and "aid" or "shot", a.hero == 6 and 0.89 or 0.72)
	end
end
local function move(s, a, dt)
	local h = C.heroes[a.hero]
	local ctrl = a.input
	for _, k in { "delay", "invuln", "shield", "slow", "haste", "dashCd", "blink" } do
		a[k] = math.max(0, a[k] - dt)
	end
	if a.ammo < h.ammo then
		a.reload += dt
		if a.reload >= h.reload then
			a.ammo += 1
			a.reload = 0
		end
	end
	a.energy = math.min(100, a.energy + dt * 2.7)
	a.rest += dt
	if a.rest > (s.map.island and 3.5 or 4.8) then
		s:heal(a, dt * a.max * 0.095)
	end
	if G.len(ctrl.ax, ctrl.az) > 0.01 then
		a.ax, a.az = G.unit(ctrl.ax, ctrl.az)
	end
	if ctrl.special and a.energy >= 100 and not (s.ball and a.carry > 0) then
		special(s, a)
	elseif ctrl.fire or ctrl.tap then
		normal(s, a, h)
	end
	ctrl.tap = false
	if ctrl.dash and a.dashCd <= 0 and a.dash <= 0 then
		local ux, uz = G.unit(ctrl.x, ctrl.z)
		if ux == 0 and uz == 0 then
			ux, uz = a.ax, a.az
		end
		dash(a, ux, uz, 10)
		a.dashCd = 4.6
		s:effect("dash", a.x, a.z, a.team, 3)
	end
	ctrl.special = false
	ctrl.dash = false
	local speed = h.speed * (a.haste > 0 and 1.55 or 1) * (a.carry > 0 and 0.91 or 1) * (a.slow > 0 and 0.64 or 1)
	local p = math.max(1, G.len(ctrl.x, ctrl.z))
	local dx, dz = ctrl.x / p * speed * dt, ctrl.z / p * speed * dt
	if a.dash > 0 then
		dx, dz = a.dx * 60 * math.min(dt, a.dash), a.dz * 60 * math.min(dt, a.dash)
		a.dash -= dt
	end
	local x, z = a.x, a.z
	G.move(s.map, a, dx, dz, C.radius)
	if s.boss and G.dist(a, s.boss) < 6.2 then
		local u, v = G.toward(s.boss, a)
		G.move(s.map, a, u * (6.2 - G.dist(a, s.boss)), v * (6.2 - G.dist(a, s.boss)), C.radius)
	end
	a.vx, a.vz = (a.x - x) / dt, (a.z - z) / dt
	if a.spin and a.spin > 0 then
		a.spin -= dt
		if a.spin <= 0 then
			s:blast(a, a.x, a.z, 9, 0.06, 48)
		end
	end
end
local function pickupStep(s, dt)
	for i = #s.items, 1, -1 do
		local p = s.items[i]
		if p.ttl > 0 then
			p.ttl -= dt
			if p.ttl <= 0 then
				table.remove(s.items, i)
				continue
			end
		end
		for _, a in s.actors do
			if down(a) or G.dist(a, p) > 3 then
				continue
			end
			if p.kind == "box" then
				if a.carry >= 3 then
					continue
				end
				a.carry += 1
			elseif p.kind == "cell" then
				a.bonus = math.min(5, a.bonus + 1)
				a.energy = math.min(100, a.energy + 27)
				a.haste = 2
			elseif p.kind == "med" then
				if a.hp == a.max then
					continue
				end
				s:heal(a, 55)
			end
			s:effect("grab", a.x, a.z, a.team, 3)
			table.remove(s.items, i)
			break
		end
	end
end
function S:step(dt)
	if self.finished then
		return
	end
	if self.freeze > 0 then
		self.freeze = math.max(0, self.freeze - dt)
		return
	end
	self.t += dt
	self.roundTime += dt
	for _, a in self.actors do
		if down(a) then
			if a.respawn > 0 then
				a.respawn -= dt
				if a.respawn <= 0 then
					self:spawn(a)
				end
			end
			continue
		end
		if a.bot then
			a.think -= dt
			if a.think <= 0 then
				Bots.think(self, a)
				a.think = 0.11 + 0.07 * self:random()
			end
		end
		move(self, a, dt)
	end
	for i, a in self.actors do
		if down(a) then
			continue
		end
		for j = i + 1, #self.actors do
			local p = self.actors[j]
			if down(p) then
				continue
			end
			local d = G.dist(p, a)
			if d < 3.18 then
				local u, v = G.toward(p, a)
				if d < 0.01 then
					u, v = 1, 0
				end
				local shift = (3.18 - d) * 0.45
				G.move(self.map, a, u * shift, v * shift, C.radius)
				G.move(self.map, p, -u * shift, -v * shift, C.radius)
			end
		end
	end
	shotStep(self, dt)
	blastStep(self, dt)
	pickupStep(self, dt)
	R.step(self, dt)
end
return S
