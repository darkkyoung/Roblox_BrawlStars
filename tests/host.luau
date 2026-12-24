-- Small deterministic Studio stand-in. The server, inputs, cinematics and UI
-- execute their real callbacks. It does not emulate Roblox rendering or services.
local function signal()
	local evt = { handlers = {} }
	function evt:Connect(fn)
		table.insert(self.handlers, fn)
	end
	function evt:fire(...)
		for _, fn in self.handlers do
			fn(...)
		end
	end
	return evt
end
local function tree(s)
	return setmetatable({ Value = 1 }, {
		__index = function(tab, k)
			local t = tree(s .. "." .. k)
			rawset(tab, k, t)
			return t
		end,
	})
end
local Enum = tree("")
local function vectorType()
	local m = {}
	m.__index = m
	local function v(x, y, z)
		return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, m)
	end
	function m.__add(a, b)
		return v(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
	end
	function m.__sub(a, b)
		return v(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
	end
	function m.__mul(a, n)
		return v(a.X * n, a.Y * n, a.Z * n)
	end
	function m:cross(a)
		return v(self.Y * a.Z - self.Z * a.Y, self.Z * a.X - self.X * a.Z, self.X * a.Y - self.Y * a.X)
	end
	function m:norm()
		return self * (1 / math.sqrt(self.X ^ 2 + self.Y ^ 2 + self.Z ^ 2))
	end
	return { new = v }
end
local Vector3 = vectorType()
local Vector2 = Vector3
local vec = Vector3.new
local CFrame = {}
local cf = {}
cf.__index = cf
local function pose(p, x, y, z)
	return setmetatable({ Position = p, x = x, y = y, z = z }, cf)
end
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
function CFrame.new(x, y, z)
	return pose(type(x) == "table" and x or vec(x, y, z), X, Y, Z)
end
function cf:dir(v)
	return self.x * v.X + self.y * v.Y + self.z * v.Z
end
function cf.__mul(a, b)
	return pose(a.Position + a:dir(b.Position), a:dir(b.x), a:dir(b.y), a:dir(b.z))
end
function cf:inverse()
	local c = pose(
		vec(),
		vec(self.x.X, self.y.X, self.z.X),
		vec(self.x.Y, self.y.Y, self.z.Y),
		vec(self.x.Z, self.y.Z, self.z.Z)
	)
	c.Position = c:dir(self.Position * -1)
	return c
end
function cf:Lerp(c, t)
	return c
end
function CFrame.lookAt(p, t)
	local z = (p - t):norm()
	local x = Y:cross(z):norm()
	return pose(p, x, z:cross(x), z)
end
function CFrame.Angles(x, y, z)
	local c, s = math.cos, math.sin
	return pose(vec(), X, vec(0, c(x), s(x)), vec(0, -s(x), c(x)))
		* pose(vec(), vec(c(y), 0, -s(y)), Y, vec(s(y), 0, c(y)))
		* pose(vec(), vec(c(z), s(z)), vec(-s(z), c(z)), Z)
end
local Color3 = {
	fromHex = function(x)
		assert(#x == 6 and tonumber(x, 16), x)
		return x
	end,
	fromRGB = function(...)
		return "FFFFFF"
	end,
}
local ColorSequence = {
	new = function(a, b)
		return { a, b }
	end,
}
local UDim = {
	new = function(...)
		return { ... }
	end,
}
local UDim2 = {
	fromScale = function(x, y)
		return { x, 0, y, 0 }
	end,
	fromOffset = function(x, y)
		return { 0, x, 0, y }
	end,
}
local methods = {}
local props = {}
local prototype = {
	__index = function(a, k)
		if methods[k] then
			return methods[k]
		end
		local p = props[a]
		if p[k] ~= nil then
			return p[k]
		end
		for _, child in p.kids do
			if child.Name == k then
				return child
			end
		end
		error("Invalid property: " .. p.ClassName .. "." .. k)
	end,
	__newindex = function(a, k, v)
		local p = props[a]
		if k == "Parent" then
			if p.Parent then
				local t = props[p.Parent].kids
				table.remove(t, table.find(t, a))
			end
			if v then
				table.insert(props[v].kids, a)
			end
		elseif k == "Position" and p.ClassName == "Part" then
			p.CFrame = pose(v, p.CFrame.x, p.CFrame.y, p.CFrame.z)
		elseif k == "CFrame" and p.ClassName == "Part" then
			p.Position = v.Position
		elseif k == "Size" and p.ClassName == "Part" then
			assert(v.X > 0 and v.Y > 0 and v.Z > 0)
		elseif k == "Text" then
			assert(type(v) == "string")
		end
		p[k] = v
	end,
}
local function new(class, name, parent)
	local a = setmetatable({}, prototype)
	props[a] = {
		kids = {},
		ClassName = class,
		Name = name or class,
		AbsoluteSize = vec(1280, 720),
		AbsolutePosition = vec(),
		WorldPivot = CFrame.new(),
		Activated = signal(),
		CFrame = CFrame.new(),
		Shape = Enum.PartType.Block,
		LocalTransparencyModifier = 0,
	}
	if parent then
		a.Parent = parent
	end
	return a
end
local Instance = { new = new }
function methods:GetChildren()
	return table.clone(props[self].kids)
end
function methods:GetDescendants()
	local all = {}
	local function collect(t)
		for _, child in props[t].kids do
			table.insert(all, child)
			collect(child)
		end
	end
	collect(self)
	return all
end
function methods:WaitForChild(k)
	return self[k]
end
function methods:FindFirstChild(k)
	for _, child in props[self].kids do
		if child.Name == k then
			return child
		end
	end
end
function methods:ClearAllChildren()
	for _, c in self:GetChildren() do
		c:Destroy()
	end
end
function methods:Destroy()
	self:ClearAllChildren()
	self.Parent = nil
	props[self] = nil
end
local moveModels = false
function methods:PivotTo(target)
	if moveModels then
		local offset = target * self.WorldPivot:inverse()
		for _, p in self:GetDescendants() do
			if p.ClassName == "Part" then
				p.CFrame = offset * p.CFrame
			elseif p.ClassName == "Model" then
				p.WorldPivot = offset * p.WorldPivot
			end
		end
	end
	self.WorldPivot = target
end
function methods:GetPropertyChangedSignal()
	return signal()
end
function methods:SetCoreGuiEnabled() end
function methods:GetService(k)
	return self[k]
end
function methods:GetFocusedTextBox()
	return nil
end
function methods:BindToRenderStep(_, _, f)
	self.render = f
end
function methods:IsKeyDown(k)
	return self.keys[k] or false
end
function methods:GetMouseDelta()
	return vec()
end
function methods:GetMouseLocation()
	return vec(640, 360)
end
function methods:ViewportPointToRay()
	return { Origin = self.CFrame.Position, Direction = self.CFrame.z * -1 }
end
local game = new("DataModel")
local workspace = new("Workspace", "Workspace", game)
local cam = new("Camera", "CurrentCamera", workspace)
cam.ViewportSize = vec(1366, 768)
local players = new("Players", "Players", game)
players.PlayerRemoving = signal()
local player = new("Player", "LocalPlayer", players)
player.DisplayName = "테스트"
new("PlayerGui", "PlayerGui", player)
local run = new("RunService", "RunService", game)
run.Heartbeat = signal()
local input = new("UserInputService", "UserInputService", game)
input.InputBegan = signal()
input.InputChanged = signal()
input.InputEnded = signal()
input.WindowFocused = signal()
input.WindowFocusReleased = signal()
input.TouchEnabled = false
input.MouseEnabled = true
input.keys = {}
new("StarterGui", "StarterGui", game)
new("Lighting", "Lighting", game)
new("ReplicatedFirst", "ReplicatedFirst", game)
function methods:RemoveDefaultLoadingScreen() end
local kit = new("Folder", "Rush", new("ReplicatedStorage", "ReplicatedStorage", game))
local link = new("RemoteEvent", "Link", kit)
link.OnClientEvent = signal()
link.OnServerEvent = signal()
function methods:FireServer(...)
	link.OnServerEvent:fire(player, ...)
end
local function copy(data)
	if type(data) ~= "table" then
		return data
	end
	local out = {}
	for k, v in data do
		out[k] = copy(v)
	end
	return out
end
function methods:FireClient(p, ...)
	if p == player then
		link.OnClientEvent:fire(table.unpack(copy({ ... })))
	end
end
local server, client = new("Folder", "Server"), new("Folder", "Client")
local loaders, modules = {}, {}
local function require(x)
	if not modules[x] then
		modules[x] = loaders[x](x)
	end
	return modules[x]
end
local function warn(...)
	error(tostring(select(3, ...)))
end
local function exportParts(m)
	for _, p in m:GetDescendants() do
		if p.ClassName ~= "Part" or p.Transparency >= 0.99 or p.LocalTransparencyModifier > 0.8 then
			continue
		end
		local a = p.CFrame
		local kind = p.Shape == Enum.PartType.Ball and "Ball"
			or p.Shape == Enum.PartType.Cylinder and "Cylinder"
			or "Block"
		local data = { kind, p.Color, p.Transparency, p.Material == Enum.Material.Neon and 1 or 0 }
		for _, v in { p.Size, a.Position, a.x, a.y, a.z } do
			for _, n in { v.X, v.Y, v.Z } do
				table.insert(data, math.round(n * 100000) / 100000)
			end
		end
		print(table.concat(data, " "))
	end
end
