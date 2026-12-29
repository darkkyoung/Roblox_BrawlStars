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
assert(not players.CharacterAutoLoads and duel.exercise == 3)
for _, keyName in { "One", "Two", "Three", "Four", "V" } do
	press(keyName)
	draw()
	assert(math.abs(cam.CFrame.y.Y - math.cos(math.rad(60))) < 1e-5)
	local z = {}
	for _, v in { 0, 720 } do
		local ray = cam:ViewportPointToRay(640, v)
		table.insert(z, (ray.Origin - ray.Direction * (ray.Origin.Y / ray.Direction.Y)).Z)
	end
	assert(math.abs(z[2] - z[1] - 66) < 0.001)
end
hud.level.Activated:fire()
assert(duel.difficulty == 3)
press("G")
press("G")
assert(duel.difficulty == 2)
hud.exercise.Activated:fire()
draw()
assert(duel.exercise == 4 and walls[41].alpha == 0)
press("T")
draw()
assert(duel.exercise == 5 and walls[41].alpha == 1)
if testTouch then
	hud.ability.Activated:fire()
else
	press("R")
end
draw(5)
assert(actor.cast > 0 and #dummy.rays >= 17)
draw(28)
assert(duel.bot.hp == 102 and duel.bot.z < -8.99 and actor.charge == 0 and duel.row.pulses == 1)
press("T")
draw()
assert(duel.exercise == 1)
if testTouch then
	local f = finger(930, 303)
	endFinger(f)
else
	press("Space")
end
draw(4)
assert(#duel.shots == 1 and actor.ammo == 2)
draw(36)
assert(duel.bot.hp == 94 and actor.charge == 25 and duel.row.hits == 1)
press("B")
local t = duel.t
draw(10)
assert(t == duel.t)
press("B")
press("Y")
if testTouch then
	local l = finger(120, 390)
	move(l, 120, 300)
	local f = finger(900, 300)
	move(f, 980, 300)
	draw(30)
	assert(actor.ammo == 3 and math.abs(actor.yaw - math.pi * 0.5) < 0.001)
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
	assert(actor.ammo == 2)
else
	input.keys[K.W] = true
	draw(30)
	input.keys[K.W] = false
	pointer = vec(640, 100)
	local e = { UserInputType = U.MouseButton1 }
	input.InputBegan:fire(e, false)
	draw(1)
	input.InputEnded:fire(e)
	assert(actor.ammo == 2 and duel.shots[1].dz < -0.99)
end
assert(math.abs(actor.z - 10.5) < 0.001)
input.WindowFocusReleased:fire()
t = duel.t
draw(7)
assert(duel.t == t)
input.WindowFocused:fire()
press("T")
draw()
assert(duel.row.hits == 0 and duel.exercise == 2)
press("Space")
draw(50)
assert(duel.bot.x > 1 and duel.bot.hp == 120)
press("T")
press("Space")
draw(110)
assert(duel.row.seconds > 1)
press("T")
press("T")
press("T")
assert(duel.row.hits == 1)
press("B")
press("X")
press("B")
assert(duel.row.hits == 0)
for _, rate in { 30, 60, 120, 144 } do
	press("Y")
	input.keys[K.W] = true
	for _ = 1, rate do
		run.render(1 / rate)
	end
	input.keys[K.W] = false
	assert(math.abs(actor.z - 3) < 0.001)
end
print("Input, skills and fixed camera OK", testTouch and "touch" or "desktop")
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
assert(actor.hp == 130 and actor.ammo == 4 and duel.stats ~= records and duel.map.speed == 16)
click(hud.editButton)
click(hud.restore)
click(hud.apply)
draw()
assert(duel.stats == records and actor.hp == 120 and actor.ammo == 3 and duel.map.speed == 15)
print("Tuning profiles OK")
press("B")
reset(5)
draw()
local startActor = actor
press("E")
draw()
assert(actor == startActor and actor.charge == 100 and actor.cast == 0)
press("R")
draw()
assert(actor.cast > 0 and actor == startActor and actor.charge == 0)
press("Y")
draw()
assert(actor ~= startActor and actor.charge == 100 and hud.pct.Text == "100%")
assert(hud.myTag.number.Text == "120/120" and #hud.ammo == 3)
for _, size in { vec(1280, 720), vec(1716, 699), vec(844, 390), vec(390, 844) } do
	cam.ViewportSize = size
	reset(3)
	draw()
	assert(hud.myTag.root.Visible and hud.botTag.root.Visible)
	assert(hud.myTag.y < size.Y and hud.botTag.y >= 23 * hud.botTag.scale.Scale)
	for _, x in { -61, 61 } do
		for _, z in { -97, 97 } do
			actor.x, actor.z = x, z
			draw()
			assert(hud.myTag.root.Visible and hud.myTag.y < size.Y)
		end
	end
end
cam.ViewportSize = vec(1280, 720)
reset(1)
if not testTouch then
	press("H")
	draw()
	assert(not hud.plates.Enabled and not hud.screen.Enabled)
	press("H")
	draw()
	assert(hud.plates.Enabled and hud.screen.Enabled)
	click(hud.clickShot)
else
	local attack = finger(1190, 605)
	endFinger(attack)
end
draw(35)
assert(hud.botTag.number.Text == "94/120" and hud.pct.Text == "25%" and actor.ammo == 2)
assert(hud.ammo[1].Size[1] == 1 and hud.ammo[3].Size[1] < 0.2)
press("R")
draw()
assert(actor.ammo == 2 and actor.charge == 25)
print("R/Y, overlay, charge, ammo and 4 aspect ratios OK")
