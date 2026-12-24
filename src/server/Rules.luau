local G = if script then require(game.ReplicatedStorage.Rush.Geo) else require("../shared/Geo")
local R = {}
local function flagHome(s, f)
	f.x, f.z = s.map.docks[f.team].x, s.map.docks[f.team].z
	f.owner, f.ttl = 0, 0
end
local function ballHome(s)
	s.ball = { x = 0, z = 0, owner = 0, vx = 0, vz = 0, lock = 0, last = 0, hold = 0 }
end
function R.init(s)
	local id = s.id
	if id == "relay" then
		s.nextBox = 0
	elseif id == "ball" then
		ballHome(s)
	elseif id == "push" then
		s.cart = { x = 0, z = 0, p = 0.5, team = 0 }
		s.scores = { 50, 50 }
	elseif id == "zone" or id == "beacon" then
		local t = if id == "zone" then s.map.marks[1] else s.map.route[1]
		s.ring = { x = t.x, z = t.z, r = id == "zone" and 12 or 11, idx = 1, team = 0, wait = 0 }
	elseif id == "raid" then
		s.pulse = { x = 0, z = 0, owner = 0, ttl = 0 }
	elseif id == "flag" then
		s.flags = { { team = 1 }, { team = 2 } }
		for _, f in s.flags do
			flagHome(s, f)
		end
	elseif id == "boss" then
		s.boss = { x = 0, z = -13, hp = 8000, max = 8000, attack = 0, phase = 1, next = 1.8 }
	end
	if s.map.island then
		s.storm = { x = 0, z = 0, r = 51 }
		for _, p in s.map.marks do
			s:pickup(p.x, p.z, p.kind, 0)
		end
	elseif id == "squad" then
		s.storm = { x = 0, z = 0, r = 76 }
	end
end
function R.drop(s, a)
	if s.id == "relay" then
		for i = 1, a.carry do
			local b = { x = a.x, z = a.z }
			G.move(s.map, b, math.cos(i * 2) * 2, math.sin(i * 2) * 2, 0.8)
			s:pickup(b.x, b.z, "box", 12)
		end
	elseif s.id == "ball" and s.ball.owner == a.i then
		s.ball.owner = 0
		s.ball.vx, s.ball.vz = 0, 0
		s.ball.hold = 0
	elseif s.id == "raid" and s.pulse.owner == a.i then
		s.pulse.owner, s.pulse.ttl = 0, 9
	elseif s.id == "flag" then
		for _, f in s.flags do
			if f.owner == a.i then
				f.owner, f.ttl = 0, 11
			end
		end
	end
	a.carry = 0
end
function R.kill(s, a, k)
	R.drop(s, a)
	if k and k.team ~= a.team then
		k.kills += 1
		if s.id == "clash" then
			s:score(k.team, 1, k)
		end
	end
end
function R.kick(s, a, force)
	local b = s.ball
	if b and b.owner == a.i then
		b.x, b.z = a.x, a.z
		b.last, b.owner, b.lock = a.i, 0, 0.28
		b.vx, b.vz = a.ax * force, a.az * force
		a.carry = 0
		a.delay = 0.29
		s:effect("kick", a.x, a.z, a.team, 3)
	end
end
local function ballStep(s, dt)
	local b = s.ball
	b.lock -= dt
	if b.owner > 0 then
		local a = s.actors[b.owner]
		b.x, b.z = a.x, a.z
		b.hold += dt
		if b.hold > 4 then
			R.kick(s, a, 46)
		end
	else
		local dx, dz = b.vx * dt, b.vz * dt
		if math.abs(b.x + dx) > s.map.w - 1.2 and math.abs(b.z + dz) < 10 then
			b.x, b.z = b.x + dx, b.z + dz
		else
			local x, z = b.x, b.z
			G.move(s.map, b, dx, dz, 1.2)
			if math.abs(b.x - x - dx) > 0.001 then
				b.vx *= -0.78
			end
			if math.abs(b.z - z - dz) > 0.001 then
				b.vz *= -0.78
			end
		end
		local drag = math.max(0, 1 - dt * 0.98)
		b.vx *= drag
		b.vz *= drag
	end
	if math.abs(b.x) >= s.map.w - 2 and math.abs(b.z) < 10 then
		local team = b.x > 0 and 1 or 2
		local scorer = s.actors[b.owner > 0 and b.owner or b.last]
		s:score(team, 1, scorer and scorer.team == team and scorer or nil)
		ballHome(s)
		if not s.finished then
			s:resetRound(2.4)
		end
		return
	end
	if b.owner == 0 then
		for _, a in s.actors do
			if a.hp > 0 and (a.i ~= b.last or b.lock <= 0) and G.dist(a, b) < 3.2 then
				b.owner = a.i
				b.hold = 0
				b.vx, b.vz = 0, 0
				a.carry = 1
				a.delay = 0.18
				s:effect("grab", a.x, a.z, a.team, 3)
				break
			end
		end
	end
	for _, a in s.actors do
		for _, p in s.map.pads do
			if G.dist(a, p) < 4 then
				a.haste = 0.72
			end
		end
	end
