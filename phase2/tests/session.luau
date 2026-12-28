local function draw(count)
	for _ = 1, count or 1 do
		run.render(1 / 60)
	end
end
local function press(k)
	input.InputBegan:fire({ KeyCode = K[k], UserInputType = U.Keyboard }, false)
end
local function button(n)
	hud.safe:GetChildren()[1]:GetChildren()[n + 1].Activated:fire({}, 1)
end
draw()
assert(not players.CharacterAutoLoads and actor.mode == 1)
local first = cam.CFrame.Position
if testTouch then
	local left = { Position = vec(150, 460), UserInputType = U.Touch }
	input.InputBegan:fire(left, false)
	left.Position = vec(150, 380)
	input.InputChanged:fire(left)
	draw(30)
	input.InputEnded:fire(left)
	local right = { Position = vec(890, 360), UserInputType = U.Touch }
	input.InputBegan:fire(right, false)
	draw()
	input.InputEnded:fire(right)
else
	input.keys[K.W] = true
	draw(30)
	input.keys[K.W] = false
	pointer = vec(890, 360)
	draw()
end
assert(math.abs(actor.z - 15) < 0.001 and math.abs(actor.yaw - math.pi / 2) < 0.001)
button(2)
draw()
assert(actor.mode == 2 and math.abs(actor.x) < 0.001)
assert(cam.CFrame.Position.X < -10)
press("Three")
draw()
assert(actor.mode == 3 and cam.CFrame.Position.Y < 12 and hud.sight.Enabled)
if testTouch then
	local right = { Position = vec(910, 410), UserInputType = U.Touch, Delta = vec(60, 15) }
	input.InputBegan:fire(right, false)
	input.InputChanged:fire(right)
	input.InputEnded:fire(right)
else
	delta = vec(60, 15)
	draw()
	delta = vec()
	assert(input.MouseBehavior == Enum.MouseBehavior.LockCenter)
	hud.screen.Enabled = true
	press("H")
	assert(not hud.screen.Enabled)
	press("H")
	assert(hud.screen.Enabled)
end
assert(actor.tilt ~= 0)
local _, _, _, last = duel:guide()
press("V")
draw()
assert(actor.mode == 1 and actor.yaw == last and not hud.sight.Enabled)
press("Two")
press("R")
draw()
assert(actor.mode == 2 and actor.z == 23 and actor.yaw == 0)
press("One")
draw()
assert((cam.CFrame.Position - first).Magnitude < 0.001)
input.keys[K.W] = true
menu.MenuIsOpen = true
draw(12)
assert(actor.z == 23)
menu.MenuIsOpen = false
input.WindowFocusReleased:fire()
draw(12)
assert(actor.z == 23)
input.WindowFocused:fire()
draw(60)
input.keys[K.W] = false
assert(math.abs(actor.z - 7) < 0.001)
actor.x = 2.97
actor.yaw = -math.pi / 2
press("Three")
draw()
assert(course.W03.Block.LocalTransparencyModifier > 0.8)
press("One")
draw()
assert(course.W03.Block.LocalTransparencyModifier == 0)
button(4)
draw()
assert(actor.x == 0 and actor.z == 23)
-- Start a fresh trial, fire one shot, change lens in flight and freeze before impact.
button(5)
press("X")
assert(comparing and duel.stats[1].shots == 0)
press("B")
draw()
pointer = vec(640, 170)
local fire = { Position = vec(644, 170), UserInputType = testTouch and U.Touch or U.MouseButton1 }
input.InputBegan:fire(fire, false)
draw(2)
input.InputEnded:fire(fire)
assert(duel.phase == "live" and #duel.shots == 1 and actor.ammo == 3)
press("Two")
press("B")
local t = duel.t
draw(40)
assert(comparing and duel.t == t and duel.bot.hp == 120)
press("B")
draw(18)
assert(duel.stats[1].hits == 1 and duel.stats[2].shots == 0 and duel.bot.hp == 98)
actor.energy = 100
press("E")
draw()
assert(duel.shots[1].big and actor.energy == 0)
press("Three")
draw(95)
assert(duel.stats[2].shots == 1 and actor.hp < 120 and duel.stats[3].taken > 0)
press("R")
assert(duel.stats[1].dealt == 22 and actor.mode == 3 and duel.phase == "ready")
press("B")
press("X")
press("B")
assert(duel.stats[1].dealt == 0 and duel.stats[3].seconds == 0)
press("Two")
draw()
input.InputBegan:fire(fire, false)
draw(1)
input.InputEnded:fire(fire)
draw(15)
assert(botRig.amount.Visible and botRig.amount.Text == "−22")
for _ = 1, 1200 do
	draw()
	if duel.phase == "ko" then
		break
	end
end
assert(duel.phase == "ko" and actor.hp == 0)
draw(115)
assert(duel.phase == "ready" and actor.hp == 120 and actor == duel.player and actor.mode == 2)
press("Three")
draw()
assert(hud.sight.Enabled and cam.FieldOfView == 56)
local ray = cam:ViewportPointToRay(640, 360)
local center = ray.Origin + ray.Direction * ((2 - ray.Origin.Y) / ray.Direction.Y)
assert(math.abs(center.X - duel.bot.x) < 1e-5 and math.abs(center.Z - duel.bot.z) < 1e-5)
press("B")
draw()
assert(not hud.sight.Enabled)
press("B")
draw()
input.InputBegan:fire(fire, false)
draw()
input.InputEnded:fire(fire)
draw(14)
assert(duel.bot.hp == 98 and duel.stats[3].hits == 1)
-- Verify the actual desktop/touch handlers rotate the barrel, not just the view.
for _, sign in { -1, 1 } do
	press("R")
	draw()
	input.InputBegan:fire(fire, false)
	if testTouch then
		fire.Delta = vec(0, sign * 140)
		input.InputChanged:fire(fire)
	else
		delta = vec(0, sign * 190)
	end
	draw()
	input.InputEnded:fire(fire)
	delta = vec()
	local q = duel.shots[1]
	assert(q.spatial and q.dy * sign < 0)
	assert((dummy.lamp.Position.Y - 2) * sign < 0)
	assert(math.abs(dummy.bolts[1].Position.Y - q.y) < 1e-5)
	local vx, vy, vz, _, d = duel:aim()
	local line = cam:ViewportPointToRay(640, 360)
	local goal = vec(actor.x + vx * d, 2 + vy * d, actor.z + vz * d)
	assert((line.Origin + line.Direction * (goal - line.Origin).Magnitude - goal).Magnitude < 1e-4)
	press("Two")
	draw(50)
	assert(duel.bot.hp == 120)
	press("Three")
end
print("Client OK", testTouch and "touch" or "desktop")
