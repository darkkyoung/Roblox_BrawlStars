-- Drive one server with independent clients, disconnected players and multiple rooms.
local C = require(kit.Catalog)
local serverState = bootService()
local where, rooms = serverState()
local roster = {}
for i = 1, 16 do
	local p = new("Player", "Guest" .. i, players)
	p.DisplayName = "Guest" .. i
	roster[i] = p
end
local function send(i, event, ...)
	link.OnServerEvent:fire(roster[i], event, ...)
end
local function tick(n)
	for _ = 1, n do
		run.Heartbeat:fire(C.tick)
	end
end
for _, id in C.modeOrder do
	local n = C.modes[id].n
	send(1, "join", "unknown", 1, true)
	send(2, "join", id, 99, true)
	assert(next(rooms) == nil)
	for i = 1, n + 1 do
		send(i, "join", id, i % 6 + 1, true)
	end
	local first = where[roster[1]]
	local second = where[roster[n + 1]]
	assert(first ~= second)
	tick(2)
	assert(first.s and not second.s)
	for i = 1, n do
		assert(where[roster[i]] == first and not first.s.actors[i].bot)
	end
	if id == "duo" then
		assert(first.s.actors[1].team == first.s.actors[2].team)
	end
	send(n + 1, "leave")
	assert(not rooms[second.key])
	tick(97)
	send(1, "input", second.key, 1, 0, 0, 1, 10, true, true, true)
	local a = first.s.actors[1]
	assert(not a.input.fire)
	send(1, "input", first.key, 1, 0, 0, 1, 10, true, false, false)
	send(1, "input", first.key, 0, 0, 0, 1, 10, false, false, false)
	tick(1)
	assert(a.ammo < C.heroes[a.hero].ammo)
	players.PlayerRemoving:fire(roster[1])
	assert(a.bot and not where[roster[1]])
	for i = 2, n do
		send(i, "leave")
	end
	tick(20)
	assert(next(rooms) == nil and next(where) == nil)
	print("OK", id, n .. " seats")
end
