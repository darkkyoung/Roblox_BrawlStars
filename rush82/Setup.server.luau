local players = game:GetService("Players")
players.CharacterAutoLoads = false
local link = game:GetService("ReplicatedStorage"):WaitForChild("Rush"):WaitForChild("Link")
local library = script.Parent:WaitForChild("Simulation")
local S = require(library.Squad)
local G = require(library.Gems)
local R = require(library.Roles)
local rooms, clients = {}, {}
local function idle(yaw)
	return { x = 0, f = 0, yaw = yaw, age = 0 }
end
local function reset(room)
	room.s:reset()
	room.s.angle = math.random(0,5)*math.pi/3
	room.clock = 0
	room.paused = false
	for _, c in room.users do
		room.inputs[c.id] = idle(room.s.units[c.id].yaw)
		c.refresh = true
	end
end
local function join(p)
	if clients[p] then
		return
	end
	local room
	for _, candidate in rooms do
		if candidate.count < 6 then
			room = candidate
			break
		end
	end
	if not room then
		room = { s = S.new(), users = {}, inputs = {}, count = 0, clock = 0, net = 0 }
		room.s.angle = math.random(0,5)*math.pi/3
		table.insert(rooms, room)
	end
	if room.count == 1 then
		room.s.config = table.clone(R.defaults)
		room.s.difficulty = 2
		reset(room)
	end
	local balance = 0
	for _, c in room.users do
		balance += c.id <= 3 and 1 or -1
	end
	local order = balance > 0 and { 4, 5, 6, 1, 2, 3 } or { 1, 2, 3, 4, 5, 6 }
	for _, id in order do
		if not room.inputs[id] then
			local c = { id = id, room = room, budget = 60, control = 6 }
			room.users[p], clients[p] = c, c
			room.inputs[id] = idle(room.s.units[id].yaw)
			room.count += 1
			if room.count > 1 then
				room.s.live = true
			end
			break
		end
	end
end
local function leave(p)
	local c = clients[p]
	if not c then
		return
	end
	local room = c.room
	room.inputs[c.id], room.users[p], clients[p] = nil, nil, nil
	room.count -= 1
	if room.count == 0 then
		table.remove(rooms, table.find(rooms, room))
	end
end
players.PlayerRemoving:Connect(leave)
local function finite(x)
	return type(x) == "number" and math.abs(x) < 10000
