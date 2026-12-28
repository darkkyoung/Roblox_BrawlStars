local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Run = game:GetService("RunService")
local Gui = game:GetService("StarterGui")
local MenuService = game:GetService("GuiService")
local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
local folder = script.Parent
local L = require(folder:WaitForChild("Layout"))
local M = require(folder:WaitForChild("Motion"))
local P = require(folder:WaitForChild("Proxy"))
local Panel = require(folder:WaitForChild("Panel"))
local course = workspace:WaitForChild("TestCourse")
local touch = Input.TouchEnabled and not Input.MouseEnabled
local K, U = Enum.KeyCode, Enum.UserInputType
local pos = Vector2.new
folder:WaitForChild("Pursuit")
folder:WaitForChild("Ballistics")
local D = require(folder:WaitForChild("Duel"))
local duel = D.new(L)
local actor = duel.player
local dummy, botRig = P.create(false), P.create(true)
local elapsed = 0
local held, tap, skill, comparing = false, false, false, false
local aimOrigin
local walls = {}
for i, w in L.walls do
	local group = course:WaitForChild(w.id)
	-- Do not rely on replication order among descendants of each wall.
	walls[i] = { group = group, fade = false }
	group.ChildAdded:Connect(function(part)
		if walls[i].fade then
			part.LocalTransparencyModifier = 0.88
		end
	end)
end
pcall(function()
	Gui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	Gui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	Gui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	Gui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false)
end)
if touch then
	pcall(function()
		gui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
	end)
end
local hud
local moving, looking, origin, point
local moveX, moveY = 0, 0
local focused = true
local mouseMark = nil
local function release()
	Input.MouseBehavior = Enum.MouseBehavior.Default
	Input.MouseIconEnabled = true
end
local function clear()
	held, tap, skill = false, false, false
	aimOrigin = nil
	moving, looking, origin, point = nil, nil, nil, nil
	moveX, moveY = 0, 0
	if hud then
		hud.plate.Visible = false
		hud.thumb.Visible = false
	end
	mouseMark = nil
end
local function choose(n)
	if comparing or n == actor.mode then
		return
	end
	local _, _, _, bearing = duel:guide()
	M.view(actor, n, bearing)
	point = nil
	mouseMark = nil
	if looking then
		held = false
	end
	looking = nil
	if n == 1 then
		release()
	end
end
local function reset()
	duel:reset()
	actor = duel.player
	elapsed = 0
	P.flush(dummy)
	clear()
end
local function compare()
	comparing = not comparing
	clear()
	release()
	hud.screen.Enabled = true
end
local function erase()
	if comparing then
		duel:clearStats()
		reset()
	end
end
local function special()
	if not comparing and focused then
		skill = true
	end
end
hud = Panel.create(gui, touch, M.lenses, choose, reset, compare, erase, special)
local function updateStick(p)
	local delta = p - origin
	local k = math.max(48, delta.Magnitude)
	moveX, moveY = delta.X / k, -delta.Y / k
	local center = origin - hud.safe.AbsolutePosition
	hud.thumb.Position = UDim2.fromOffset(center.X + moveX * 42, center.Y - moveY * 42)
end
local function coords(event)
	return pos(event.Position.X, event.Position.Y)
