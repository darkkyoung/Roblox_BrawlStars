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
assert(actor.mode == 3 and cam.CFrame.Position.Y < 12)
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
local last = actor.yaw
press("V")
draw()
assert(actor.mode == 1 and actor.yaw == last)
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
print("Client OK", testTouch and "touch" or "desktop")
