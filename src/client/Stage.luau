local Kit = game.ReplicatedStorage.Rush
local C, F, G = require(Kit.Catalog), require(Kit.Fields), require(Kit.Geo)
local S, Fig, D = require(script.Parent.Shapes), require(script.Parent.Figures), require(script.Parent.Courts)
local cf, rot, vec = CFrame.new, CFrame.Angles, Vector3.new
local pi = math.pi
local M = {}
M.__index = M
local colors = C.teamColors
local gold, mint, white, night = "FFCA39", "61FFAC", "FFF7D8", "1A2F4A"
local function tag(parent, x, y, z, w, h)
	local pivot = S.box(parent, x, y, z, 0.1, 0.1, 0.1, white, nil, 1)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Indicator"
	gui.Size = UDim2.fromOffset(w, h)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Adornee = pivot
	gui.Parent = pivot
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = S.col(white)
	label.Text = ""
	label.TextSize = 13
	label.Font = Enum.Font.GothamBold
	label.TextStrokeColor3 = S.col(night)
	label.TextStrokeTransparency = 0.17
	label.Parent = gui
	return pivot, gui, label
end
local function bar(parent, size, pos, c, r)
	local a = Instance.new("Frame")
	a.Size = size
	a.Position = pos
	a.BackgroundColor3 = S.col(c)
	a.BorderSizePixel = 0
	a.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, r or 4)
	corner.Parent = a
	return a
end
local function actorView(m, p, localUser)
	local root = S.model(m, p.name)
	local rig = Fig.make(root, p.hero, p.paint)
	local ring = S.model(root, "Team")
	S.disc(ring, 0, 0.072, 0, 2.14, 0.08, night, 0.47)
	S.ring(ring, 0, 0.175, 0, 2.12, localUser and 0.39 or 0.22, colors[p.team], 16, 0, true)
	if localUser then
		S.ring(ring, 0, 0.17, 0, 2.48, 0.17, gold, 18, 0.22, true)
	end
	local anchor, gui, title = tag(root, 0, 6.15, 0, 94, 29)
	gui.SizeOffset = Vector2.new(0, 0.94)
	title.Size = UDim2.fromOffset(94, 17)
	title.TextSize = localUser and 14 or 12
	title.TextTruncate = Enum.TextTruncate.AtEnd
	local frame = bar(gui, UDim2.fromOffset(58, 9), UDim2.fromOffset(18, 18), night)
	local fill = bar(frame, UDim2.fromOffset(54, 5), UDim2.fromOffset(2, 2), localUser and mint or colors[p.team])
	local bubble = S.ball(root, 0, 2.4, 0, 5.2, 5.5, 5.2, colors[p.team], 1, true)
	return {
		root = root,
		rig = rig,
		ring = ring,
		anchor = anchor,
		gui = gui,
		title = title,
		fill = fill,
		bubble = bubble,
		yaw = 0,
	}
end
local function circle(parent, r, c)
	local mod = S.model(parent, "Zone")
	local fill = S.disc(mod, 0, 0.072, 0, r, 0.07, c, 0.69, true)
	S.ring(mod, 0, 0.15, 0, r - 0.15, 0.41, white, 40, 0.07, true)
	S.ring(mod, 0, 0.13, 0, r - 0.91, 0.16, c, 40, 0.13, true)
	return mod, fill
end
local function makeItem(m, k)
	local o = S.model(m, "Pickup")
	if k == "cell" then
		S.disc(o, 0, 0, 0, 1.03, 2.3, "35D9FF", 0.05, true)
		S.disc(o, 0, 1.24, 0, 1.07, 0.27, white)
		S.disc(o, 0, -1.24, 0, 1.07, 0.27, night)
		S.disc(o, 0, 1.52, 0, 0.54, 0.29, "298AEB")
	elseif k == "med" then
		S.round(o, 0, 0, 0, 3.06, 1.74, 2.62, 0.42, "FF548C")
		S.box(o, 0, 0.95, 0, 1.87, 0.17, 0.52, white)
		S.box(o, 0, 0.95, 0, 0.52, 0.17, 1.86, white)
		S.box(o, 0, 0, 1.32, 1.37, 0.38, 0.08, white)
		S.box(o, 0, 0, 1.32, 0.38, 1.37, 0.08, white)
	elseif k == "pulse" then
		S.parcel(o, 0, 0, 0, 2.5, night, "FF743E")
		S.ball(o, 0, 1.05, 0, 1.41, 1.41, 1.41, "FF8C24", nil, true)
	else
		S.parcel(o, 0, 0, 0, 2.26, "14C6DD", "D6FFFF")
		S.box(o, 0, 0, 0, 2.62, 2.41, 2.62, "61FDFF", nil, 0.71, true)
	end
	return o