end
local function occupancy(s, o, r)
	local team = 0
	for _, a in s.actors do
		if a.hp > 0 and G.dist(o, a) <= r then
			if team == 0 then
				team = a.team
			elseif team ~= a.team then
				team = 3
			end
		end
	end
	return team
end
local function control(s, dt)
	local r = s.ring
	if s.id == "zone" then
		r.idx = 1 + math.floor(s.t / 20) % 2
		r.wait = 20 - s.t % 20
		local p = s.map.marks[r.idx]
		r.x, r.z = p.x, p.z
	else
		local path = s.map.route
		local i = math.floor(s.t / 11) % #path + 1
		local a, b = path[i], path[i % #path + 1]
		local v = math.clamp((s.t % 11 - 5) / 6, 0, 1)
		r.idx = i
		r.x = a.x + v * (b.x - a.x)
		r.z = a.z + v * (b.z - a.z)
		r.wait = 11 - s.t % 11
	end
	r.team = occupancy(s, r, r.r)
	if r.team == 1 or r.team == 2 then
		local inc = dt * (s.id == "zone" and 1.8 or 3)
		s:score(r.team, inc)
		for _, a in s.actors do
			if a.hp > 0 and a.team == r.team and G.dist(a, r) <= r.r then
				a.obj += dt
			end
		end
	end
end
local function runTruck(s, dt)
	local c = s.cart
	c.team = occupancy(s, c, 9)
	if c.team == 1 or c.team == 2 then
		c.p = math.clamp(c.p + (c.team == 1 and 1 or -1) * dt / 45, 0, 1)
		for _, a in s.actors do
			if a.hp > 0 and G.dist(a, c) <= 9 then
				a.obj += dt
			end
		end
	end
	c.x, c.z = G.route(s.map.route, c.p)
	s.scores[1], s.scores[2] = c.p * 100, (1 - c.p) * 100
	if c.p <= 0 or c.p >= 1 then
		s:finish(c.p >= 1 and 1 or 2, "종점 도착")
	end
end
local function deliver(s, dt, f)
	local flag = f.team ~= nil
	if f.owner > 0 then
		local a = s.actors[f.owner]
		f.x, f.z = a.x, a.z
		if G.dist(a, s.map.docks[flag and a.team or 3 - a.team]) < 6 then
			a.carry = 0
			s:score(a.team, 1, a)
			if flag then
				flagHome(s, f)
			else
				f.x, f.z, f.owner, f.ttl = 0, 0, 0, 0
			end
		end
		return
	end
	if f.ttl > 0 then
		f.ttl -= dt
		if f.ttl <= 0 then
			if flag then
				flagHome(s, f)
			else
				f.x, f.z = 0, 0
			end
		end
	end
	for _, a in s.actors do
		if a.hp <= 0 or G.dist(f, a) > 3.6 then
			continue
		end
		if flag and a.team == f.team then
			if f.ttl > 0 then
				flagHome(s, f)
				a.obj += 1
				break
			end
		elseif a.carry == 0 then
			f.owner, f.ttl = a.i, 0
			a.carry = 1
			s:effect("grab", a.x, a.z, a.team, 4)
			break
		end
	end
end
local function relay(s, dt)
	s.nextBox -= dt
	if s.nextBox <= 0 and #s.items < 8 then
		local n = #s.map.marks
		s.boxSerial = (s.boxSerial or 0) + 1
		local p = s.map.marks[(s.boxSerial - 1) % n + 1]
		s:pickup(p.x, p.z, "box", 19)
		s.nextBox = if s.boxSerial <= 5 then 0.52 else 3.2
	end
	for _, a in s.actors do
		if a.hp > 0 and a.carry > 0 and G.dist(a, s.map.docks[a.team]) < 6.6 then
			local amount = a.carry
			a.carry = 0
			s:score(a.team, amount, a)
			if s.finished then
				break
			end
		end
	end
end
local function survive(s, dt)
	local squad = s.id == "squad"
	local st = s.storm
	local q = math.clamp((s.roundTime - (squad and 12 or 3)) / (s.mode.time - (squad and 15 or 7)), 0, 1)
	st.r = (squad and 76 or 51) * (1 - q) + q * 2.8
	st.z = (squad and 16 or 11) * q
	local teams, remaining, last = {}, 0, 0
	for _, a in s.actors do
		if a.hp > 0 and G.dist(a, st) > st.r then
			s:hurt(a, (7 + q * q * 55) * dt, nil, true)
		end
		if a.hp > 0 then
			teams[a.team] = (teams[a.team] or 0) + a.hp
		end
	end
	local best = 0
	for k, v in teams do
		remaining += 1
		if v > best then
			best = v
			last = k
		elseif v == best then
			last = 0
		end
	end
	s.remaining = remaining
	if remaining > 1 and s.roundTime < s.mode.time then
		return
	end
	if squad then
		if last ~= 0 then
			s:score(last, 1)
		end
		if s.finished then
			return
		end
		if s.round >= 5 then
			s:timeout()
			return
		end
		s.round += 1
		s.roundTime = 0
		st.r, st.z = 76, 0
		s:resetRound(2.5)
	else
		s:finish(last, remaining <= 1 and "생존전 종료" or "생존 체력 판정")
	end
end
local function loader(s, dt)
	local boss = s.boss
	if boss.hp <= 0 then
		s:finish(1, "하역장 탈환")
		return
	end
	local targets = {}
	for _, a in s.actors do
		if a.hp > 0 then
			table.insert(targets, a)
		end
	end
	if #targets == 0 then
		s:finish(2, "전원 쓰러짐")
		return
	end
	boss.phase = boss.hp < boss.max * 0.33 and 3 or boss.hp < boss.max * 0.67 and 2 or 1
	boss.x = math.sin(s.t * 0.32) * 16
	boss.z = -11 + math.sin(s.t * 0.5) * 5
	boss.next -= dt
	if boss.next <= 0 then
		boss.attack += 1
		boss.next = 2.35 - 0.36 * boss.phase
		local a = targets[(boss.attack - 1) % #targets + 1]
		if boss.attack % 3 == 1 then
			for _, p in targets do
				s:blast(nil, p.x + p.vx * 0.23, p.z + p.vz * 0.23, 7.5 + boss.phase, 1.22, 44)
			end
		elseif boss.attack % 3 == 2 then
			local x, z = G.toward(boss, a)
			s:blast(nil, boss.x, boss.z, 5.2, 1, 51, x * 65, z * 65)
			if boss.phase >= 2 then
				s:blast(nil, boss.x, boss.z, 4, 1.2, 40, -z * 54, x * 54)
			end
		else
			for i = 1, 10 + boss.phase * 2 do
				local t = i * math.pi * 2 / (10 + boss.phase * 2) + s.t
				s:shot(nil, math.cos(t), math.sin(t), 24, 22 + boss.phase * 3, 88, "bolt", 1.3)
			end
			s:blast(nil, boss.x, boss.z, 13, 1.1, 56)
		end
	end
end
function R.step(s, dt)
	if s.finished then
		return
	end
	local id = s.id
	if id == "squad" or s.map.island then
		survive(s, dt)
		return
	elseif id == "relay" then
		relay(s, dt)
	elseif id == "zone" or id == "beacon" then
		control(s, dt)
	elseif id == "ball" then
		ballStep(s, dt)
	elseif id == "push" then
		runTruck(s, dt)
	elseif id == "flag" then
		for _, f in s.flags do
			deliver(s, dt, f)
		end
	elseif id == "raid" then
		deliver(s, dt, s.pulse)
	elseif id == "boss" then
		loader(s, dt)
	end
	if not s.finished and s.t >= s.mode.time then
		s:timeout()
	end
end
return R
