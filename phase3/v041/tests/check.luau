local rig = dummy.windy
assert(#rig.joints == 19 and rig.actor == actor)
if simulateFailure then
	assert(failures == 1 and rig.model.Name == "Windy_Parts" and #rig.keep == 0)
else
	assert(failures == 0 and rig.model.Name == "Windy")
	assert(madeV == 10978 and madeF == 21384 and madeM == 19 and #rig.keep == 20)
end
for _, j in rig.joints do
	assert(j.motor.Part0 and j.motor.Part1 and not j.motor.Part1.CanCollide)
end
local function capture(name)
	if testTouch or simulateFailure then
		return
	end
	local function out(k, q)
		local dat = { "POSE", name, k }
		for _, v in { q.Position, q.x, q.y, q.z } do
			for _, n in { v.X, v.Y, v.Z } do
				assert(n == n)
				table.insert(dat, tostring(n))
			end
		end
		print(table.concat(dat, " "))
	end
	local global = { [rig.nodes.Root] = rig.nodes.Root.CFrame }
	for _, j in rig.joints do
		local m = j.motor
		global[m.Part1] = global[m.Part0] * m.C0 * m.C1:Inverse()
		out(j.key, global[m.Part1])
	end
	out("Gun", dummy.gun.CFrame)
	out("Lamp", dummy.lamp.CFrame)
	out("Camera", cam.CFrame)
end
press("R")
draw(65)
capture("idle")
local now = rig.clock
press("B")
draw(20)
assert(now == rig.clock)
press("B")
input.keys[K.W] = true
draw(17)
assert(rig.run > 0.9)
capture("run")
input.keys[K.W] = false
assert(duel:fire(false, false))
draw(2)
assert(rig.shot < 0.1 and rig.clip[1] == 0.19)
capture("fire")
draw(18)
actor.energy = 100
assert(duel:fire(false, true))
draw(3)
assert(rig.shot < 0.1 and rig.clip[1] == 0.34)
capture("pulse")
actor.flash = 0.16
draw(2)
assert(rig.flash.Enabled and rig.pain < 0.1)
capture("hit")
actor.hp = 0
duel.result = "다시 도전"
duel.phase = "ko"
duel.wait = 1.75
draw(46)
assert(rig.fall > 0.65 and rig.nodes.Root.CFrame.Position.Y > 0)
capture("down")
draw(62)
assert(actor.hp == 120 and rig.clock < 0.1)
capture("spawn")
print("Windy OK", simulateFailure and "native parts" or "baked", #rig.joints, madeV, madeF, madeU)
assert(dummy.gun.Transparency == 1 and dummy.lamp.Transparency == 1)
assert(rig.flash.Enabled and rig.flash.OutlineTransparency < 0.5)
local function checkAim(label)
	local _, _, _, yaw, elev = duel:guide()
	local ref = CFrame.new(actor.x, 2, actor.z) * CFrame.Angles(0, -yaw, 0) * CFrame.Angles(elev, 0, 0)
	local global = { [rig.nodes.Root] = rig.nodes.Root.CFrame }
	for _, j in rig.joints do
		local m = j.motor
		local pivot = global[m.Part0] * m.C0
		global[m.Part1] = pivot * m.C1:Inverse()
		if j.key == "Air" or j.key == "Ring" then
			local depth = if j.key == "Air" then 1.1173228 else 1.6421259
			local expected = ref * CFrame.new(0, 0, -depth + 0.72 * actor.kick)
			assert((pivot.Position - expected.Position).Magnitude < 1e-5, label)
			assert((pivot.z - expected.z).Magnitude < 1e-5, label)
		end
	end
	local barrel = rig.nodes.Root.CFrame * rig.links.Air.C0
	assert((global[rig.nodes.HandL].Position - (barrel * CFrame.new(-0.38, -0.075, 0.14)).Position).Magnitude < 1e-5)
	assert((global[rig.nodes.HandR].Position - (barrel * CFrame.new(0.38, -0.085, 0.31)).Position).Magnitude < 1e-5)
	capture(label)
	return elev
end
press("R")
draw(65)
for i, key in { "One", "Two", "Three" } do
	press(key)
	draw(4)
	assert(actor.mode == i)
	checkAim("mode" .. i)
	if i == 3 then
		actor.tilt = -23
		draw(3)
		assert(checkAim("up") > 0)
		actor.tilt = 43
		draw(3)
		assert(checkAim("downaim") < 0)
		assert(duel:fire(false, false))
		draw(1)
		checkAim("recoil")
	end
end
print("Air and Ring aligned at rest, elevated, depressed, recoiling")
