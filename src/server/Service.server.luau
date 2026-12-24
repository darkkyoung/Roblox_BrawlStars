local Players = game:GetService("Players")
Players.CharacterAutoLoads = false
local preview = workspace:FindFirstChild("StudioPreview")
if preview then
	preview:Destroy()
end
local Run = game:GetService("RunService")
local kit = game:GetService("ReplicatedStorage"):WaitForChild("Rush")
local link = kit:WaitForChild("Link")
local C = require(kit.Catalog)
local W = require(kit.Wire)
local Match = require(script.Parent.Match)
local profiles, rooms, where, waiting, budgets, lastInput = {}, {}, {}, {}, {}, {}
local clock, seq = 0, 0
local function finite(v)
	return type(v) == "number" and v == v and math.abs(v) < 10000
end
local function ix(n, count)
	return finite(n) and n % 1 == 0 and n >= 1 and n <= count
end

local function profile(p)
	if not profiles[p] then
		profiles[p] = {
			coins = 160,
			owned = { true, false, false, false, false, false },
			paint = 1,
			games = 0,
			wins = 0,
			kills = 0,
			xp = 0,
		}
	end
	return profiles[p]
end
local function sendProfile(p)
	link:FireClient(p, "profile", profile(p))
end
local function leave(p)
	local room = where[p]
	if not room then
		return
	end
	local k = room.users[p]
	if room.s then
		local a = room.s.actors[k]
		a.bot = true
		a.think = 0
	end
	if room.picks then
		room.picks[p] = nil
	end
	where[p] = nil
	room.users[p] = nil
	lastInput[p] = nil
	if not next(room.users) then
		rooms[room.key] = nil
	end
	if room.pool and (room.s or not next(room.users)) then
		if waiting[room.id] == room then
			waiting[room.id] = nil
		end
	end
end
Players.PlayerRemoving:Connect(function(p)
	leave(p)
	profiles[p] = nil
	budgets[p] = nil
end)

local function start(room)
	if waiting[room.id] == room then
		waiting[room.id] = nil
	end
	local humans = {}
	for p, i in room.users do
		humans[i] = { name = p.DisplayName, hero = room.picks[p], paint = profile(p).paint }
	end
	local s = Match.new(room.id, humans, math.random(1, 1000000))
	room.s = s
	room.picks = nil
	local roster = W.roster(s)
	for p, i in room.users do
		link:FireClient(p, "begin", room.key, s.id, i, roster, W.write(s))
	end