end
function M.lobby(hero, paint)
	local m = S.model(workspace, "Showroom")
	local f = F.get("clash")
	local stage = D.build(m, f)
	stage:PivotTo(cf(0, -0.35, -9))
	-- A small raised turntable with the workshop in the distance.
	local pod = D.podium(m)
	pod:PivotTo(cf(-8, 3.9, 6))
	local a = Fig.make(m, hero, paint)
	local t = 0
	return {
		root = m,
		update = function(_, dt, camera)
			t += dt
			Fig.pose(
				a,
				cf(-8, 5.06 + 0.09 * math.sin(t * 2), 6) * rot(0, pi - 0.38 + 0.32 * math.sin(t * 0.8), 0),
				t,
				0,
				0
			)
			camera.FieldOfView = 32
			camera.CFrame = CFrame.lookAt(vec(-6, 10.35, 22.4), vec(-5.14, 7.34, 6))
			camera.Focus = cf(-8, 7, 6)
		end,
	}
end
function M.new(id, roster, me)
	local root = S.model(workspace, "ParcelRush")
	local f = F.get(id)
	local stage, blocks = D.build(root, f)
	local self = setmetatable({
		root = root,
		stage = stage,
		blocks = blocks,
		map = f,
		me = me,
		rigs = {},
		items = {},
		shots = {},
		warnings = {},
		fx = {},
		flags = {},
		aim = {},
		time = 0,
	}, M)
	for i, p in roster do
		self.rigs[i] = actorView(root, p, i == me)
	end
	if id == "push" then
		self.cart = Fig.truck(root)
		self.area, self.zoneFill = circle(root, 9, gold)
	elseif id == "zone" or id == "beacon" then
		self.area, self.zoneFill = circle(root, id == "zone" and 12 or 11, "25CFFF")
		self.nextMark = S.model(root, "Next")
		S.ring(self.nextMark, 0, 0.19, 0, id == "zone" and 11.85 or 3, 0.36, gold, 30, 0.22, true)
		local _, _, label = tag(self.nextMark, 0, 1.53, 0, 74, 23)
		label.Text = "NEXT"
		label.TextColor3 = S.col(gold)
		if id == "beacon" then
			self.drone = S.model(root, "Beacon")
			S.disc(self.drone, 0, 0, 0, 2.53, 1.33, night)
			S.disc(self.drone, 0, 0.77, 0, 2.23, 0.47, "34DBD5")
			S.disc(self.drone, 0, 2, 0, 0.18, 2.6, gold)
			S.ball(self.drone, 0, 3.07, 0, 1.67, 1.67, 1.67, gold, nil, true)
		end
	elseif id == "ball" then
		self.orb = S.model(root, "Rocket")
		S.ball(self.orb, 0, 0, 0, 3.35, 3.35, 3.35, "FF8C1C", nil, true)
		for j = 1, 3 do
			local p = S.disc(self.orb, 0, 0, 0, 1.69, 0.27, white)
			p.CFrame *= rot(j == 2 and pi / 2 or 0, 0, j == 3 and pi / 2 or 0)
		end
	elseif id == "raid" then
		self.charge = makeItem(root, "pulse")
	elseif id == "flag" then
		for j = 1, 2 do
			local pole = S.model(root, "Flag")
			S.flag(pole, 0, 0, colors[j])
			self.flags[j] = pole
		end
	elseif id == "boss" then
		self.robot = Fig.loader(root)
	end
	if f.island or id == "squad" then
		self.fence = {}
		for i = 1, 60 do
			self.fence[i] = S.box(root, 0, -50, 0, 1, 5, 1, "B46DFD", nil, 0.52, true)
		end
	end
	for i = 1, 12 do
		self.aim[i] = S.ball(root, 0, -30, 0, 0.34, 0.22, 0.56, white, 0.14, true)
	end
	self.cursor = S.model(root, "Reticle")
	S.ring(self.cursor, 0, 0, 0, roster[me].hero == 5 and 6.7 or 1.05, 0.18, white, 22, 0.09, true)
	return self
