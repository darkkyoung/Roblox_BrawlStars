local Players = game:GetService("Players")
local player = Players.LocalPlayer
local Run = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Gui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local kit = game:GetService("ReplicatedStorage"):WaitForChild("Rush")
local link = kit:WaitForChild("Link")
kit:WaitForChild("Fields")
local C = require(kit:WaitForChild("Catalog"))
local W = require(kit:WaitForChild("Wire"))
local G = require(kit:WaitForChild("Geo"))
local folder = script.Parent
for _, name in { "Stage", "Shapes", "Figures", "Menu", "Widgets", "Hud", "Courts", "View" } do
	folder:WaitForChild(name)
end
local Stage, Menu, Hud, View =
	require(folder.Stage), require(folder.Menu), require(folder.Hud), require(folder.View)
local state = {
	hero = 1,
	id = C.default,
	view = 1,
	pool = false,
	touch = Input.TouchEnabled and not Input.MouseEnabled,
	pr = { owned = { true }, coins = 160, paint = 1, xp = 0, games = 0, wins = 0, kills = 0 },
}
local act = {}
local layer = Instance.new("ScreenGui")
layer.Name = "ParcelRush"
layer.ResetOnSpawn = false
layer.DisplayOrder = 9
layer.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
layer.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
layer.Parent = player:WaitForChild("PlayerGui")
local safe = Instance.new("Frame")
safe.BackgroundTransparency = 1
safe.Size = UDim2.fromScale(1, 1)
safe.Parent = layer
local canvas = Instance.new("Frame")
canvas.Name = "Screens"
canvas.AnchorPoint = Vector2.new(0.5, 0.5)
canvas.Position = UDim2.fromScale(0.5, 0.5)
canvas.Size = UDim2.fromOffset(1280, 720)
canvas.BackgroundTransparency = 1
canvas.Parent = safe
local zoom = Instance.new("UIScale")
zoom.Parent = canvas
local function layout()
	zoom.Scale = math.max(0.05, math.min(safe.AbsoluteSize.X / 1280, safe.AbsoluteSize.Y / 720))
end
safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
pcall(function()
	Gui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	Gui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	Gui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	Gui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false)
end)
pcall(function()
	layer.Parent.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
end)
local filter = Instance.new("ColorCorrectionEffect")
filter.Contrast = 0.056
filter.Saturation = 0.125
filter.Brightness = 0.012
filter.Parent = Lighting
local bloom = Instance.new("BloomEffect")
bloom.Intensity = 0.18
bloom.Threshold = 1.1
bloom.Size = 19
bloom.Parent = Lighting
local preview = workspace:FindFirstChild("StudioPreview")
if preview then
	preview:Destroy()
end
local lobby, match, hud, view, session, me, roster, watch
local phase = "home"
local screen = Menu.new(canvas, state, act)
local held, stick, touches = {}, {}, {}
local inputTime = 0
local function freeMouse()
	Input.MouseBehavior = Enum.MouseBehavior.Default
	Input.MouseIconEnabled = true
end
local function clearInput()
	held = {}
	touches = {}
	stick = { x = 0, z = 0, u = 0, v = 0, amt = 0 }
	if hud then
		for _, t in { hud.left, hud.right } do
			if t then
				t.dot.Position = UDim2.fromOffset(0.42 * t.r, 0.42 * t.r)
			end
		end
	end
end
local function dispose()
	if lobby then
		lobby.root:Destroy()
		lobby = nil
	end
	if match then
		match.root:Destroy()
		match = nil
	end
	hud = nil
	view = nil
	session = nil
	me = nil
	roster = nil
	canvas:ClearAllChildren()
	clearInput()
	freeMouse()
end
-- The scale belongs to the outer holder so screen ClearAllChildren calls never remove it.
local holder = canvas
canvas = Instance.new("Frame")
canvas.Size = UDim2.fromScale(1, 1)
canvas.BackgroundTransparency = 1
canvas.Parent = holder
screen.root = canvas
function act.hero()
	if lobby then
		lobby.root:Destroy()
	end
	lobby = Stage.lobby(state.hero, state.pr.paint)
end
function act.home()
	dispose()
	phase = "home"
	act.hero()
	screen:home()
end
function act.join()
	if phase ~= "home" then
		return
	end
	phase = "joining"
	screen:queue(state.id, { player.DisplayName }, state.pool and 8 or 1)
	link:FireServer("join", state.id, state.hero, state.pool)
end
function act.again()
	dispose()
	phase = "home"
	act.join()
end
function act.paint(idx)
	link:FireServer("paint", idx)
end
function act.leave()
	clearInput()
	freeMouse()
	phase = "leaving"
	link:FireServer("leave")
end
function act.camera(n)
	state.view = n or (state.view % 3 + 1)
	if match and phase == "play" then
		local a = match.w.actors[watch or me]
		view:set(state.view, a.ax, a.az)
		hud:update(match.w, watch)
	end