end
local function queue(p, id, hero, pool)
	if where[p] or type(id) ~= "string" or not C.modes[id] or not ix(hero, #C.heroes) then
		return
	end
	local room = pool and waiting[id]
	if not room then
		seq += 1
		room = {
			id = id,
			pool = pool,
			key = seq,
			users = {},
			picks = {},
			deadline = clock + (pool and 8 or 0.15),
			update = 0,
			frame = 0,
		}
		rooms[seq] = room
		if pool then
			waiting[id] = room
		end
	end
	local taken = {}
	for _, i in room.users do
		taken[i] = true
	end
	local mode = C.modes[id]
	local order = mode.style == "team" and { 1, 4, 2, 5, 3, 6 } or { 1, 2, 3, 4, 5, 6, 7, 8 }
	for j = 1, mode.n do
		local i = order[j]
		if not taken[i] then
			room.users[p] = i
			room.picks[p] = hero
			where[p] = room
			room.update = 0
			if j == mode.n then
				room.deadline = clock
				if waiting[id] == room then
					waiting[id] = nil
				end
			end
			break
		end
	end
end
local function sendQueue(room)
	local names = {}
	for p in room.users do
		table.insert(names, p.DisplayName)
	end
	for p in room.users do
		link:FireClient(p, "queue", room.id, names, math.ceil(room.deadline - clock))
	end
end
local function finish(room)
	local s = room.s
	for p, i in room.users do
		local a = s.actors[i]
		local pr = profile(p)
		local win = a.team == s.winner
		local coins = (win and 45 or 22) + math.min(15, a.kills * 2 + math.floor(a.obj))
		local xp = win and 100 or 55
		pr.games += 1
		pr.kills += a.kills
		pr.xp += xp
		pr.coins += coins
		if win then
			pr.wins += 1
		end
		link:FireClient(p, "result", room.key, s.winner, s.reason, coins, xp, pr)
		where[p] = nil
		lastInput[p] = nil
	end
	rooms[room.key] = nil
end
local function input(p, key, x, z, ax, az, range, fire, dash, special)
	local room = where[p]
	if not room or key ~= room.key or not room.s then
		return
	end
	if not (finite(x) and finite(z) and finite(ax) and finite(az) and finite(range)) then
		return
	end
	local a = room.s.actors[room.users[p]]
	local cmd = a.input
	cmd.x = math.clamp(x, -1, 1)
	cmd.z = math.clamp(z, -1, 1)
	cmd.ax = math.clamp(ax, -1, 1)
	cmd.az = math.clamp(az, -1, 1)
	cmd.dist = math.clamp(range, 0, 75)
	cmd.fire = fire == true
	if room.s.freeze <= 0 and a.hp > 0 then
		cmd.tap = cmd.tap or fire == true
		cmd.dash = cmd.dash or dash == true
		cmd.special = cmd.special or special == true
	end
	lastInput[p] = clock
end
link.OnServerEvent:Connect(function(p, op, ...)
	local budget = budgets[p] or { n = 80, stamp = clock }
	budgets[p] = budget
	budget.n = math.min(80, budget.n + (clock - budget.stamp) * 48)
	budget.stamp = clock
	local cost = op == "input" and 1 or 6
	if budget.n < cost then
		return
	end
	budget.n -= cost
	if op == "input" then
		input(p, ...)
	elseif op == "join" then
		local id, hero, pool = ...
		queue(p, id, hero, pool == true)
	elseif op == "leave" then
		leave(p)
		link:FireClient(p, "home")
	elseif op == "hello" then
		sendProfile(p)
	elseif op == "paint" and not where[p] then
		local value = ...
		if not ix(value, #C.paints) then
			return
		end
		local pr = profile(p)
		if not pr.owned[value] and pr.coins >= C.paints[value][3] then
			pr.coins -= C.paints[value][3]
			pr.owned[value] = true
		end
		if pr.owned[value] then
			pr.paint = value
		end
		sendProfile(p)
	end
end)
local function tickRoom(room)
	if not room.s then
		if clock >= room.deadline then
			start(room)
		elseif clock >= room.update then
			sendQueue(room)
			room.update = clock + 0.48
		end
		return
	end
	local s = room.s
	for p, i in room.users do
		if clock - (lastInput[p] or 0) > 0.38 then
			local cmd = s.actors[i].input
			cmd.x, cmd.z, cmd.fire, cmd.dash, cmd.special, cmd.tap = 0, 0, false, false, false, false
		end
	end
	s:step(C.tick)
	room.frame += 1
	if room.frame % 2 == 0 or s.finished then
		local state = W.write(s)
		for p in room.users do
			link:FireClient(p, "frame", room.key, state)
		end
		s.fx = {}
	end
	if s.finished then
		finish(room)
	end
end
local backlog = 0
Run.Heartbeat:Connect(function(dt)
	backlog = math.min(backlog + dt, 0.25)
	while backlog >= C.tick do
		backlog -= C.tick
		clock += C.tick
		for _, room in rooms do
			local ok, msg = pcall(tickRoom, room)
			if not ok then
				warn("Parcel Rush", room.id, msg)
				for p in room.users do
					where[p] = nil
					link:FireClient(p, "home", "경기 오류로 로비에 돌아왔어요.")
				end
				if waiting[room.id] == room then
					waiting[room.id] = nil
				end
				rooms[room.key] = nil
			end
		end
	end
end)
