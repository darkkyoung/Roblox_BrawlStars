-- Same joint-local tracks as WindyV2_Air.blend. The physics root is cosmetic only.
local base = script.Parent
local Geometry = require(base:WaitForChild("Geometry"))
local Pieces = require(base:WaitForChild("Pieces"))
local rigData = require(base:WaitForChild("Tracks"))
local clips = rigData.clips
local cf, rot, rad = CFrame.new, CFrame.Angles, math.rad
local id = cf(0, 0, 0)
for _, clip in clips do
	for _, path in clip[2] do
		for i, v in path do
			path[i] = cf(v[4], v[5], v[6]) * rot(rad(v[1]), rad(v[2]), rad(v[3]))
		end
	end
end
local function sample(clip, key, u)
	local keys = clip[2][key]
	if not keys then
		return id
	end
	local j = math.clamp(u, 0, 1) * (#keys - 1)
	local a = math.min(math.floor(j), #keys - 2)
	return keys[a + 1]:Lerp(keys[a + 2], j - a)
end
-- Re-use the same reference line as Duel:guide. Cancel visual bob at the barrel.
local function sight(pose, angle, kick)
	return pose * cf(0, 2, 0) * rot(angle, 0, 0) * cf(0, 0, -1.1173228 + 0.72 * kick)
end
local W = {}
function W.create(parent)
	local r = { model = Instance.new("Model"), rows = rigData.bones, nodes = {}, keep = {}, joints = {} }
	r.links = {}
	r.model.Name = "Windy"
	local ok, why = pcall(Geometry.load, base:WaitForChild("WindyData"), r)
	if not ok then
		r.model:ClearAllChildren()
		for _, it in r.keep do
			it:Destroy()
		end
		r.keep = {}
		r.nodes = {}
		r.model.Name = "Windy_Parts"
		warn("[Windy] EditableMesh or EditableImage unavailable, using animated parts. " .. tostring(why))
		Pieces.build(r)
	end
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(0.1, 0.1, 0.1)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanTouch = false
	root.CanQuery = false
	root.Parent = r.model
	r.nodes.Root = root
	r.model.PrimaryPart = root
	local offsets = { Root = id }
	for _, row in r.rows do
		local key, p = row[1], row[2]
		local part = r.nodes[key]
		part.Anchored = false
		part.Massless = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CFrame = cf(row[9], row[10], row[11])
		offsets[key] = cf(-row[6], -row[7], -row[8])
		local rest = offsets[p] * cf(row[3], row[4], row[5])
		local motor = Instance.new("Motor6D")
		motor.Name = key .. "Joint"
		motor.C0 = rest
		motor.C1 = offsets[key]
		motor.Part0 = r.nodes[p]
		motor.Part1 = part
		motor.Parent = motor.Part0
		r.links[key] = motor
		table.insert(r.joints, { motor = motor, key = key, rest = rest })
	end
	local flash = Instance.new("Highlight")
	flash.FillColor = Color3.fromHex("FFB4A0")
	flash.OutlineTransparency = 0.12
	flash.OutlineColor = Color3.fromHex("391525")
	flash.DepthMode = Enum.HighlightDepthMode.Occluded
	flash.Adornee = r.model
	flash.Enabled = false
	flash.Parent = r.model
	r.flash = flash
	r.model.Parent = parent
	return r
end
-- Keep the two mitten centers on separate grips, distributing the adjustment
-- along the sleeve instead of displacing the wrist by the whole difference.
local function shift(m, parent, d, w)
	m.C0 = parent:Inverse() * cf(d.X * w, d.Y * w, d.Z * w) * parent * m.C0
end
local function grip(links, body, side, point)
	local shoulder, elbow, wrist = links["Arm" .. side], links["Elbow" .. side], links["Hand" .. side]
	local upper = body * shoulder.C0 * shoulder.C1:Inverse()
	local lower = upper * elbow.C0 * elbow.C1:Inverse()
	local delta = point.Position - (lower * wrist.C0 * wrist.C1:Inverse()).Position
	shift(shoulder, body, delta, 0.19)
	shift(elbow, upper, delta, 0.40)
	shift(wrist, lower, delta, 0.41)
end
function W.draw(r, a, pose, angle, dt, yaw)
	if r.actor ~= a then
		r.actor = a
		r.clock = 0
		r.run = 0
		r.kick = 0
		r.hit = 0
		r.shot = 1
		r.pain = 1
		r.fall = 0
		r.energy = a.energy
		r.clip = clips.Fire
	end
	r.clock += dt
	r.run += (math.clamp(a.speed / 16, 0, 1) - r.run) * (1 - math.exp(-dt * 24))
	if a.kick > r.kick then
		r.shot = 0
		r.clip = if a.energy < r.energy - 20 then clips.Pulse else clips.Fire
	end
	if a.flash > r.hit then
		r.pain = 0
	end
	r.hit = a.flash
	r.kick = a.kick
	r.energy = a.energy
	r.shot += dt
	r.pain += dt
	local dead = a.hp <= 0
	if dead then
		r.fall += dt
	end
	local idle = r.clock / clips.Idle[1] % 1
	local run = a.walk / (math.pi * 2) % 1
	local spawn = r.clock / clips.Spawn[1]
	local shot = r.shot / r.clip[1]
	local wound = r.pain / clips.Hit[1]
	r.flash.Enabled = true
	r.flash.FillTransparency = if dead then 1 else 1 - 0.64 * math.min(a.flash / 0.16, 1)
	local pitch = if dead then 0 else math.clamp(angle, -1.12, 0.65)
	local across = math.clamp((a.vx * math.cos(yaw) + a.vz * math.sin(yaw)) / 16, -1, 1)
	local advance = (a.vx * math.sin(yaw) - a.vz * math.cos(yaw)) / 16
	local direction = if advance < -0.2 then -1 else 1
	local stride = (direction * run) % 1
	local anchor = pose
	local rise = sample(clips.Run, "Root", stride)
	if dead then
		anchor = pose
			* cf(0, 0.038 * math.min(r.fall / clips.Down[1], 1), 0)
			* sample(clips.Down, "Root", r.fall / clips.Down[1])
	else
		anchor = pose * id:Lerp(rise, r.run)
		if spawn < 1 then
			anchor = anchor * sample(clips.Spawn, "Root", spawn)
		end
	end
	if r.fall > 1.45 then
		anchor = cf(0, -15, 0)
	end
	-- Interpolation can lower a sole between authored contacts, especially while stopping.
	local swing, low = id, 0
	for _, j in r.joints do
		local k = j.key
		local m = sample(clips.Idle, k, idle):Lerp(sample(clips.Run, k, stride), r.run)
		if dead then
			m = sample(clips.Down, k, r.fall / clips.Down[1])
		else
			if spawn < 1 then
				m = m * sample(clips.Spawn, k, 0):Inverse() * sample(clips.Spawn, k, spawn)
			end
			if shot < 1 then
				m = m * sample(r.clip, k, 0):Inverse() * sample(r.clip, k, shot)
			end
			if wound < 1 then
				m = m * sample(clips.Hit, k, 0):Inverse() * sample(clips.Hit, k, wound)
			end
			if k == "Body" then
				m = rot(0.20 * pitch, 0, -0.045 * across) * m
			elseif k == "Head" then
				m = rot(0.48 * pitch, 0, 0.025 * across) * m
			elseif k == "ArmR" or k == "ArmL" then
				m = rot(0.82 * pitch, 0, 0) * m
			elseif k == "ThighR" or k == "ThighL" then
				m = rot(0, -across * direction * 1.08, 0) * m
				swing = m
			elseif k == "BootR" or k == "BootL" then
				-- Each boot follows its thigh in the exported parent-first sequence.
				local ankle = swing * cf(0, -0.525, 0) * m
				low = math.min(
					low,
					anchor.Position.Y
						+ 1.366
						+ math.min(
							(ankle * cf(0, -0.841, -0.765)).Position.Y,
							(ankle * cf(0, -0.841, 0.409)).Position.Y
						)
				)
			end
		end
		if k == "Air" and not dead then
			m = j.rest:Inverse() * (anchor * cf(0, -low, 0)):Inverse() * sight(pose, angle, a.kick)
		elseif k == "Needle" then
			m = rot(rad(88 - 1.20 * a.energy) + a.kick * 1.3, 0, 0)
		elseif k == "Rotor" then
			local turn = 1 - (1 - math.min(1, shot)) ^ 2
			m = rot(0, math.pi * (if r.clip == clips.Pulse then 2 else 1) * turn, 0)
		elseif k == "Ring" then
			m = id
			r.nodes.Ring.Color =
				Color3.fromHex(if a.kick > 0 then "FFFFFF" elseif a.energy >= 100 then "FFF593" else "9EEFFF")
		end
		j.motor.C0 = j.rest * m
	end
	r.nodes.Root.CFrame = anchor * cf(0, -low, 0)
	if not dead then
		local links = r.links
		local body = links.Body.C0 * links.Body.C1:Inverse()
		local barrel = links.Air.C0
		grip(links, body, "L", barrel * cf(-0.38, -0.075, 0.14))
		grip(links, body, "R", barrel * cf(0.38, -0.085, 0.31))
	end
end
return W