end
local function reconcile(list, rows, spawn)
	for _, r in list do
		r.live = false
	end
	for _, v in rows do
		local r = list[v.id]
		if not r then
			r = { m = spawn(v), x = v.x, z = v.z }
			list[v.id] = r
		end
		r.live = true
	end
	for i, r in list do
		if not r.live then
			r.m:Destroy()
			list[i] = nil
		end
	end
end
function M:snapshot(w)
	self.age = 0
	self.w = w
	for i, a in w.actors do
		local v = self.rigs[i]
		if v.had == nil or v.had ~= (a.hp > 0) or G.len(v.x - a.x, v.z - a.z) > 9 then
			v.x, v.z = a.x, a.z
			v.yaw = math.atan2(-a.ax, -a.az)
		end
		v.had = a.hp > 0
		v.gui.Enabled = v.had
		v.fill.Size = UDim2.fromOffset(math.max(0, 54 * a.hp / a.max), 5)
		local badge = a.carry > 0 and ("  ◆" .. a.carry) or a.bonus > 0 and ("  +" .. a.bonus) or ""
		v.title.Text = (i == self.me and "▼ 나" or a.name) .. badge
		v.title.TextColor3 = S.col(i == self.me and gold or white)
		if a.carry > 0 and not v.cargo and self.map.id == "relay" then
			v.cargo = makeItem(v.root, "box")
		elseif a.carry == 0 and v.cargo then
			v.cargo:Destroy()
			v.cargo = nil
		end
		if not v.had then
			v.rig.m:PivotTo(cf(0, -80, 0))
			v.ring:PivotTo(cf(0, -80, 0))
			v.bubble.Transparency = 1
		end
	end
	reconcile(self.items, w.items, function(p)
		return makeItem(self.root, p.kind)
	end)
	reconcile(self.shots, w.shots, function(p)
		local m = S.model(self.root, "Pulse")
		local color = p.team == 0 and "FF4A3A" or p.kind == "aid" and "57FFAA" or colors[p.team]
		local d = p.r * 2
		S.ball(m, 0, 0, 0, d, d, d, color, 0, true)
		S.ball(m, 0, 0, -p.r * 0.68, d * 0.61, d * 0.61, d * 0.61, white, 0, true)
		S.ball(m, 0, 0, p.r * 1.24, d * 0.74, d * 0.74, 3.63 * p.r, color, 0.46, true)
		return m
	end)
	reconcile(self.warnings, w.blasts, function(b)
		local m = S.model(self.root, "Warning")
		local danger = b.team ~= w.actors[self.me].team
		local color = danger and "FF323F" or "30C5FF"
		if b.dx ~= 0 or b.dz ~= 0 then
			S.beam(m, b.x, b.z, b.x + b.dx, b.z + b.dz, 0.41, 2 * b.r, 0.09, color, 0.43, true)
		else
			S.disc(m, b.x, 0.32, b.z, b.r, 0.09, color, 0.54, true)
			S.ring(m, b.x, 0.405, b.z, b.r, 0.21, color, 26, 0, true)
		end
		if b.owner ~= 0 then
			local p = S.ball(m, b.ox, 2, b.oz, 1.94, 1.94, 1.94, color, 0, true)
			p.Name = "Lob"
		end
		return m
	end)
	for _, e in w.fx do
		local kind, x, z, team, n = table.unpack(e)
		local c = colors[team] or "FF4536"
		if #self.fx > 64 then
			break
		end
		if kind == "hit" or kind == "heal" or kind == "score" then
			local anchor, _, label = tag(self.root, x, 6.3, z, 110, 31)
			label.Text = (kind == "hit" and "−" or "+") .. tostring(n)
			label.TextSize = kind == "score" and 22 or 17
			label.TextColor3 = S.col(kind == "heal" and mint or kind == "score" and gold or "FFF4EC")
			table.insert(self.fx, { m = anchor, text = label, x = x, z = z, age = 0, life = 0.57 })
		else
			local radius = math.max(1, n)
			local p = S.ball(self.root, x, 1.4, z, 1, 0.9, 1, c, 0.3, true)
			table.insert(self.fx, { m = p, r = radius, age = 0, life = kind == "ko" and 0.42 or 0.26 })
		end
	end
