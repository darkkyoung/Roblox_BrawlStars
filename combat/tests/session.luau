local function draw(n)
	for _ = 1, n or 1 do
		run.render(1 / 60)
	end
end
local function press(k)
	input.InputBegan:fire({ KeyCode = K[k], UserInputType = U.Keyboard }, false)
end
local function finger(x, y)
	local e = { Position = vec(x, y), UserInputType = U.Touch }
	input.InputBegan:fire(e, false)
	return e
end
local function move(e, x, y)
	e.Position = vec(x, y)
	input.InputChanged:fire(e)
end
local function endFinger(e)
	input.InputEnded:fire(e)
end
draw()
assert(not players.CharacterAutoLoads and actor.mode == 2 and duel.exercise == 3)
for i, keyName in { "One", "Two", "Three", "Four" } do
	press(keyName)
	draw()
	assert(actor.mode == i and math.abs(cam.CFrame.y.Y - math.cos(math.rad(55 + 5 * i))) < 1e-5)
	local z = {}
	for _, v in { 0, 720 } do
		local ray = cam:ViewportPointToRay(640, v)
		table.insert(z, (ray.Origin - ray.Direction * (ray.Origin.Y / ray.Direction.Y)).Z)
	end
	assert(math.abs(z[2] - z[1] - 48) < 1e-4 and math.abs(z[2] + z[1] - 6) < 1e-4)
end
press("V")
assert(actor.mode == 1)
hud.exercise.Activated:fire({}, 1)
draw()
assert(duel.exercise == 1)
if testTouch then
	local f = finger(930, 303)
	endFinger(f)
else
	press("Space")
end
draw(4)
assert(#duel.shots == 1 and actor.ammo == 3)
local shot = duel.shots[1]
hud.controls[4].Activated:fire({}, 1)
assert(shot == duel.shots[1] and actor.mode == 4 and actor.ammo == 3)
draw(36)
assert(duel.bot.hp == 94 and duel.stats[1].hits == 1 and duel.stats[4].hits == 0)
press("B")
local t = duel.t
draw(10)
assert(t == duel.t)
press("B")
press("R")
if testTouch then
	local l = finger(120, 390)
	move(l, 120, 300)
	local f = finger(900, 300)
	move(f, 980, 300)
	draw(30)
	assert(actor.ammo == 4 and math.abs(actor.yaw - math.pi * 0.5) < 0.001)
	endFinger(l)
	endFinger(f)
	draw()
	assert(#duel.shots == 1 and duel.shots[1].dx > 0.99)
	draw(25)
	local f2 = finger(900, 300)
	move(f2, 900, 210)
	move(f2, 900, 300)
	endFinger(f2)
	draw()
	assert(actor.ammo == 3)
else
	input.keys[K.W] = true
	draw(30)
	input.keys[K.W] = false
	pointer = vec(640, 100)
	local e = { UserInputType = U.MouseButton1 }
	input.InputBegan:fire(e, false)
	draw(1)
	input.InputEnded:fire(e)
	assert(actor.ammo == 3 and duel.shots[1].dz < -0.99)
end
assert(math.abs(actor.z - 4) < 0.001)
input.WindowFocusReleased:fire()
t = duel.t
draw(7)
assert(duel.t == t)
input.WindowFocused:fire()
press("T")
draw()
assert(duel.stats[1].hits == 0 and duel.exercise == 2 and actor.mode == 4)
press("Space")
draw(50)
assert(duel.bot.x > 5 and duel.bot.hp == 120)
press("T")
press("Space")
draw(110)
assert(duel.stats[4].seconds > 1)
press("T")
assert(duel.stats[1].hits == 1)
press("B")
press("X")
press("B")
assert(duel.stats[1].hits == 0)
for _, rate in { 30, 60, 120, 144 } do
	press("R")
	input.keys[K.W] = true
	for _ = 1, rate do
		run.render(1 / rate)
	end
	input.keys[K.W] = false
	assert(math.abs(actor.z + 4) < 0.001)
end
print("Input and four cameras OK", testTouch and "touch" or "desktop")
local function click(button)
	button.Activated:fire({}, 1)
end
press("B")
draw()
local records = duel.stats
click(hud.editButton)
draw()
assert(hud.editor.Visible)
for _, b in hud.plusButtons do
	click(b)
end
click(hud.apply)
draw()
assert(actor.hp == 130 and actor.ammo == 5 and duel.stats ~= records and duel.map.speed == 17)
click(hud.editButton)
click(hud.restore)
click(hud.apply)
draw()
assert(duel.stats == records and actor.hp == 120 and actor.ammo == 4 and duel.map.speed == 16)
print("Tuning profiles OK")