end
link.OnServerEvent:Connect(function(p, op, x, f, yaw, held, tap, auto, special, quick)
	if op == "leave" then
		leave(p)
		return
	end
	if op == "join" then
		join(p)
		return
	end
	local c = clients[p]
	if not c or c.budget < 1 then
		return
	end
	c.budget -= 1
	local room = c.room
	local s = room.s
	if op == "input" then
		if not (finite(x) and finite(f) and finite(yaw)) or room.paused then
			return
		end
		local u = room.inputs[c.id]
		u.x, u.f, u.yaw, u.age = math.clamp(x, -1, 1), math.clamp(f, -1, 1), yaw, 0
		u.held = held == true
		if tap == true then
			u.tap = true
		end
		if auto == true then
			u.auto = true
		end
		if special == true then
			u.special, u.quick = true, quick == true
		end
		if u.held or u.tap or u.auto or u.special or math.abs(x) + math.abs(f) > 0.01 then
			s.live = true
		end
		return
	end
	if op == "pause" then
		c.refresh = true
		if room.count == 1 then
			room.paused = x == true
		end
		room.inputs[c.id] = idle(s.units[c.id].yaw)
		return
	end
	if c.control < 1 then
		return
	end
	c.control -= 1
	if op == "role" then
		local start = c.id <= 3 and 0 or 3
		for j = 1, 2 do
			local id = start + (c.id + j - 1) % 3 + 1
			if not room.inputs[id] then
				room.inputs[c.id] = nil
				c.id = id
				room.inputs[id] = idle(s.units[id].yaw)
				if room.count == 1 then
					reset(room)
				end
				break
			end
		end
	elseif room.count == 1 then
		if op == "reset" then
			reset(room)
		elseif op == "level" then
			s.difficulty = s.difficulty % 3 + 1
			reset(room)
		elseif op == "config" then
			local role = s.units[c.id].role
			local values = R.valid(x, role)
			if values then
				s.config[role] = values
				reset(room)
				room.paused = true
			end
		end
	end
end)
-- Only expose visible fighters. Never send an unseen opponent's transform or healing effects.
local function snapshot(room, p, c)
	local s = room.s
	local me = s.units[c.id]
	local team = me.team
	local details = c.cfg ~= me.cfg
		or c.role ~= me.role
		or not c.lastDetail
		or s.t < c.lastDetail
		or s.t - c.lastDetail >= 0.25
		or c.refresh
	if details then
		c.cfg, c.role, c.lastDetail, c.refresh = me.cfg, me.role, s.t, false
	end
	local data = {
		id = c.id,
		difficulty = s.difficulty,
		users = room.count,
		t = s.t,
		score = s.totals, gems = s.gems, lead = s.lead, hold = s.hold,
		winner = s.winner, restart = s.restart, remaining = math.max(0,G.duration-s.t),
		config = details and me.cfg or nil,
		units = {},
		shots = {},
		events = {},
		boxes = {},
		stats = details and {} or nil,
		live = s.live,
	}
	for _, a in s.units do
		if details and a.team == team then
			data.stats[a.role] = s.stats[a.id]
		end
		if a.hp > 0 and not s:seen(team, a) then
			continue
		end
		if a.hp <= 0 and a.team ~= team then
			continue
		end
		table.insert(data.units, {
			a.id,
			a.x,
			a.z,
			a.yaw,
			a.hp,
			a.maxHp,
			a.ammo,
			a.reload,
			a.charge,
			a.walk,
			a.speed,
			a.flash,
			a.kick,
			a.wind,
			a.cast,
			a.heading or 0,
			a.popup,
			a.damage,
			a.shield,
			a.dead,
			a.regen,
			a.cfg.Radius,
			room.inputs[a.id] ~= nil,
			R.bush(a) ~= nil and not s:seen(3 - a.team, a),
			a.gems,
		})
	end
	for _, q in s.shots do
		table.insert(data.shots, { q.id, q.x, q.z, q.dx, q.dz, q.r, q.owner.team ~= team, q.group.ult, q.owner.role })
	end
	for _, e in s.events do
		if e.kind == "wall" or e.kind == "break" or e.kind == "ko" or s:seen(team, s.units[e.id]) then
			table.insert(data.events, e)
		end
	end
	for _, w in s.map.walls do
		if w.hp then
			data.boxes[w.id] = w.hp
		end
	end
	link:FireClient(p, data)
end
game:GetService("RunService").Heartbeat:Connect(function(dt)
	for _, room in rooms do
		local s = room.s
		for _, c in room.users do
			c.budget = math.min(60, c.budget + dt * 55)
			c.control = math.min(6, c.control + dt * 3)
			local u = room.inputs[c.id]
			u.age += dt
			if u.age > 0.35 then
				room.inputs[c.id] = idle(u.yaw)
			end
		end
		if s.winner then
			s.restart -= dt
			if s.restart <= 0 then
				reset(room)
				s.live = room.count > 1
			end
		elseif s.live and not room.paused then
			room.clock += math.min(dt, 0.20)
			while room.clock + 1e-9 >= S.dt do
				s:step(room.inputs)
				room.clock -= S.dt
				for _, u in room.inputs do
					u.tap, u.auto, u.special = false, false, false
				end
			end
		end
		room.net += dt
		if room.net >= 0.05 then
			room.net %= 0.05
			for p, c in room.users do
				snapshot(room, p, c)
			end
			table.clear(s.events)
		end
	end
end)
