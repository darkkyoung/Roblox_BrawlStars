local F = script.Parent
local R = require(F:WaitForChild("Roles"))
local L = require(F:WaitForChild("Yard"))
local P = require(F:WaitForChild("Proxy"))
local M = require(F:WaitForChild("Motion"))
local D = require(F:WaitForChild("Duel"))
local V = {}
V.__index = V
local function tile(group, x, z, w, d, h, hex, y)
	local p = Instance.new("Part")
	p.Anchored, p.CanTouch, p.CanQuery, p.CanCollide = true, false, false, false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Size = Vector3.new(w, h, d)
	p.Color = Color3.fromHex(hex)
	p.CFrame = CFrame.new(x, y or h / 2, z)
	p.Parent = group
	return p
end
function V.new(yard)
	local self = setmetatable({
		rigs = {},
		map = { walls = {} },
		events = {},
		shots = {},
		units = {},
		byId = {},
		groups = {},
		tags = {},
		difficulty = 2,
		exercise = 3,
		teamMode = true,
	}, V)
	self.decor = Instance.new("Folder")
	self.decor.Name = "TeamCourt"
	self.decor.Parent = workspace
	self.pickups, self.connections = {}, {}
	self.mine = yard:WaitForChild("Mine")
	for i,g in R.grass do
		local group = yard:WaitForChild(g.id)
		self.groups[i] = group
		self.connections[i] = group.ChildAdded:Connect(function(part)
			part.LocalTransparencyModifier = self.tags[i] or 0
		end)
	end
	return self
end
function V:destroy()
	self.decor:Destroy()
	for i,group in self.groups do
		self.connections[i]:Disconnect()
		self.tags[i] = 0
		for _,part in group:GetChildren() do part.LocalTransparencyModifier = 0 end
	end
	for _,part in self.mine:GetChildren() do part.LocalTransparencyModifier = 0 end
	for _, p in self.rigs do
		p.root:Destroy()
	end
end
local keys = {
	"id",
	"x",
	"z",
	"yaw",
	"hp",
	"maxHp",
	"ammo",
	"reload",
	"charge",
	"walk",
	"speed",
	"flash",
	"kick",
	"wind",
	"cast",
	"heading",
	"popup",
	"damage",
	"shield",
	"dead",
	"regen",
	"radius",
	"human",
	"hidden",
	"gems",
}
function V:receive(data)
	if not data.config and not self.config then
		return
	end
	if self.id ~= data.id then
		for _, p in self.rigs do
			p.root:Destroy()
		end
		self.rigs, self.units = {}, {}
	end
	self.id = data.id
	self.gems, self.lead, self.hold = data.gems, data.lead, data.hold
	self.winner, self.restart, self.remaining = data.winner, data.restart, data.remaining
	local me = data.id <= 3 and 1 or 2
	local units = {}
	for _, row in data.units do
		local a = {}
		for j, k in keys do
			a[k] = row[j]
		end
		a.team, a.role, a.w, a.h = a.id <= 3 and 1 or 2, (a.id - 1) % 3 + 1, L.w, L.h
		local old = self.units[a.id]
		if old and old.hp > 0 and a.hp > 0 and (a.x - old.x) ^ 2 + (a.z - old.z) ^ 2 < 36 then
			a.tx, a.tz = a.x, a.z
			a.x, a.z = old.x, old.z
			if a.id == self.id and (data.t > 0 or self.t == 0) then
				a.yaw = old.yaw
			end
		end
		units[a.id] = a
		if not self.rigs[a.id] then
			self.rigs[a.id] = P.create(a.id ~= self.id, a.role, a.team ~= me)
		end
	end
	for i, p in self.rigs do
		if not units[i] then
			p.root.Parent = nil
		else
			p.root.Parent = workspace
		end
	end
	self.units, self.player = units, units[self.id]
	self.phase = self.player.hp > 0 and "live" or "ko"
	self.t, self.count, self.config, self.stats, self.difficulty, self.score, self.live =
		data.t, data.users, data.config or self.config, data.stats or self.stats, data.difficulty, data.score, data.live
	self.wait, self.result = self.player.dead, "부활"
	self.byId, self.map.walls = {}, {}
	for _, w in L.walls do
		local b = table.clone(w)
		if b.kind == "drill" then
			continue
		end
		if b.kind == "crate" then
			b.hp = data.boxes[b.id]
			if not b.hp then
				continue
			end
		end
		self.byId[b.id] = b
		table.insert(self.map.walls, b)
	end
	local last = {}
	for _, q in self.shots do
		last[q.id] = q
	end
	self.shots = {}
	for _, v in data.shots do
		local prev = last[v[1]]
		table.insert(self.shots, {
			id = v[1],
			x = prev and prev.x or v[2],
			z = prev and prev.z or v[3],
			tx = v[2],
			tz = v[3],
			dx = v[4],
			dz = v[5],
			r = v[6],
			enemy = v[7],
			ult = v[8], role = v[9],
			y = 3.65,
		})
	end
	for _, e in data.events do
		e.enemy = e.team ~= me
		table.insert(self.events, e)
	end
	self.remain = 0.05
