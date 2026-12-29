local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Run = game:GetService("RunService")
local Gui = game:GetService("StarterGui")
local MenuService = game:GetService("GuiService")
local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
local folder = script.Parent
local T = require(folder:WaitForChild("Tuning"))
local L = require(folder:WaitForChild("Layout"))
local M = require(folder:WaitForChild("Motion"))
local P = require(folder:WaitForChild("Proxy"))
local Panel = require(folder:WaitForChild("Panel"))
local store = game:GetService("ReplicatedStorage")
local Y = require(folder:WaitForChild("Yard"))
local yard = workspace:WaitForChild("CrystalYard")
local course = store:WaitForChild("TestCourse")
local camera = table.clone(Y.defaults)
local touch = Input.TouchEnabled and not Input.MouseEnabled
local K, U = Enum.KeyCode, Enum.UserInputType
local pos = Vector2.new
folder:WaitForChild("Pursuit")
local D = require(folder:WaitForChild("Duel"))
local V = require(folder:WaitForChild("SquadView"))
local link = game:GetService("ReplicatedStorage"):WaitForChild("Rush"):WaitForChild("Link")
local view
local duel = D.new(L)
local actor = duel.player
local dummy, botRig = P.create(false), P.create(true)
local elapsed = 0
local held, tap, auto, comparing = false, false, false, false
local aimOrigin
local special, quickPulse = false, false
local function bindWalls(model, layout)
 local rows = {}
 for i, w in layout.walls do
	local group = model:WaitForChild(w.id)
	-- Do not rely on replication order among descendants of each wall.
	rows[i] = { group = group, fade = false }
	group.ChildAdded:Connect(function(part)
		part.LocalTransparencyModifier = rows[i].alpha or 0
	end)
end
 return rows
end
local trainingWalls, teamWalls = bindWalls(course,L),bindWalls(yard,Y)
local walls = trainingWalls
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
	held, tap, auto = false, false, false
	duel.buffer = 0
	special = false
	aimOrigin = nil
	moving, looking, origin, point = nil, nil, nil, nil
	moveX, moveY = 0, 0
	if hud then
		hud.motion(0, 0)
		hud.plate.Visible = false
		hud.thumb.Visible = false
		hud.aim.Visible = false
		hud.knob.Visible = false
	end
	mouseMark = nil
end
local function reset(exercise)
	if view then
		link:FireServer("reset")
		clear()
		return
	end
	duel:reset(exercise)
	actor = duel.player
	elapsed = 0
	P.flush(dummy)
	clear()
end
local function compare()
	comparing = not comparing
	if view then
		link:FireServer("pause", comparing)
	end
	clear()
	hud.screen.Enabled = true
end
local function erase()
	if comparing and not view then
		duel:clearStats()
		reset()
	end
end
local function shift()
	if view and not comparing then
		link:FireServer("role")
		clear()
	end
end
local function switch()
	if comparing then
		return
	end
	clear()
	if view then
		link:FireServer("leave")
		view:destroy()
		view = nil
		yard.Parent, course.Parent, walls = store, workspace, trainingWalls
		actor = duel.player
		dummy.root.Parent = workspace
		botRig.root.Parent = workspace
		P.flush(dummy)
	else
		dummy.root.Parent = nil
		botRig.root.Parent = nil
		yard.Parent, course.Parent, walls = workspace, store, teamWalls
		view = V.new(yard)
		link:FireServer("join")
	end
