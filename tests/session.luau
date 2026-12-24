local C = require(kit.Catalog)
local mobile = (...) == "touch"
input.TouchEnabled = mobile
input.MouseEnabled = not mobile
local serverState = bootService()
local clientState = bootPlay()
local function tick(n, draw)
	for i = 1, n do
		run.Heartbeat:fire(1 / 30)
		if draw or i % 30 == 0 then
			run.render(1 / 30)
		end
	end
end
local function key(k)
	input.InputBegan:fire({ KeyCode = Enum.KeyCode[k], UserInputType = Enum.UserInputType.Keyboard }, false)
	input.InputEnded:fire({ KeyCode = Enum.KeyCode[k], UserInputType = Enum.UserInputType.Keyboard })
end
local screen, act, _, _, _, _, state = clientState()
tick(3, true)
for _, tab in { "modes", "help", "fighters", "shop", "profile", "home" } do
	screen:show(tab)
	tick(1, true)
end
act.paint(2)
assert(state.pr.paint == 2 and state.pr.coins == 40)
act.paint(6)
assert(state.pr.paint == 2 and state.pr.coins == 40)
local other = new("Player", "Remote", players)
other.DisplayName = "둘째"
for j, id in C.modeOrder do
	state.id = id
	state.hero = (j - 1) % 6 + 1
	state.pool = (j == 1)
	act.join()
	if j == 1 then
		link.OnServerEvent:fire(other, "join", id, 3, true)
		tick(241, false)
	end
	tick(8, true)
	local _, _, phase, m, hud, v = clientState()
	local where = serverState()
	local room = where[player]
	assert(phase == "play" and m and room.id == id)
	if j == 1 then
		assert(where[other] == room and room.users[other] == 4)
		link.OnServerEvent:fire(other, "leave")
		assert(room.s.actors[4].bot)
	end
	local prev = room.s
	for _, k in { "One", "Two", "Three", "V" } do
		key(k)
		tick(2, true)
		assert(room.s == prev)
	end
	assert(v.goal == 1)
	-- A real Roblox Activated callback passes the triggering object and click count.
	for i = 1, 3 do
		hud.camera.Activated:fire({ UserInputType = Enum.UserInputType.Touch }, 1)
		tick(2, true)
		assert(v.goal == i % 3 + 1 and room.s == prev)
	end
	key("Tab")
	key("M")
	tick(1, true)
	key("M")
	tick(82, true)
	if mobile then
		local touch =
			{ KeyCode = Enum.KeyCode.Unknown, UserInputType = Enum.UserInputType.Touch, Position = vec(160, 280) }
		input.InputBegan:fire(touch, true)
		input.InputChanged:fire(touch)
		tick(4, true)
		input.InputEnded:fire(touch)
	end
	local user = prev.actors[1]
	local last = user.input.ax
	link.OnServerEvent:fire(player, "input", room.key, 0, 0, 0 / 0, 0, 42, true, false, false)
	assert(user.input.ax == last)
	input.keys[Enum.KeyCode.D] = true
	tick(5, true)
	input.keys[Enum.KeyCode.D] = false
	local mouse = { KeyCode = Enum.KeyCode.Unknown, UserInputType = Enum.UserInputType.MouseButton1 }
	input.InputBegan:fire(mouse, false)
	tick(8, true)
	input.InputEnded:fire(mouse)
	key("Q")
	user.energy = 100
	key("E")
	tick(2, true)
	if user.hp > 0 and user.carry == 0 then
		assert(user.energy < 100)
	end
	tick(22, true)
	-- Let AI finish so the real final snapshot, result and menu paths run.
	user.bot = true
	local ticks = 0
	while not prev.finished and ticks < 10000 do
		ticks += 1
		run.Heartbeat:fire(1 / 30)
		if ticks % 45 == 0 then
			run.render(1 / 30)
		end
	end
	assert(prev.finished and select(3, clientState()) == "result", id)
	print(id, phase, "-> result", ticks, "ticks")
	act.home()
	assert(select(3, clientState()) == "home")
end
assert(state.pr.games == 12)
act.join()
tick(10, true)
act.leave()
assert(select(3, clientState()) == "home")
print("Session OK", mobile and "touch" or "desktop")