end
function V:interpolate(dt)
	local blend = math.min(1, dt / math.max(self.remain, 0.0001))
	self.remain -= dt
	for _, list in { self.units, self.shots } do
		for _, b in list do
			if b.tx then
				b.x += (b.tx - b.x) * blend
				b.z += (b.tz - b.z) * blend
			end
		end
	end
end
function V:draw(dt)
	local a = self.player
	-- The mine never blocks movement or shots. Fade it near a visible fighter.
	local obstruct = false
	for _,u in self.units do
		if u.hp > 0 and u.x^2+u.z^2 < 49 then
			obstruct = true
			break
		end
	end
	if self.faded ~= obstruct then
		self.faded = obstruct
		for _,p in self.mine:GetChildren() do p.LocalTransparencyModifier = obstruct and 0.76 or 0 end
	end
	for i,g in self.gems do
		local gem = self.pickups[i]
		if not gem then
			local core = tile(self.decor,0,0,1.85,1.85,2.45,"CC45FF")
			core.Material = Enum.Material.Neon
			local cut = tile(self.decor,0,0,1.56,1.56,2.28,"7D2ED5")
			gem = {core,cut}
			self.pickups[i] = gem
		end
		local transform = CFrame.new(g.x,2.7+0.32*math.sin(self.t*4+i),g.z)
			* CFrame.Angles(0,self.t*2+i,0) * CFrame.Angles(0.65,0,0.78)
		gem[1].CFrame = transform
		gem[2].CFrame = transform*CFrame.new(0,0.29,0)
	end
	for i=#self.pickups,#self.gems+1,-1 do
		for _,p in table.remove(self.pickups,i) do p:Destroy() end
	end
	local dx, dz = math.sin(a.yaw) * self.config.Range, -math.cos(a.yaw) * self.config.Range
	local t, kind = 1, "range"
	for _, w in self.map.walls do
		local u = M.enter(w, a.x, a.z, dx, dz, self.config.BoltRadius)
		if u and u < t then
			t, kind = u, "wall"
		end
	end
	for _, b in self.units do
		if b.team ~= a.team then
			local u = D.impact(a.x, a.z, dx, dz, b, self.config.BoltRadius + b.radius)
			if u < t then
				t, kind = u, "hit"
			end
		end
	end
	for id, b in self.units do
		P.draw(self.rigs[id], b, a.x + dx * t, a.z + dz * t, kind)
	end
	P.effects(self.rigs[self.id], self, dt)
	for i, group in self.groups do
		local alpha = 0
		for _, b in self.units do
			if b.hp > 0 and R.bush(b) == i then
				alpha = 0.63
				break
			end
		end
		if self.tags[i] ~= alpha then
			self.tags[i] = alpha
			for _, part in group:GetChildren() do
				part.LocalTransparencyModifier = alpha
			end
		end
	end
end
return V