end
Input.InputBegan:Connect(function(event, processed)
	if processed or not focused or Input:GetFocusedTextBox() then
		return
	end
	local key = event.KeyCode
	if key == K.B then
		compare()
	elseif comparing then
		if key == K.X then
			erase()
		end
	elseif key == K.E or event.UserInputType == U.MouseButton2 then
		if actor.mode == 1 and not touch then
			point = Input:GetMouseLocation()
		end
		special()
	elseif event.UserInputType == U.MouseButton1 and not touch then
		if actor.mode == 1 then
			point = Input:GetMouseLocation()
		end
		held, tap = true, true
	elseif key == K.One then
		choose(1)
	elseif key == K.Two then
		choose(2)
	elseif key == K.Three then
		choose(3)
	elseif key == K.V then
		choose(actor.mode % 3 + 1)
	elseif key == K.R then
		reset()
	elseif key == K.H and not touch then
		hud.screen.Enabled = not hud.screen.Enabled
	elseif touch and event.UserInputType == U.Touch then
		local p = coords(event)
		if p.X < hud.safe.AbsolutePosition.X + hud.safe.AbsoluteSize.X * 0.5 then
			if moving then
				return
			end
			moving = event
			origin = p
			local start = origin - hud.safe.AbsolutePosition
			hud.plate.Position = UDim2.fromOffset(start.X, start.Y)
			hud.plate.Visible = true
			hud.thumb.Visible = true
			updateStick(p)
		elseif not looking then
			looking = event
			aimOrigin = p
			held, tap = true, true
			if actor.mode == 1 then
				point = p
			end
		end
	end
end)
Input.InputChanged:Connect(function(event)
	if event == moving then
		updateStick(coords(event))
	elseif event == looking then
		if actor.mode == 1 then
			local delta = coords(event) - aimOrigin
			if delta.Magnitude >= 5 then
				point = nil
				M.face(actor, actor.x + delta.X, actor.z + delta.Y)
			end
		elseif actor.mode == 3 then
			M.rotate(actor, event.Delta.X * 1.8, event.Delta.Y * 1.4)
		else
			M.rotate(actor, -event.Delta.X * 1.7, -event.Delta.Y * 1.15)
		end
	end
end)
Input.InputEnded:Connect(function(event)
	if event.UserInputType == U.MouseButton1 and not touch then
		held = false
	end
	if event == moving then
		moving = nil
		moveX, moveY = 0, 0
		hud.plate.Visible = false
		hud.thumb.Visible = false
	elseif event == looking then
		looking = nil
		held = false
		if not tap then
			point = nil
		end
	end
end)
Input.WindowFocusReleased:Connect(function()
	focused = false
	clear()
	release()
end)
Input.WindowFocused:Connect(function()
	focused = true
	mouseMark = nil
end)
local function key(k)
	return Input:IsKeyDown(k) and 1 or 0
end
local function applyCamera(cam)
	local p = M.camera(actor, cam.ViewportSize.X / math.max(cam.ViewportSize.Y, 1))
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = CFrame.new(p.x, p.y, p.z) * CFrame.Angles(0, -p.yaw, 0) * CFrame.Angles(-p.pitch, 0, 0)
	cam.Focus = CFrame.new(actor.x, 2, actor.z)
	cam.FieldOfView = p.fov
	return p
end
local function frame(dt)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local active = not comparing and focused and not Input:GetFocusedTextBox() and not MenuService.MenuIsOpen
	if not active then
		clear()
		release()
	elseif actor.mode == 1 then
		release()
		if not touch then
			local mouse = Input:GetMouseLocation()
			-- Ignore the cursor warp from exiting LockCenter. Keep the last world
			-- bearing until the player deliberately moves the mouse again.
			if mouseMark and (mouse - mouseMark).Magnitude > 1 then
				point = mouse
			end
			if not mouseMark or point then
				mouseMark = mouse
			end
		end
	elseif not touch then
		Input.MouseBehavior = Enum.MouseBehavior.LockCenter
		Input.MouseIconEnabled = false
		local delta = Input:GetMouseDelta()
		M.rotate(actor, delta.X, delta.Y)
	end
	local right, forward = 0, 0
	if active then
		right = moveX + key(K.D) - key(K.A)
		forward = moveY + key(K.W) - key(K.S)
	end
	if actor.mode == 1 and point then
		applyCamera(cam)
		local ray = cam:ViewportPointToRay(point.X, point.Y)
		if ray.Direction.Y < -0.01 then
			local hit = ray.Origin - ray.Direction * (ray.Origin.Y / ray.Direction.Y)
			M.face(actor, hit.X, hit.Z)
		end
	end
	if active then
		elapsed += math.min(dt, 0.1)
		while elapsed >= D.stepTime do
			elapsed -= D.stepTime
			duel:step(right, forward, held, tap, skill)
			tap, skill = false, false
			if touch and not looking then
				point = nil
			end
			if actor ~= duel.player then
				actor = duel.player
				clear()
				P.flush(dummy)
				elapsed = 0
				break
			end
		end
	end
	local p = applyCamera(cam)
	local gx, gz, kind, bearing, elevation, reach, blocked = duel:guide()
	P.draw(dummy, actor, gx, gz, kind, bearing, elevation, active and math.min(dt, 0.1) or 0)
	P.draw(botRig, duel.bot)
	P.effects(dummy, duel, active and dt or 0)
	for i, w in L.walls do
		local row = walls[i]
		local fade = M.occludes(w, actor, p)
		if row.fade ~= fade then
			for _, part in row.group:GetChildren() do
				part.LocalTransparencyModifier = fade and 0.88 or 0
			end
			row.fade = fade
		end
	end
	hud.update(duel, comparing, kind, reach, p.yaw, blocked)
end
Run:BindToRenderStep("Phase3View", Enum.RenderPriority.Camera.Value + 1, frame)
game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
