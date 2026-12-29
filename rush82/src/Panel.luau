local Panel = {}
local R = require(script.Parent:WaitForChild("Roles"))
local rgb = Color3.fromHex
local xy = UDim2.fromOffset
local anchor = Vector2.new
local dark = "172839"
local mint = "71E4D5"
local snow = "F4FBFF"
local function ui(kind, parent, bg, w, h, r)
	local g = Instance.new(kind)
	g.BorderSizePixel = 0
	g.Size = xy(w, h)
	if bg then
		g.BackgroundColor3 = rgb(bg)
	else
		g.BackgroundTransparency = 1
	end
	if r then
		local u = Instance.new("UICorner")
		u.CornerRadius = UDim.new(0, r)
		u.Parent = g
	end
	g.Parent = parent
	return g
end
local function label(parent, caption, offset, w, h, size, color)
	local g = ui("TextLabel", parent, nil, w, h)
	g.Position = xy(offset, 0)
	g.Font = Enum.Font.GothamBold
	g.Text = caption
	g.TextSize = size
	g.TextColor3 = rgb(color or snow)
	return g
end
local T = require(script.Parent:WaitForChild("Tuning"))
function Panel.create(gui, touch, difficulty, reset, compare, erase, cycle, configure, skill, quickShot, switch, role, camera, defaults)
	local screen = Instance.new("ScreenGui")
	screen.Name = "Controls"
	screen.Enabled = true
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	screen.DisplayOrder = 8
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = gui

	local safe = ui("Frame", screen, nil, 0, 0)
	safe.Size = UDim2.fromScale(1, 1)
	local panel = ui("Frame", safe, dark, 311, 54, 15)
	panel.AnchorPoint = anchor(0, 0)
	panel.Position = xy(10, 8)
	local tools = ui("Frame", safe, dark, 230, 54, 15)
	tools.AnchorPoint = anchor(1, 0)
	tools.Position = UDim2.new(1, -10, 0, 8)
	panel.BackgroundTransparency = 0.05

	local function button(parent, x, y, width, h, text, callback)
		local b = ui("TextButton", parent, "304D64", width, h, 10)
		b.Position = xy(x, y)
		b.Text = text
		b.TextSize = 16
		b.TextColor3 = rgb(snow)
		b.Font = Enum.Font.GothamBold
		b.Activated:Connect(callback)
		return b
	end
	local exercise = button(panel, 6, 6, 159, 42, "", cycle)
	local level = button(panel, 170, 6, 139, 42, "", difficulty)
	local restart = button(tools, 6, 6, 108, 42, touch and "재시작" or "Y   재시작", reset)
	button(tools, 119, 6, 105, 42, touch and "기록" or "B   기록", compare)
	local swap = button(panel, 6, 58, 159, 36, "", switch)
	local change = button(panel, 170, 58, 139, 36, "", role)
	local score = label(safe, "", 0, 254, 36, 17, snow)
	score.AnchorPoint = anchor(0.5, 0)
	score.Position = UDim2.new(0.5, 0, 0, 14)
	score.BackgroundColor3 = rgb(dark)
	score.BackgroundTransparency = 0.08
	local rounding = Instance.new("UICorner")
	rounding.CornerRadius = UDim.new(0, 12)
	rounding.Parent = score
	local sc = Instance.new("UIScale")
	sc.Parent = score
	local function centered(width, h, base, y)
		local frame = ui("Frame", safe, dark, width, h, 14)
		frame.AnchorPoint = anchor(0.5, base)
		frame.Position = UDim2.new(0.5, 0, base, y)
		return frame
	end

	local function at(parent, text, x, y, width, h, size, color)
		local t = label(parent, text, x, width, h, size, color)
		t.Position = xy(x, y)
		return t
	end
	local settings = ui("Frame", safe, dark, 340, 252, 15)
	settings.AnchorPoint = anchor(1, 0)
	settings.Active = true
	settings.Visible = false
	settings.ZIndex = 12
	local cameraScale = Instance.new("UIScale")
	cameraScale.Parent = settings
	local fieldsView, plusView, minusView = {}, {}, {}
	local function toggleSettings()
		settings.Visible = not settings.Visible
	end
	local openView = button(tools,6,58,218,40,"",toggleSettings)
	local presetButton
	local function refreshView()
		local mode = ({"내 설정","확대","전체"})[camera.preset]
		openView.Text = (touch and "" or "K   ") .. "시야 설정  ·  " .. mode
		presetButton.Text = (touch and "" or "Z  ") .. mode .. "  ›"
		fieldsView.depth.Text = camera.depth .. " stud"
		fieldsView.pitch.Text = camera.pitch .. "°"
		fieldsView.fov.Text = camera.fov .. "°"
	end
	local function cycleView()
		camera.preset = camera.preset % 3 + 1
		refreshView()
	end
	at(settings,"쿼터뷰 설정",12,8,138,35,18,snow)
	presetButton = button(settings,154,8,125,36,"",cycleView)
	button(settings,284,8,46,36,"×",toggleSettings)
	for i, entry in {{"depth","보이는 범위",3,48,129},{"pitch","내려보는 각도",1,55,80},{"fov","시야각 (FOV)",1,6,30}} do
		local key,title,step,lo,hi = table.unpack(entry)
		local y = 50+(i-1)*45
		at(settings,title,6,y,137,40,16,snow)
		fieldsView[key] = at(settings,"",190,y,91,40,17,mint)
		local function adjust(sign)
			camera[key] = math.clamp(camera[key]+sign*step,lo,hi)
			camera.preset = 1
			refreshView()
		end
		minusView[key] = button(settings,143,y,46,40,"−",function() adjust(-1) end)
		plusView[key] = button(settings,282,y,46,40,"+",function() adjust(1) end)
	end
	at(settings,"범위를 줄이면 캐릭터가 커집니다",4,184,332,22,14,mint)
	local restoreView = button(settings,12,208,316,36,"기본 시야로 복원",function()
		for k,value in defaults do camera[k] = value end
		refreshView()
	end)
	refreshView()
	-- All controls use local geometry, including the wind and air-blaster glyphs.
	local function center(parent, x, y, w, h, c, r)
		local q = ui("Frame", parent, c, w, h, r)
		q.AnchorPoint = anchor(0.5, 0.5)
		q.Position = xy(x, y)
		return q
	end
	local function scaled(parent)
		local u = Instance.new("UIScale")
		u.Parent = parent
		return u
	end
	local function path(parent, points, color, weight)
		for j = 3, #points, 2 do
			local ax, ay, bx, by = points[j - 2], points[j - 1], points[j], points[j + 1]
			local stroke = center(
				parent,
				(ax + bx) / 2,
				(ay + by) / 2,
				math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2) + weight * 0.65,
				weight,
				color,
				weight
			)
			stroke.Rotation = math.deg(math.atan2(by - ay, bx - ax))
		end
	end
	local function hex(parent, r, color)
		local pieces = {}
		for i = 1, 3 do
			local piece = center(parent, 50, 50, r, r * math.sqrt(3), color, 4)
			piece.Rotation = 60 * (i - 1)
			pieces[i] = piece
		end
		return pieces
	end
	local function caps(parent, x, y, caption, width)
		local base = center(parent, x, y, width, 21, "102433", 10)
		label(base, caption, 0, width, 21, 14, snow)
	end
	local drive = ui("Frame", safe, nil, 132, 132)
	drive.AnchorPoint = anchor(0, 1)
	local driveScale = scaled(drive)
	local movePad = center(drive, 66, 66, 132, 132, mint, 66)
	movePad.BackgroundTransparency = 0.24
	local disk = center(drive, 66, 66, 126, 126, "203C4B", 64)
	disk.BackgroundTransparency = 0.1
	if not touch then
		for _, k in { { "W", 66, 20 }, { "S", 66, 112 }, { "A", 20, 66 }, { "D", 112, 66 } } do
			at(drive, k[1], k[2] - 11, k[3] - 11, 22, 22, 16, snow)
		end
	end
	local stickKnob = center(drive, 66, 66, 32, 32, mint, 8)
	stickKnob.Rotation = 45
	local actions = ui("Frame", safe, nil, 262, 154)
	actions.AnchorPoint = anchor(1, 1)
	local actionScale = scaled(actions)
	local fireBase = center(actions, 192, 72, 140, 140, "87B6BC", 70)
	fireBase.BackgroundTransparency = 0.28
	local fire = center(actions, 192, 72, 131, 131, "192F40", 67)
	fire.BackgroundTransparency = 0.13
	path(fire, { 37, 94, 47, 69, 39, 63, 40, 55, 46, 50, 78, 44, 79, 60, 59, 65, 47, 95, 37, 94 }, snow, 4)
	path(fire, { 87, 44, 98, 38 }, snow, 4)
	path(fire, { 88, 52, 105, 51 }, snow, 4)
	path(fire, { 87, 60, 99, 65 }, snow, 4)
	for _, p in { { 98, 38 }, { 105, 51 }, { 99, 65 } } do
		center(fire, p[1], p[2], 6, 6, snow, 3)
	end
	local core = ui("Frame", actions, nil, 100, 100)
	core.Position = xy(3, 37)
	hex(core, 50, dark)
	local chargeTrim = hex(core, 46, mint)
	hex(core, 41, "203B49")
	path(core, { 35, 33, 52, 33, 56, 30, 56, 26, 53, 23, 49, 23, 46, 26 }, mint, 3.6)
	path(core, { 30, 41, 66, 41, 70, 38, 70, 33, 67, 30, 63, 30, 61, 32 }, mint, 3.6)
	path(core, { 38, 49, 56, 49, 59, 52, 59, 56, 56, 58, 52, 58, 50, 56 }, mint, 3.6)
	local pct = at(core, "0%", 10, 60, 80, 20, 16, snow)
	for _, parent in { core, fire } do
		local x = parent == core and 50 or 65
		local y = parent == core and 88 or 127
		for j = -2, 2 do
			local stripe = center(parent, x + j * 10, y, 7, 8, "FFCA46", 1)
			stripe.Rotation = 32
		end
	end
	if not touch then
		caps(actions, 53, 145, "R", 36)
		caps(actions, 192, 145, "LMB", 52)
	end
	local ability = button(actions, 3, 37, 100, 100, "", function()
		skill(true)
	end)
	ability.BackgroundTransparency = 1
	ability.AutoButtonColor = false
	local clickShot
	if not touch then
		clickShot = button(actions, 124, 4, 136, 136, "", quickShot)
		clickShot.BackgroundTransparency = 1
		clickShot.AutoButtonColor = false
	end
	-- The overlay does not share the inset of the Roblox system bar. Its coordinates
	-- match the world projection and are clamped to the viewport at the map edges.
	local plates = Instance.new("ScreenGui")
	plates.Name = "FighterPlates"
	plates.ResetOnSpawn = false
	plates.ScreenInsets = Enum.ScreenInsets.None
	plates.DisplayOrder = 7
	plates.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	plates.Parent = gui
	local function tag(enemy)
		local base = ui("Frame", plates, nil, 116, enemy and 23 or 44)
		base.AnchorPoint = anchor(0.5, 1)
		local bar = ui("Frame", base, "17293A", 116, 23, 12)
		local track = center(bar, 58, 11.5, 109, 16, "354B5B", 8)
		local fill = ui("Frame", track, enemy and "FF5A72" or "46E3B2", 109, 16, 8)
		local number = at(bar, "", 5, 0, 104, 23, 15, snow)
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = 15
		cap.Parent = number
		number.TextScaled = true
		number.TextStrokeColor3 = rgb("122833")
		number.TextStrokeTransparency = 0.26
		number.TextXAlignment = Enum.TextXAlignment.Right
		local popup = at(base, "", 0, -24, 116, 22, 19, "FFF1B9")
		popup.TextStrokeTransparency = 0.12
		local tagScale = scaled(base)
		return { root = base, number = number, fill = fill, scale = tagScale, popup = popup, enemy = enemy }
	end
	local myTag, botTag = tag(false), tag(true)
	local ammoTrack = center(myTag.root, 58, 35, 90, 18, dark, 9)
	local ammo = {}
	local function drawAmmo(cap)
		cap = cap or T.Capacity
		ammoTrack:ClearAllChildren()
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0, 9)
		round.Parent = ammoTrack
		table.clear(ammo)
		local step = 84 / cap
		for i = 1, cap do
			local track = center(ammoTrack, 3 + (i - 0.5) * step, 9, step - 3, 11, "405360", 5)
			ammo[i] = ui("Frame", track, "FFDA56", step - 3, 11, 5)
		end
	end
	drawAmmo()
	local function drawTag(t, a, cam)
		local view = cam.ViewportSize
		local ground, onScreen = cam:WorldToViewportPoint(Vector3.new(a.x, 0, a.z))
		local pos = cam:WorldToViewportPoint(Vector3.new(a.x, a.role and 9.2 or 7.2, a.z - (a.role and 2.3 or 1.55)))
		local k = math.clamp(view.Y / 880, 0.69, 1.22)
		t.scale.Scale = k
		t.root.Visible = a.hp > 0 and onScreen
		if not t.root.Visible then
			return
		end
		local h = t.enemy and 23 or 44
		local y = pos.Y - 5 * k
		-- If the head is flush with the top of the display, put the bar below the feet.
		if y < h * k + 5 then
			y = ground.Y + (h + 24) * k
		end
		local margin = math.min(62 * k, view.X / 2)
		local x = math.clamp(ground.X, margin, view.X - margin)
		t.root.Position = xy(x, y)
		t.x, t.y = x, y
		t.fill.Size = UDim2.fromScale(math.clamp(a.hp / a.maxHp, 0, 1), 1)
		t.number.Text = tostring(math.ceil(a.hp)) .. "/" .. a.maxHp
		t.number.TextColor3 = rgb(a.wind > 0 and "FFD15C" or a.regen and "D3FFCB" or snow)
		t.popup.Visible = a.popup > 0
		if t.popup.Visible then
			t.popup.Text = "−" .. a.damage
			t.popup.Position = xy(0, -45 + 44 * a.popup)
		end
	end
	local teamTags = {}
	for i = 1, 6 do
		teamTags[i] = tag(true)
		teamTags[i].root.Visible = false
	end
	local bearing = ui("Frame", safe, dark, 98, 28, 13)
	bearing.AnchorPoint = anchor(0.5, 0)
	bearing.Position = UDim2.new(0.5, 0, 0, 10)
	local offscreen = label(bearing, "", 0, 98, 28, 14, "FF93A0")
	local notice = centered(274, 42, 0.5, 0)
	notice.Position = UDim2.new(0.5, 0, 0.5, 0)
	local text = label(notice, "", 0, 274, 42, 17, mint)
	local board = centered(680, 348, 0.5, 0)
	board.Visible = false
	local heading = at(board, "", 0, 7, 680, 43, 21, mint)
	local widths = { 104, 95, 103, 106, 116, 124 }
	local rows = {}
	for i = 0, 3 do
		local row = ui("Frame", board, if i == 0 then nil else "263D50", 648, 39, 8)
		row.Position = xy(16, 51 + i * 43)
		rows[i] = {}
		local x = 0
		for j, title in
			{ "난이도", "명중/소모", "명중률", "궁극기 적중", "처치/사망", "평균 처치" }
		do
			rows[i][j] =
				at(row, i == 0 and title or "", x, 0, widths[j], 39, i == 0 and 15 or 17, i == 0 and mint or snow)
			x += widths[j]
		end
	end
	local totals = at(board, "", 0, 226, 680, 29, 16, mint)
	local hint = at(
		board,
		"기록 삭제 시 이 훈련의 세 난이도 기록을 지웁니다.",
		0,
		259,
		680,
		28,
		14,
		"C6D7E5"
	)
	local eraseButton = button(
		board,
		16,
		298,
		210,
		40,
		touch and "기록 삭제 및 재시작" or "X   기록 삭제 및 재시작",
		erase
	)
	local resume = button(board, 454, 298, 210, 40, touch and "계속하기" or "B   계속하기", compare)
	resume.BackgroundColor3 = rgb(mint)
	resume.TextColor3 = rgb(dark)

	local editor = centered(680, 348, 0.5, 0)
	editor.Visible = false
	local state
	local draft = {}
	local fields = {}
	local function refresh()
		for _, item in T.Fields do
			local key = item[1]
			fields[key].Text = tostring(draft[key])
			fields[key].TextColor3 = rgb(draft[key] == (state and state.config or T)[key] and mint or "FFCF74")
		end
	end
	local function open()
		for _, item in T.Fields do
			draft[item[1]] = (state and state.config or T)[item[1]]
		end
		refresh()
		board.Visible = false
		editor.Visible = true
	end
	local editButton = button(board, 235, 298, 210, 40, "전투 수치 조정", open)
	local configTitle =
		at(editor, "전투 수치    /    적용 시 재시작 · 설정별 기록 유지", 0, 4, 680, 34, 18, mint)
	local plusButtons = {}
	for i, item in T.Fields do
		local key, labelText, step, lo, hi = table.unpack(item)
		local x = 16 + ((i - 1) % 2) * 328
		local y = 43 + math.floor((i - 1) / 2) * 41
		at(editor, labelText, x, y, 145, 37, 15, snow)
		fields[key] = at(editor, "", x + 191, y, 73, 37, 17, mint)
		local function adjust(sign)
			local upper = state and key == "Range" and 72 or hi
			draft[key] = math.clamp(math.round((draft[key] + sign * step) * 100) / 100, lo, upper)
			refresh()
		end
		button(editor, x + 145, y, 46, 37, "−", function()
			adjust(-1)
		end)
		plusButtons[i] = button(editor, x + 264, y, 46, 37, "+", function()
			adjust(1)
		end)
	end
	local restore = button(editor, 16, 298, 210, 40, "기본값 불러오기", function()
		for key, v in (state and R.defaults[state.player.role] or T.Defaults) do
			draft[key] = v
		end
		refresh()
	end)
	button(editor, 235, 298, 210, 40, "취소", function()
		editor.Visible = false
		board.Visible = true
	end)
	local apply = button(editor, 454, 298, 210, 40, "적용 후 기록 보기", function()
		if state then
			configure(table.clone(draft))
		else
			for key, v in draft do
				T[key] = v
			end
			drawAmmo()
			configure()
		end
		editor.Visible = false
		board.Visible = true
	end)
	apply.BackgroundColor3 = rgb(mint)
	apply.TextColor3 = rgb(dark)
	local editorScale = Instance.new("UIScale")
	editorScale.Parent = editor
	local extra = Instance.new("UIScale")
	extra.Parent = board
	local badge = Instance.new("UIScale")
	badge.Parent = notice
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	local rightScale = Instance.new("UIScale")
	rightScale.Parent = tools
	local function resize()
		scale.Scale = math.clamp(math.min((safe.AbsoluteSize.X - 16) / 650, safe.AbsoluteSize.Y / 890), 0.55, 1.03)
		rightScale.Scale = scale.Scale
		settings.Position = UDim2.new(1,-10,0,12+100*scale.Scale)
		cameraScale.Scale = math.max(.1,math.min(1.1, (safe.AbsoluteSize.X-20)/340, (safe.AbsoluteSize.Y-20-100*scale.Scale)/252))
		sc.Scale = scale.Scale
		if safe.AbsoluteSize.X < 840 * sc.Scale then
			score.Position = UDim2.new(0.5, 0, 0, 14 + 92 * sc.Scale)
		else
			score.Position = UDim2.new(0.5, 0, 0, 14)
		end
		extra.Scale = math.max(0.1, math.min(1.16, (safe.AbsoluteSize.X - 14) / 680, (safe.AbsoluteSize.Y - 14) / 348))
		editorScale.Scale = extra.Scale
		badge.Scale = scale.Scale
		local k = math.min(math.clamp(safe.AbsoluteSize.Y / 800, 0.63, 1.32), safe.AbsoluteSize.X / 460)
		driveScale.Scale = k
		actionScale.Scale = k
		drive.Position = UDim2.new(0, 26 * k, 1, -36 * k)
		actions.Position = UDim2.new(1, -30 * k, 1, -19 * k)
	end
	safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
	local function stick(bg, size)
		local q = ui("Frame", screen, bg, size, size, size)
		q.AnchorPoint = anchor(0.5, 0.5)
		q.Visible = false
		q.BackgroundTransparency = 0.38
		return q
	end
	local plate = stick(dark, 112)
	local thumb = stick(mint, 54)
	local aim = stick(dark, 100)
	local knob = stick("FFD17C", 46)
	return {
		toggleSettings=toggleSettings, cycleView=cycleView, settings=settings, openView=openView,
		plusView=plusView, minusView=minusView, restoreView=restoreView,
		swap = swap,
		change = change,
		score = score,
		screen = screen,
		plate = plate,
		thumb = thumb,
		safe = safe,
		aim = aim,
		knob = knob,
		level = level,
		myTag = myTag,
		botTag = botTag,
		ammo = ammo,
		plates = plates,
		pct = pct,
		drive = drive,
		actions = actions,
		clickShot = clickShot,
		motion = function(x, y)
			local d = math.max(1, math.sqrt(x * x + y * y))
			stickKnob.Position = xy(66 + x / d * 23, 66 - y / d * 23)
		end,
		ability = ability,
		editor = editor,
		editButton = editButton,
		plusButtons = plusButtons,
		apply = apply,
		restore = restore,
		exercise = exercise,
		update = function(duel, comparing, kind)
			local a, b = duel.player, duel.bot
			state = duel.teamMode and duel or nil
			local cap = state and state.config.Capacity or T.Capacity
			if #ammo ~= cap then
				drawAmmo(cap)
			end
			for _, v in teamTags do
				v.root.Visible = false
			end
			botTag.root.Visible = false
			score.Visible = state ~= nil and not comparing
			openView.Visible = score.Visible
			if not score.Visible then settings.Visible = false end
			change.Visible = state ~= nil
			level.AutoButtonColor = not state or state.count == 1
			swap.Text = (touch and "" or "M   ") .. (state and "1대1 훈련" or "3대3 팀전")
			local solo = not state or state.count == 1
			restart.Visible = solo
			level.Visible = solo
			editButton.Visible = solo
			eraseButton.Visible = not state
			if not solo then
				editor.Visible = false
			end
			if state then
				local seconds = math.ceil(state.remaining)
				local clock = string.format("%d:%02d",math.floor(seconds/60),seconds%60)
				if state.lead ~= 0 then
					clock = (state.lead == a.team and "방어 " or "저지 ") .. math.ceil(state.hold) .. "초"
				end
				score.RichText = true
				score.Text = string.format('<font color="#74CEFF">아군 ◆%d</font>   %s   <font color="#FF8796">%d◆ 적군</font>',
					state.score[a.team],clock,state.score[3-a.team])

				change.Visible = false
				for _, member in state.units do
					if member.team == a.team and not member.human then
						change.Visible = true
					end
				end
			end
			local mode = duel.difficulty
			exercise.Text = (touch and "" or "T   ") .. T.Exercises[duel.exercise]
			level.Text = (touch and "" or "G   ") .. T.Difficulties[mode]
			if state then
				exercise.Text = R.names[a.role] .. " · " .. R.skills[a.role]
				if not solo then
					level.Visible = true
					level.Text = "플레이어 " .. state.count .. "/6"
				end
				change.Text = (touch and "" or "C   ") .. "캐릭터 교체"
				heading.Text = "3대3   /   아군 전투 기록    ·    "
					.. (solo and "일시정지" or "경기 진행 중")
				hint.Text = solo
						and "현재 캐릭터의 수치를 조정하면 양 팀에 적용되고 팀전이 재시작됩니다."
					or "여러 명이 참가 중입니다. 수치 조정과 재시작은 1인 테스트에서 가능합니다."
				configTitle.Text = R.names[a.role] .. "   /   양 팀 동일 적용 · 팀전 재시작"
				rows[0][1].Text = "캐릭터"
				rows[0][6].Text = "준 피해"
			else
				rows[0][1].Text = "난이도"
				rows[0][6].Text = "평균 처치"
				hint.Text = "기록 삭제 시 이 훈련의 세 난이도 기록을 지웁니다."
				configTitle.Text = "전투 수치    /    적용 시 재시작 · 설정별 기록 유지"
				heading.Text = T.Exercises[duel.exercise] .. "   /   전투 기록    ·    일시정지"
			end
			drive.Visible = not comparing and not plate.Visible
			actions.Visible = not comparing
			fire.Visible = not aim.Visible
			fireBase.Visible = not aim.Visible
			plates.Enabled = screen.Enabled and not comparing
			bearing.Visible = false
			pct.Text = a.charge .. "%"
			pct.TextColor3 = rgb(a.charge >= 100 and mint or snow)
			for i, rim in chargeTrim do
				rim.BackgroundColor3 = rgb(a.charge == 100 and "42FFE0" or a.charge >= i * 25 and "3EC7BF" or "48707A")
			end
			panel.Visible = not comparing
			tools.Visible = not comparing

			if not comparing then
				editor.Visible = false
			end
			board.Visible = comparing and not editor.Visible
			notice.Visible = not comparing and (duel.phase == "ko" or (state ~= nil and (not state.live or state.winner ~= nil)))
			if state and not state.live then
				text.Text = "젬 10개 · 15초 방어   |   이동해 시작"
			end
			if comparing then
				local q = state and state.stats[a.role] or duel.row
				totals.Text = string.format(
					"%.1f초    ·    준 피해 %d    ·    받은 피해 %d    ·    회복 %d    ·    상자 %d",
					state and state.t or q.seconds,
					math.round(q.dealt),
					math.round(q.taken),
					math.round(q.healing),
					q.boxes
				)
				for i, r in duel.stats do
					local data = {
						state and R.names[i] or T.Difficulties[i],
						r.hits .. "/" .. r.shots,
						r.shots > 0 and string.format("%.0f%%", 100 * r.hits / r.shots) or "–",
						r.casts > 0 and string.format("%d/%d  %.0f%%", r.pulses, r.casts, 100 * r.pulses / r.casts)
							or "–",
						r.kills .. "/" .. r.deaths,
						state and tostring(math.round(r.dealt))
							or r.kills > 0 and string.format("%.2f초", r.killTime / r.kills)
							or "–",
					}
					for j, value in data do
						rows[i][j].Text = value
						rows[i][j].TextColor3 = rgb(i == (state and a.role or mode) and mint or snow)
					end
				end
				return
			end
			if state and state.winner then
				local outcome = state.winner == 0 and "무승부" or state.winner == a.team and "승리" or "패배"
				text.Text = string.format("%s   ·   %d초 후 새 경기",outcome,math.ceil(state.restart))
			elseif duel.phase == "ko" then
				text.Text = string.format("%s   ·   %.1f초 후 재배치", duel.result, duel.wait)
			end
			local cam = workspace.CurrentCamera
			drawTag(myTag, a, cam)
			if state then
				local occupied = {}
				if myTag.root.Visible then
					table.insert(occupied, myTag)
				end
				local function showName(t, u)
					local prefix = u.shield > 0 and "보호"
						or (u.team == a.team and u.hidden and "은신")
						or (u.id == a.id and "나" or R.names[u.role])
					t.number.RichText = true
					t.number.Text = prefix .. "  " .. math.ceil(u.hp)
						.. (u.gems>0 and (' <font color="#F3A6FF">◆' .. u.gems .. '</font>') or "")
				end
				showName(myTag, a)
				local nearest = math.huge
				for i, u in state.units do
					if u == a or u.hp <= 0 then
						continue
					end
					local v = teamTags[i]
					drawTag(v, u, cam)
					showName(v, u)
					v.fill.BackgroundColor3 = rgb(u.team == a.team and "389BFF" or "FF5A72")
					if v.root.Visible then
						for _ = 1, 6 do
							local overlap = false
							for _, other in occupied do
								if
									math.abs(v.x - other.x) < 114 * v.scale.Scale
									and math.abs(v.y - other.y) < (other == myTag and 45 or 24) * v.scale.Scale
								then
									v.y = other.y - (other == myTag and 46 or 25) * v.scale.Scale
									overlap = true
								end
							end
							if not overlap then
								break
							end
						end
						v.y = math.max(24 * v.scale.Scale, v.y)
						v.root.Position = xy(v.x, v.y)
						table.insert(occupied, v)
					elseif u.team ~= a.team then
						local d = (u.x - a.x) ^ 2 + (u.z - a.z) ^ 2
						if d < nearest then
							nearest, b = d, u
						end
					end
				end
			else
				drawTag(botTag, b, cam)
				if
					myTag.root.Visible
					and botTag.root.Visible
					and math.abs(myTag.x - botTag.x) < 116 * myTag.scale.Scale
					and math.abs(myTag.y - botTag.y) < 47 * myTag.scale.Scale
				then
					botTag.root.Position =
						xy(botTag.x, math.max(25 * myTag.scale.Scale, myTag.y - 49 * myTag.scale.Scale))
				end
			end
			for i, cell in ammo do
				cell.Size = UDim2.fromScale(i <= a.ammo and 1 or i == a.ammo + 1 and a.reload or 0, 1)
			end

			if not b then
				return
			end
			bearing.Position = UDim2.new(
				0.5,
				0,
				0,
				state and (18 + (safe.AbsoluteSize.X < 840 * sc.Scale and 132 or 40) * sc.Scale) or 10
			)
			local dx, dz = b.x - a.x, b.z - a.z
			local distance = math.sqrt(dx * dx + dz * dz)
			local dir = ({ "→", "↘", "↓", "↙", "←", "↖", "↑", "↗" })[math.round(
				math.atan2(dz, dx) * 4 / math.pi
			) % 8 + 1]
			if not botTag.root.Visible and b.hp > 0 then
				bearing.Visible = true
				offscreen.Text = string.format("%s  %.1f", dir, distance)
			end
		end,
	}
end
return Panel