end
function act.dash()
	held.dash = true
end
function act.special()
	held.special = true
end
function act.pause()
	if not hud then
		return
	end
	clearInput()
	if hud.pop then
		hud:overlay()
	else
		hud:overlay("quit")
	end
end
function act.stats()
	if not hud then
		return
	end
	if hud.pop then
		hud:overlay()
	else
		clearInput()
		hud:overlay("stats")
	end
end
local function frame(w)
	w = W.read(w, roster)
	watch = me
	if w.actors[me].hp <= 0 and w.actors[me].respawn < 0 then
		local team = w.actors[me].team
		local possible = nil
		for i, p in w.actors do
			if p.hp <= 0 then
				continue
			end
			if p.team == team then
				possible = i
				break
			end
			possible = possible or i
		end
		watch = possible or me
	end
	match:snapshot(w)
	hud:update(w, watch)
end
local function begin(key, id, index, people, w)
	dispose()
	state.id = id
	session = key
	roster = people
	me = index
	watch = me
	view = View.new()
	match = Stage.new(id, roster, me)
	hud = Hud.new(canvas, state, me, match.map, roster, act)
	frame(w)
	local a = w.actors[me]
	view:set(state.view, a.ax, a.az)
	phase = "play"
	inputTime = 1
end
local function result(key, winner, reason, coins, xp, pr)
	if phase ~= "play" or key ~= session then
		return
	end
	state.pr = pr
	phase = "result"
	clearInput()
	freeMouse()
	screen:result(match.w, me, state.id, winner, reason, coins, xp)
end
link.OnClientEvent:Connect(function(kind, ...)
	if kind == "profile" then
		local old = state.pr.paint
		state.pr = ...
		if phase == "home" then
			if state.pr.paint ~= old then
				act.hero()
			end
			screen:show(screen.view)
		end
	elseif kind == "queue" and phase == "joining" then
		screen:queue(...)
	elseif kind == "begin" and phase == "joining" then
		begin(...)
	elseif kind == "frame" and phase == "play" then
		local key, w = ...
		if key == session then
			frame(w)
		end
	elseif kind == "result" then
		result(...)
	elseif kind == "home" then
		act.home()
	end
end)
local K = Enum.KeyCode
local Typ = Enum.UserInputType
local function inRect(element, p)
	local d = element.AbsolutePosition
	local size = element.AbsoluteSize
	return p.X >= d.X and p.Y >= d.Y and p.X <= d.X + size.X and p.Y <= d.Y + size.Y
end
local function stickMove(obj, t)
	local u = t == "move" and hud.left or hud.right
	local center = u.zone.AbsolutePosition + u.zone.AbsoluteSize * 0.5
	local d = Vector2.new(obj.Position.X - center.X, obj.Position.Y - center.Y)
	local mag = math.max(0.01, u.zone.AbsoluteSize.X * 0.43)
	local dx, dz = d.X / mag, d.Y / mag
	local k = math.max(1, G.len(dx, dz))
	dx /= k
	dz /= k
	u.dot.Position = UDim2.fromOffset(u.r * (0.42 + dx * 0.48), u.r * (0.42 + dz * 0.48))
	if t == "move" then
		stick.x, stick.z = dx, dz
	else
		stick.u, stick.v = dx, dz
		stick.amt = G.len(dx, dz)
	end
end
Input.InputBegan:Connect(function(obj, processed)
	if Input:GetFocusedTextBox() then
		return
	end
	if phase == "home" and obj.KeyCode == K.V then
		act.camera()
		screen:show(screen.view)
		return
	end
	if phase ~= "play" then
		return
	end
	local key = obj.KeyCode
	if key == K.M then
		act.pause()
		return
	end
	if key == K.Tab and not hud.pop then
		act.stats()
		return
	end
	if hud.pop then
		return
	end
	if obj.UserInputType == Typ.Touch and state.touch then
		if inRect(hud.left.zone, obj.Position) then
			touches[obj] = "move"
			stickMove(obj, "move")
		elseif inRect(hud.right.zone, obj.Position) then
			touches[obj] = "fire"
			held.fire = true
			held.tap = true
			stickMove(obj, "fire")
		elseif not processed and state.view ~= 1 then
			touches[obj] = "turn"
		end
		return
	end
	if processed then
		return
	end
	if key == K.V then
		act.camera()
	elseif key == K.One then
		act.camera(1)
	elseif key == K.Two then
		act.camera(2)
	elseif key == K.Three then
		act.camera(3)
	elseif key == K.Q or key == K.LeftShift then
		act.dash()
	elseif key == K.E or obj.UserInputType == Typ.MouseButton2 then
		act.special()
	elseif obj.UserInputType == Typ.MouseButton1 then
		held.fire = true
		held.tap = true
	end
end)
Input.InputChanged:Connect(function(obj)
	if phase ~= "play" or hud.pop then
		return
	end
	local t = touches[obj]
	if t == "move" or t == "fire" then
		stickMove(obj, t)
	elseif t == "turn" then
		view:turn(-obj.Delta.X * 1.5, -obj.Delta.Y * 0.74)
	end
end)
Input.InputEnded:Connect(function(obj)
	if obj.UserInputType == Typ.MouseButton1 then
		held.fire = false
	end
	if phase ~= "play" then
		return
	end
	if obj.KeyCode == K.Tab and hud.pop == "stats" then
		hud:overlay()
	end
	local t = touches[obj]
	if t == "move" then
		stick.x, stick.z = 0, 0
	elseif t == "fire" then
		stick.u, stick.v, stick.amt = 0, 0, 0
		held.fire = false
	end
	if t and t ~= "turn" then
		local b = t == "move" and hud.left or hud.right
		b.dot.Position = UDim2.fromOffset(b.r * 0.42, b.r * 0.42)
	end
	touches[obj] = nil
end)
local focus = true
Input.WindowFocusReleased:Connect(function()
	focus = false
	clearInput()
	freeMouse()
end)
Input.WindowFocused:Connect(function()
	focus = true
end)
local function down(k)
	return Input:IsKeyDown(k) and 1 or 0
