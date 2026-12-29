local Panel = {}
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
function Panel.create(gui, touch, difficulty, reset, compare, erase, cycle, configure, skill)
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
	button(tools, 6, 6, 108, 42, touch and "재시작" or "R   재시작", reset)
	button(tools, 119, 6, 105, 42, touch and "기록" or "B   기록", compare)
	local ability = button(safe, 0, 0, 148, 54, "", function()
		skill(true)
	end)
	ability.AnchorPoint = anchor(1, 1)
	ability.Position = UDim2.new(1, -16, 1, -14)
	local function centered(width, h, base, y)
		local frame = ui("Frame", safe, dark, width, h, 14)
		frame.AnchorPoint = anchor(0.5, base)
		frame.Position = UDim2.new(0.5, 0, base, y)
		return frame
	end
	local w = 608
	local bottom = centered(w, 78, 1, -9)
	bottom.Position = UDim2.new(0.5, -81, 1, -9)
	local function at(parent, text, x, y, width, h, size, color)
		local t = label(parent, text, x, width, h, size, color)
		t.Position = xy(x, y)
		return t
	end
	local function bar(x, y, width, height, tint)
		local bg = ui("Frame", bottom, "435566", width, height, 4)
		bg.Position = xy(x, y)
		local fill = ui("Frame", bg, tint, width, height, 4)
		return fill
	end
	local hp = at(bottom, "", 10, 5, 144, 24, 16, mint)
	local health = bar(14, 31, 136, 10, mint)
	local ammo = {}
	local function drawAmmo()
		for _, cell in ammo do
			cell.Parent:Destroy()
		end
		table.clear(ammo)
		for i = 1, T.Capacity do
			ammo[i] = bar(163 + (i - 1) * 144 / T.Capacity, 12, 144 / T.Capacity - 4, 29, "FFE494")
		end
	end
	drawAmmo()
	local state = at(bottom, "", 310, 6, 139, 38, 16, "FFD17C")
	local enemy = at(bottom, "", 451, 5, 146, 24, 16, "FF92A1")
	local life = bar(457, 31, 136, 10, "FF6078")
	local hint = at(bottom, "", 2, 46, w - 4, 28, 15, snow)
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
			{ "난이도", "명중/소모", "명중률", "특수기 적중", "처치/사망", "평균 처치" }
		do
			rows[i][j] =
				at(row, i == 0 and title or "", x, 0, widths[j], 39, i == 0 and 15 or 17, i == 0 and mint or snow)
			x += widths[j]
		end
	end
	local totals = at(board, "", 0, 226, 680, 29, 16, mint)
	at(board, "기록 삭제 시 이 훈련의 세 난이도 기록을 지웁니다.", 0, 259, 680, 28, 14, "C6D7E5")
	button(board, 16, 298, 210, 40, touch and "기록 삭제 및 재시작" or "X   기록 삭제 및 재시작", erase)
	local resume = button(board, 454, 298, 210, 40, touch and "계속하기" or "B   계속하기", compare)
	resume.BackgroundColor3 = rgb(mint)
	resume.TextColor3 = rgb(dark)

	local editor = centered(680, 348, 0.5, 0)
	editor.Visible = false
	local draft = {}
	local fields = {}
	local function refresh()
		for _, item in T.Fields do
			local key = item[1]
			fields[key].Text = tostring(draft[key])
			fields[key].TextColor3 = rgb(draft[key] == T[key] and mint or "FFCF74")
		end
	end
	local function open()
		for _, item in T.Fields do
			draft[item[1]] = T[item[1]]
		end
		refresh()
		board.Visible = false
		editor.Visible = true
	end
	local editButton = button(board, 235, 298, 210, 40, "전투 수치 조정", open)
	at(editor, "전투 수치    /    적용 시 재시작 · 설정별 기록 유지", 0, 4, 680, 34, 18, mint)
	local plusButtons = {}
	for i, item in T.Fields do
		local key, labelText, step, lo, hi = table.unpack(item)
		local x = 16 + ((i - 1) % 2) * 328
		local y = 43 + math.floor((i - 1) / 2) * 41
		at(editor, labelText, x, y, 145, 37, 15, snow)
		fields[key] = at(editor, "", x + 191, y, 73, 37, 17, mint)
		local function adjust(sign)
			draft[key] = math.clamp(math.round((draft[key] + sign * step) * 100) / 100, lo, hi)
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
		for key, v in T.Defaults do
			draft[key] = v
		end
		refresh()
	end)
	button(editor, 235, 298, 210, 40, "취소", function()
		editor.Visible = false
		board.Visible = true
	end)
	local apply = button(editor, 454, 298, 210, 40, "적용 후 기록 보기", function()
		for key, v in draft do
			T[key] = v
		end
		drawAmmo()
		configure()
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
	local lower = Instance.new("UIScale")
	lower.Parent = bottom
	local skillScale = Instance.new("UIScale")
	skillScale.Parent = ability
	local rightScale = Instance.new("UIScale")
	rightScale.Parent = tools
	local function resize()
		scale.Scale = math.clamp(math.min((safe.AbsoluteSize.X - 16) / 650, safe.AbsoluteSize.Y / 525), 0.45, 1.16)
		rightScale.Scale = scale.Scale
		extra.Scale = math.max(0.1, math.min(1.16, (safe.AbsoluteSize.X - 14) / 680, (safe.AbsoluteSize.Y - 14) / 348))
		editorScale.Scale = extra.Scale
		badge.Scale = scale.Scale
		local k = math.min(scale.Scale, math.max(0.25, (safe.AbsoluteSize.X - 25) / 790))
		lower.Scale = k
		skillScale.Scale = math.max(k, 0.7)
		bottom.Position = UDim2.new(0.5, -85 * k, 1, -9)
		if safe.AbsoluteSize.X < 540 then
			bottom.Position = UDim2.new(0.5, 0, 1, -5)
			ability.Position = UDim2.new(1, -10, 1, -65)
		else
			ability.Position = UDim2.new(1, -12, 1, -10)
		end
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
		screen = screen,
		plate = plate,
		thumb = thumb,
		safe = safe,
		aim = aim,
		knob = knob,
		level = level,
		ability = ability,
		editor = editor,
		editButton = editButton,
		plusButtons = plusButtons,
		apply = apply,
		restore = restore,
		exercise = exercise,
		update = function(duel, comparing, kind)
			local a, b = duel.player, duel.bot
			local mode = duel.difficulty
			exercise.Text = (touch and "" or "T   ") .. T.Exercises[duel.exercise]
			level.Text = (touch and "" or "G   ") .. T.Difficulties[mode]
			heading.Text = T.Exercises[duel.exercise] .. "   /   전투 기록    ·    일시정지"
			ability.Visible = not comparing
			local ready = a.charge >= 100
			ability.Text = (touch and "" or "E   ") .. "돌풍  " .. (ready and "준비" or a.charge .. "%")
			ability.BackgroundColor3 = rgb(ready and mint or "243E50")
			ability.TextColor3 = rgb(ready and dark or snow)
			panel.Visible = not comparing
			tools.Visible = not comparing
			bottom.Visible = not comparing
			if not comparing then
				editor.Visible = false
			end
			board.Visible = comparing and not editor.Visible
			notice.Visible = not comparing and duel.phase == "ko"
			if comparing then
				local q = duel.row
				totals.Text = string.format(
					"%.1f초    ·    준 피해 %d    ·    받은 피해 %d    ·    회복 %d    ·    상자 %d",
					q.seconds,
					math.round(q.dealt),
					math.round(q.taken),
					math.round(q.healing),
					q.boxes
				)
				for i, r in duel.stats do
					local data = {
						T.Difficulties[i],
						r.hits .. "/" .. r.shots,
						r.shots > 0 and string.format("%.0f%%", 100 * r.hits / r.shots) or "–",
						r.casts > 0 and string.format("%d/%d  %.0f%%", r.pulses, r.casts, 100 * r.pulses / r.casts)
							or "–",
						r.kills .. "/" .. r.deaths,
						r.kills > 0 and string.format("%.2f초", r.killTime / r.kills) or "–",
					}
					for j, value in data do
						rows[i][j].Text = value
						rows[i][j].TextColor3 = rgb(i == mode and mint or snow)
					end
				end
				return
			end
			if duel.phase == "ko" then
				text.Text = string.format("%s   ·   %.1f초 후 재배치", duel.result, duel.wait)
			end
			hp.Text = "나    " .. math.ceil(a.hp) .. " / " .. duel.health
			hp.TextColor3 = rgb(a.flash > 0 and "FF7E80" or mint)
			enemy.Text = (b.wind > 0 and "발사 임박  " or "상대    ") .. math.ceil(b.hp) .. " / " .. duel.health
			enemy.TextColor3 = rgb(duel.hitmark > 0 and snow or b.wind > 0 and "FFCE53" or "FF92A1")
			health.Size = UDim2.fromScale(a.hp / duel.health, 1)
			life.Size = UDim2.fromScale(b.hp / duel.health, 1)
			for i, cell in ammo do
				cell.Size = UDim2.fromScale(i <= a.ammo and 1 or i == a.ammo + 1 and a.reload or 0, 1)
			end

			local dx, dz = b.x - a.x, b.z - a.z
			local distance = math.sqrt(dx * dx + dz * dz)
			local dir = ({ "→", "↘", "↓", "↙", "←", "↖", "↑", "↗" })[math.round(
				math.atan2(dz, dx) * 4 / math.pi
			) % 8 + 1]
			state.Text = if a.regen
				then "체력 회복 중"
				elseif b.cast > 0 then "돌풍 경고!"
				elseif a.cast > 0 then "돌풍 준비"
				elseif a.ammo == 0 then "재장전 중"
				else string.format("%s   %.1f stud", dir, distance)
			if touch then
				hint.Text = "왼쪽 이동     오른쪽 탭 자동 사격     드래그 수동 사격     돌풍 탭"
			else
				hint.Text = "WASD 이동     좌클릭 사격     Space 자동 조준     E 돌풍     65° 고정"
			end
		end,
	}
end
return Panel