end
function M:update(dt, view)
	local w = self.w
	self.time += dt
	self.age = math.min(0.093, self.age + dt)
	local time = self.time
	for i, a in w.actors do
		if a.hp <= 0 then
			continue
		end
		local r = self.rigs[i]
		local ease = 1 - math.exp(-dt * (i == self.me and 30 or 21))
		local u, v = a.vx * self.age, a.vz * self.age
		if math.abs(a.vx) > 24 or math.abs(a.vz) > 24 then
			u, v = 0, 0
		end
		r.x += (a.x + u - r.x) * ease
		r.z += (a.z + v - r.z) * ease
		local target = math.atan2(-a.ax, -a.az)
		r.yaw += math.atan2(math.sin(target - r.yaw), math.cos(target - r.yaw)) * math.min(dt * 23, 1)
		local pose = cf(r.x, 0.07, r.z) * rot(0, r.yaw, 0)
		Fig.pose(
			r.rig,
			pose,
			time + i,
			math.clamp(G.len(a.vx, a.vz) / 14, 0, 1),
			math.min(1, a.delay * 3),
			view or 1
		)
		r.ring:PivotTo(cf(r.x, 0, r.z))
		r.anchor.Position = vec(r.x, 6.55, r.z)
		if r.cargo then
			r.cargo:PivotTo(pose * cf(0, 3.43, 1.76))
		end
		r.bubble.Transparency = if a.flash then 0.48 elseif a.safe or a.shield then 0.74 else 1
		if a.flash or a.safe or a.shield then
			r.bubble.Color = S.col(a.flash and "FFB297" or a.safe and white or colors[a.team])
			r.bubble.Position = vec(r.x, 2.48, r.z)
		end
	end
	for _, p in w.items do
		self.items[p.id].m:PivotTo(
			cf(p.x, 1.92 + 0.27 * math.sin(time * 3 + p.id), p.z) * rot(0, time * 0.95 + p.id, 0)
		)
	end
	for _, p in w.shots do
		local r = self.shots[p.id]
		local f = math.min(1, dt * 38)
		r.x += (p.x + p.vx * self.age - r.x) * f
		r.z += (p.z + p.vz * self.age - r.z) * f
		r.m:PivotTo(cf(r.x, 2.09, r.z) * rot(0, math.atan2(-p.vx, -p.vz), 0))
	end
	for _, b in w.blasts do
		if b.owner ~= 0 then
			local q = math.clamp(1 - (b.left - self.age) / b.life, 0, 1)
			self.warnings[b.id].m.Lob.Position =
				vec(b.ox + (b.x - b.ox) * q, 1 + math.sin(q * pi) * 10, b.oz + (b.z - b.oz) * q)
		end
	end
	for i = #self.fx, 1, -1 do
		local p = self.fx[i]
		p.age += dt
		local k = p.age / p.life
		if k >= 1 then
			p.m:Destroy()
			table.remove(self.fx, i)
		elseif p.text then
			p.m.Position = vec(p.x + 0.51, 6.32 + 3.33 * k, p.z - 0.73 - k)
			p.text.TextTransparency = k * k
			p.text.TextStrokeTransparency = 0.15 + 0.85 * k
		else
			local d = p.r * (1 - (1 - k) ^ 3) * 2
			p.m.Size = vec(math.max(0.05, d), math.max(0.08, d * 0.43), math.max(0.05, d))
			p.m.Transparency = 0.25 + 0.75 * k
		end
	end
	if self.area then
		local a = w.ring or w.cart
		self.area:PivotTo(cf(a.x, 0.2, a.z))
		self.zoneFill.Color = S.col(a.team == 3 and "FFAE44" or colors[a.team] or "CDEEFF")
		if self.cart then
			self.cart:PivotTo(cf(a.x, 0, a.z) * rot(0, 0.25, 0))
		else
			local nodes = self.drone and self.map.route or self.map.marks
			local p = nodes[a.idx % #nodes + 1]
			self.nextMark:PivotTo(cf(p.x, 0, p.z))
			if self.drone then
				self.drone:PivotTo(cf(a.x, 2.4 + math.sin(time * 3) * 0.5, a.z))
			end
		end
	elseif self.orb then
		local b = w.ball
		local a = w.actors[b.owner]
		self.orb:PivotTo(
			cf(b.x + (a and a.ax * 2.6 or 0), 1.72, b.z + (a and a.az * 2.6 or 0)) * rot(time, 0, time * 0.63)
		)
	elseif self.charge then
		local p = w.pulse
		self.charge:PivotTo(cf(p.x, p.owner == 0 and 1.76 or 5.22, p.z) * rot(0, time * 0.84, 0))
	elseif self.robot then
		self.robot:PivotTo(cf(w.boss.x, math.sin(time * 3) * 0.28, w.boss.z) * rot(0, 0.13 * math.sin(time * 2), 0))
	end
	if w.flags then
		for j, f in w.flags do
			self.flags[j]:PivotTo(cf(f.x, f.owner > 0 and 2.22 or 0.2, f.z))
		end
	end
	if w.storm and (not self.lastStorm or self.lastStorm ~= w.storm.r) then
		local h = w.storm
		self.lastStorm = h.r
		for i, p in self.fence do
			local a = 2 * pi * i / #self.fence
			p.Size = vec(h.r * 0.107, 5, 0.67)
			p.CFrame = cf(h.x + h.r * math.sin(a), 2.56, h.z + h.r * math.cos(a)) * rot(0, a, 0)
		end
	end
end
function M:guide(a, x, z, d, camera, view, watch)
	local r = self.rigs[self.me]
	local k = C.heroes[a.hero]
	local kick = self.w.ball and a.carry > 0
	local lob = a.hero == 5 and not kick
	local range = if kick then 54 elseif lob then math.clamp(d, 1, k.range) else k.range
	local avail = (lob and 1 or math.min(1, G.wall(self.map, r.x, r.z, x * range, z * range, 0.52))) * range
	for i, p in self.aim do
		local t = i / 13
		if a.hp > 0 then
			p.CFrame = cf(r.x + x * avail * t, lob and (math.sin(t * pi) * 10 + 1) or 0.67, r.z + z * avail * t)
				* rot(0, math.atan2(x, z), 0)
		else
			p.Position = vec(0, -50, 0)
		end
	end
	local dist = if lob then range else math.min(d, avail)
	self.cursor:PivotTo(a.hp > 0 and cf(r.x + x * dist, 0.61, r.z + z * dist) or cf(0, -80, 0))
	if self.prevCamera == view and (view == 1 or self.time < self.nextFade) then
		return
	end
	if self.prevCamera ~= view then
		for _, rig in self.rigs do
			rig.gui.SizeOffset = Vector2.new(0, view == 1 and 0.94 or 0.35)
		end
	end
	self.prevCamera = view
	self.nextFade = self.time + 0.04
	r = self.rigs[watch or self.me]
	local eye = camera.CFrame.Position
	local dx, dz = eye.X - r.x, eye.Z - r.z
	for _, row in self.blocks do
		local fade = false
		if view ~= 1 then
			local t = G.wall(row.bounds, r.x, r.z, dx, dz, 1.5)
			fade = t <= 1 and t * eye.Y < row.top + 1
		end
		if row.fade ~= fade then
			for _, p in row.parts do
				p.LocalTransparencyModifier = fade and 0.89 or 0
			end
			row.fade = fade
		end
	end
end
return M