end
local function aim(cam, a, fx, fz)
	local x, z = fx, fz
	local range = C.heroes[a.hero].range
	local dist = range
	if state.touch and stick.amt > 0.14 then
		x, z = G.unit(-fz * stick.u - fx * stick.v, fx * stick.u - fz * stick.v)
		dist = math.max(2, range * stick.amt)
	elseif state.touch or state.view ~= 1 then
		local near = math.huge
		local function option(b)
			local d = G.dist(a, b)
			local u, v = G.toward(a, b)
			local dot = fx * u + fz * v
			if d < near and d > 0 and (state.touch and (state.view == 1 or dot > 0.35) or dot > 0.962) then
				if state.touch then
					x, z = u, v
				end
				dist = math.min(range, d)
				near = d
			end
		end
		for _, p in match.w.actors do
			if p.hp > 0 and p.team ~= a.team then
				option(p)
			end
		end
		if match.w.boss then
			option(match.w.boss)
		end
	else
		local mouse = Input:GetMouseLocation()
		local ray = cam:ViewportPointToRay(mouse.X, mouse.Y)
		if ray.Direction.Y < -0.01 then
			local point = ray.Origin - ray.Direction * (ray.Origin.Y / ray.Direction.Y)
			local rig = match.rigs[me]
			local dx, dz = point.X - rig.x, point.Z - rig.z
			dist = G.len(dx, dz)
			if dist > 0.1 then
				x, z = G.unit(dx, dz)
			else
				x, z = a.ax, a.az
			end
		end
	end
	return x, z, dist
end
local function render(dt)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	cam.CameraType = Enum.CameraType.Scriptable
	if lobby then
		lobby:update(dt, cam)
		return
	end
	if phase ~= "play" then
		return
	end
	local blocked = hud.pop ~= nil or not focus or Input:GetFocusedTextBox() ~= nil
	if state.view ~= 1 and not state.touch and not blocked then
		Input.MouseBehavior = Enum.MouseBehavior.LockCenter
		Input.MouseIconEnabled = false
		local delta = Input:GetMouseDelta()
		view:turn(delta.X, delta.Y)
	else
		freeMouse()
	end
	match:update(dt, state.view)
	local w = match.w
	local a = w.actors[me]
	view:update(cam, match.rigs[watch], match.map, dt)
	local fx, fz = view:axes()
	local dx = math.clamp(stick.x + down(K.D) - down(K.A), -1, 1)
	local dz = math.clamp(stick.z + down(K.S) - down(K.W), -1, 1)
	local mx, mz = -fz * dx - fx * dz, fx * dx - fz * dz
	local ax, az, d = aim(cam, a, fx, fz)
	match:guide(a, ax, az, d, cam, state.view, watch)
	if blocked or a.hp <= 0 or w.freeze > 0 then
		mx, mz = 0, 0
		held.special = false
		held.dash = false
		held.tap = false
	end
	inputTime += dt
	if inputTime >= 1 / 25 or held.special or held.dash or held.tap then
		inputTime = 0
		link:FireServer(
			"input",
			session,
			mx,
			mz,
			ax,
			az,
			d,
			not blocked and (held.fire or held.tap) or false,
			held.dash or false,
			held.special or false
		)
		held.dash, held.special, held.tap = false, false, false
	end
end
Run:BindToRenderStep("ParcelFollow", Enum.RenderPriority.Camera.Value + 1, render)
act.home()
game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
link:FireServer("hello")