end
link.OnClientEvent:Connect(function(data)
	if not view then
		return
	end
	view:receive(data)
	actor = view.player or actor
end)
local function cycle()
	if view then
		shift()
		return
	end
	if not comparing then
		reset(duel.exercise % #T.Exercises + 1)
	end
end
local function configure(draft)
	if view then
		link:FireServer("config", draft)
		clear()
		return
	end
	duel:configure()
	actor = duel.player
	elapsed = 0
	P.flush(dummy)
	clear()
end
local function difficulty()
	if view then
		link:FireServer("level")
		clear()
		return
	end
	if not comparing then
		duel.difficulty = duel.difficulty % 3 + 1
		reset()
	end
end
local function skill(quick)
	if not comparing and actor.charge >= 100 then
		special = true
		quickPulse = quick == true
	end
end
hud = Panel.create(
	gui,
	touch,
	difficulty,
	function()
		reset()
	end,
	compare,
	erase,
	cycle,
	configure,
	skill,
	function()
		if not comparing then
			auto = true
		end
	end,
	switch,
	shift, camera, Y.defaults
)
switch()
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
local dragged = false
local function aimStick(p)
	local delta = p - aimOrigin
	if delta.Magnitude >= 10 then
		dragged = true
	end
	local start = aimOrigin - hud.safe.AbsolutePosition
	local r = math.max(1, delta.Magnitude / 40)
	hud.knob.Position = UDim2.fromOffset(start.X + delta.X / r, start.Y + delta.Y / r)
	if dragged and delta.Magnitude > 7 then
		actor.yaw = math.atan2(delta.X, -delta.Y / math.sin(math.rad(view and camera.pitch or T.Angles[1])))
	end
	return delta.Magnitude
end
Input.InputBegan:Connect(function(event, processed)
	if processed or not focused or Input:GetFocusedTextBox() or MenuService.MenuIsOpen then
		return
	end
	local k = event.KeyCode
	if k == K.M then
		switch()
	elseif k == K.B then
		compare()
	elseif comparing then
		if k == K.X and not hud.editor.Visible then
			erase()
		end
	elseif k == K.Z and view then
		hud.cycleView()
	elseif k == K.K and view then
		hud.screen.Enabled = true
		hud.toggleSettings()
	elseif k == K.C then
		shift()
	elseif k == K.R then
		skill()
	elseif k == K.G then
		difficulty()
	elseif k == K.Y then
		reset()
	elseif k == K.T then
		if view then
			switch()
		else
			cycle()
		end
	elseif k == K.H and not touch then
		hud.screen.Enabled = not hud.screen.Enabled
	elseif k == K.Space then
		auto = true
	elseif event.UserInputType == U.MouseButton1 and not touch then
		point = Input:GetMouseLocation()
		tap, held = true, true
	elseif touch and event.UserInputType == U.Touch then
		local p = coords(event)
		local start = p - hud.safe.AbsolutePosition
		if start.X < hud.safe.AbsoluteSize.X * 0.5 then
			if moving then
				return
			end
			moving, origin = event, p
			hud.plate.Position = UDim2.fromOffset(start.X, start.Y)
			hud.plate.Visible = true
			hud.thumb.Visible = true
			updateStick(p)
		elseif not looking then
			looking, aimOrigin, dragged = event, p, false
			hud.aim.Position = UDim2.fromOffset(start.X, start.Y)
			hud.aim.Visible = true
			hud.knob.Visible = true
			aimStick(p)
		end
	end
end)
Input.InputChanged:Connect(function(event)
	if event == moving then
		updateStick(coords(event))
	elseif event == looking then
		aimStick(coords(event))
	end
end)
Input.InputEnded:Connect(function(event)
	if event.UserInputType == U.MouseButton1 then
		held = false
	end
	if event == moving then
		moving = nil
		moveX, moveY = 0, 0
		hud.plate.Visible = false
		hud.thumb.Visible = false
	elseif event == looking then
		local length = aimStick(coords(event))
		if not dragged then
			auto = true
		elseif length > 7 then
			tap = true
		end
		looking = nil
		hud.aim.Visible = false
		hud.knob.Visible = false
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
	local aspect = cam.ViewportSize.X / math.max(cam.ViewportSize.Y, 1)
	local p = view and Y.camera(actor,aspect,camera) or M.camera(actor,aspect)
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = CFrame.new(p.x, p.y, p.z) * CFrame.Angles(-p.pitch, 0, 0)
	cam.Focus = CFrame.new(actor.x, 2, actor.z)
	cam.FieldOfView = p.fov
	return p
end
local sendClock = 0
local function frame(dt)
	local cam = workspace.CurrentCamera
	if not cam or (view and not view.player) then
		return
	end
	local active = not comparing and focused and not Input:GetFocusedTextBox() and not MenuService.MenuIsOpen
	if not active then
		clear()
		release()
	elseif not touch then
		release()
		local mouse = Input:GetMouseLocation()
		if not mouseMark or (mouse - mouseMark).Magnitude > 1 then
			point = mouse
			mouseMark = mouse
		end
	end
	if view then view:interpolate(dt) end
	if active then
		if point and not touch then
			applyCamera(cam)
			local ray = cam:ViewportPointToRay(point.X, point.Y)
			if ray.Direction.Y < -0.01 then
				local hit = ray.Origin - ray.Direction * (ray.Origin.Y / ray.Direction.Y)
				M.face(actor, hit.X, hit.Z)
			end
		end
		local right = moveX + key(K.D) - key(K.A)
		local forward = moveY + key(K.W) - key(K.S)
		hud.motion(right, forward)
		if view then
			sendClock += dt
			if sendClock >= 1 / 30 or special or tap or auto then
				link:FireServer("input", right, forward, actor.yaw, held, tap, auto, special, quickPulse)
				sendClock = 0
				tap, auto, special = false, false, false
			end
		else
			elapsed += math.min(dt, 0.25)
			while elapsed + 1e-9 >= D.stepTime do
				elapsed -= D.stepTime
				if special and quickPulse and not looking then
					M.face(actor, duel.bot.x, duel.bot.z)
				end
				duel:step(right, forward, held, tap, auto, special)
				special = false
				tap, auto = false, false
				if actor ~= duel.player then
					actor = duel.player
					clear()
					P.flush(dummy)
					elapsed = 0
					break
				end
			end
		end
	end
	if view then
		view:draw(dt)
	end
	local p = applyCamera(cam)
	local kind
	if not view then
		local gx, gz
		gx, gz, kind = duel:guide()
		P.draw(dummy, actor, gx, gz, kind)
		P.draw(botRig, duel.bot)
		P.effects(dummy, duel, active and dt or 0)
	end
	for i, w in (view and Y or L).walls do
		local row = walls[i]
		local fade = false
		if view then
			for _, unit in view.units do
				if unit.hp > 0 and M.occludes(w, unit, p) then
					fade = true
					break
				end
			end
		else
			fade = M.occludes(w, actor, p) or M.occludes(w, duel.bot, p)
		end
		local block = (view or duel).byId[w.id]
		local alpha = not block and 1 or fade and 0.8 or block.hp and block.hp < T.CrateHP and 0.37 or 0
		if row.alpha ~= alpha then
			row.alpha = alpha
			for _, part in row.group:GetChildren() do
				part.LocalTransparencyModifier = alpha
			end
		end
	end
	hud.update(view or duel, comparing, kind)
end
Run:BindToRenderStep("CombatLab", Enum.RenderPriority.Camera.Value + 1, frame)
game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
