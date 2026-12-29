local function draw(n)
	for _ = 1, n or 1 do
		run.Heartbeat:fire(1 / 60)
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
draw(6)
assert(view and view.id == 1 and actor.role == 1 and view.config.MoveSpeed == 10 and view.config.BoltSpeed == 47)
assert(view.units[4] and view.units[2].maxHp == 220 and view.units[3].maxHp == 85)
assert(math.abs(cam.CFrame.y.Y-math.cos(math.rad(67))) < 1e-5)
for _,depth in {48,165,63} do
	press("Z")
	draw()
	local top = cam:ViewportPointToRay(640,0)
	local bottom = cam:ViewportPointToRay(640,720)
	local function ground(ray)
		return (ray.Origin-ray.Direction*(ray.Origin.Y/ray.Direction.Y)).Z
	end
	assert(math.abs(ground(bottom)-ground(top)-depth)<0.001)
end
if testTouch then hud.openView.Activated:fire() else press("K") end
assert(hud.settings.Visible)
hud.minusView.depth.Activated:fire()
hud.plusView.pitch.Activated:fire()
hud.plusView.fov.Activated:fire()
draw()
assert(camera.depth==60 and cam.FieldOfView==10 and math.abs(cam.CFrame.y.Y-math.cos(math.rad(68))) < 1e-5)
for _=1,3 do hud.cycleView() draw() end
assert(camera.preset==1 and camera.depth==60)
for _,spec in {{"depth",48,129},{"pitch",55,80},{"fov",6,30}} do
	for _=1,100 do hud.plusView[spec[1]].Activated:fire() end
	assert(camera[spec[1]]==spec[3])
	for _=1,100 do hud.minusView[spec[1]].Activated:fire() end
	assert(camera[spec[1]]==spec[2])
end
hud.restoreView.Activated:fire()
hud.toggleSettings()
draw()
assert(not hud.settings.Visible and camera.depth==63 and camera.pitch==67 and cam.FieldOfView==9)
assert(not view.live and actor.ammo==3)
print("Live camera settings, presets, limits and reset OK")
if testTouch then
	local e = finger(90, 420)
	move(e, 90, 320)
	draw(48)
	endFinger(e)
else
	input.keys[K.W] = true
	draw(48)
	input.keys[K.W] = false
end
assert(actor.z < 54 and actor.z > 50)
if testTouch then
	local e = finger(990, 300)
	move(e, 1070, 300)
	endFinger(e)
else
	local e = { UserInputType = U.MouseButton1 }
	input.InputBegan:fire(e, false)
	input.InputEnded:fire(e)
end
draw(6)
assert(actor.ammo == 2)
local rigNow = view.rigs[view.id]
assert(#rigNow.cores>=1 and rigNow.bolts[1].Size.X==2 and rigNow.trails[1].Size.Z==3.7)
press("B")
draw(6)
local now = view.t
draw(6)
assert(view.t == now)
hud.editButton.Activated:fire()
hud.plusButtons[3].Activated:fire()
hud.apply.Activated:fire()
draw(6)
assert(view.config.MoveSpeed == 11)
press("B")
hud.change.Activated:fire()
draw(6)
assert(actor.role == 2 and actor.hp == 220)
press("C")
draw(6)
assert(actor.role == 3 and view.config.Range == 60)
press("C")
draw(6)
assert(actor.role == 1 and view.config.MoveSpeed == 11)
press("G")
draw(6)
assert(view.difficulty == 3)
local sim = rooms[1].s
sim.units[4].x, sim.units[4].z = 48, -6
draw(6)
assert(not view.units[4])
sim.units[1].x, sim.units[1].z = 48, 0
draw(6)
assert(view.units[4])
sim.units[1].charge = 100
draw(5)
press("R")
draw(6)
assert(actor.charge == 0 and actor.cast > 0)
draw(16)
assert(actor.cast == 0)
sim:hit(sim.units[4], sim.units[1], 500, { victims = {} })
draw(6)
assert(actor.hp == 0 and view.phase == "ko")
draw(108)
assert(actor.hp == 120 and actor.shield > 0)
local fake = {}
for i = 2, 7 do
	fake[i] = {}
	link.OnServerEvent:fire(fake[i], "join")
end
draw(6)
assert(#rooms == 2 and view.count == 6 and view.config.MoveSpeed == 10 and view.difficulty == 2)
assert(clients[fake[2]].id == 4 and clients[fake[6]].id == 6)
local old = rooms[1].s
link.OnServerEvent:fire(fake[2], "input", 0 / 0, 0, 0, true)
assert(rooms[1].inputs[4].x == 0)
link.OnServerEvent:fire(fake[2], "reset")
link.OnServerEvent:fire(fake[2], "config", view.config)
assert(old.live and old.t > 0)
press("B")
draw(6)
assert(not hud.editButton.Visible)
press("B")
for i = 2, 7 do
	players.PlayerRemoving:fire(fake[i])
end
draw(6)
assert(#rooms == 1 and view.count == 1)
hud.swap.Activated:fire()
draw()
assert(not view and #rooms == 0)
print("Team controls, character tuning, packets, 6 players + overflow and fallback OK")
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

press("M")
draw(10)
assert(view and yard.Parent==workspace and course.Parent==store)
local match = rooms[1].s
match.live = true
match.t = 3
draw(6)
assert(#view.pickups==1)
match.units[1].x,match.units[1].z = match.gems[1].x,match.gems[1].z
draw(20)
assert(#view.pickups==0 and view.player.gems==1 and view.score[1]==1)
match.units[1].gems=10
draw(5)
assert(view.lead==1 and view.hold>14)
match.hold = 0.01
draw(6)
assert(view.winner==1)
draw(315)
assert(not view.winner and view.score[1]==0 and #view.pickups==0)
print("Rejoin, replicated gems, hold, result, next match OK")
