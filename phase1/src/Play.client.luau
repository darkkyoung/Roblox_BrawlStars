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
local v3 = Vector3.new
local actor = M.new(L)
local dummy = P.create()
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
	moving, looking, origin, point = nil, nil, nil, nil
	moveX, moveY = 0, 0
	if hud then
		hud.plate.Visible = false
		hud.thumb.Visible = false
	end
	mouseMark = nil
end
local function choose(n)
	if n == actor.mode then
		return
	end
	M.view(actor, n)
	point = nil
	mouseMark = nil
	looking = nil
	if n == 1 then
		release()
	end
end
local function reset()
	actor = M.new(L, actor.mode)
	clear()
end
hud = Panel.create(gui, touch, M.lenses, choose, reset)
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
	if key == K.One then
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
			point = coords(event)
		else
			M.rotate(actor, -event.Delta.X * 1.7, -event.Delta.Y * 1.15)
		end
	end
end)
Input.InputEnded:Connect(function(event)
	if event == moving then
		moving = nil
		moveX, moveY = 0, 0
		hud.plate.Visible = false
		hud.thumb.Visible = false
	elseif event == looking then
		looking = nil
		point = nil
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
local function frame(dt)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local active = focused and not Input:GetFocusedTextBox() and not MenuService.MenuIsOpen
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
	M.step(L, actor, right, forward, dt)
	local p = M.camera(actor, cam.ViewportSize.X / math.max(cam.ViewportSize.Y, 1))
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = CFrame.new(p.x, p.y, p.z) * CFrame.Angles(0, -p.yaw, 0) * CFrame.Angles(-p.pitch, 0, 0)
	cam.Focus = CFrame.new(actor.x, 2, actor.z)
	cam.FieldOfView = p.fov
	local distance = actor.mode == 1 and 15 or p.ground
	if actor.mode == 1 and point then
		local ray = cam:ViewportPointToRay(point.X, point.Y)
		if ray.Direction.Y < -0.01 then
			local hit = ray.Origin - ray.Direction * (ray.Origin.Y / ray.Direction.Y)
			M.face(actor, hit.X, hit.Z)
			distance = (hit - v3(actor.x, 0, actor.z)).Magnitude
		end
	end
	local x, z, blocked = M.aim(L, actor, math.max(1.2, distance))
	P.draw(dummy, actor, x, z, blocked)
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
	hud.update(actor.mode, actor.speed)
end
Run:BindToRenderStep("Phase1View", Enum.RenderPriority.Camera.Value + 1, frame)
game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
