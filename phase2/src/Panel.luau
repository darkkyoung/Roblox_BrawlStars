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
-- Safe-area insets must not move the crosshair away from the camera ray.
local function makeSight(gui)
	local layer = Instance.new("ScreenGui")
	layer.Name = "ShoulderSight"
	layer.ResetOnSpawn = false
	layer.ScreenInsets = Enum.ScreenInsets.None
	layer.DisplayOrder = 7
	layer.Enabled = false
	layer.Parent = gui
	local center = ui("Frame", layer, nil, 0, 0)
	center.Position = UDim2.fromScale(0.5, 0.5)
	local bars = {}
	local function segment(parent, x, y, w, h)
		local b = ui("Frame", parent, "102435", w + 2, h + 2, 2)
		b.Position = xy(x, y)
		b.AnchorPoint = anchor(0.5, 0.5)
		local fill = ui("Frame", b, snow, w, h, 2)
		fill.Position = xy(1, 1)
		return b, fill
	end
	local _, dot = segment(center, 0, 0, 4, 4)
	local marks = {}
	for i, d in { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } } do
		local b, fill = segment(center, 0, 0, 2 + 6 * math.abs(d[1]), 2 + 6 * math.abs(d[2]))
		bars[i] = { b, fill, d }
		local mark, stroke = segment(center, d[1] * 16, d[2] * 16, 2, 8)
		mark.Rotation = 45 + (i - 1) * 90
		stroke.BackgroundColor3 = rgb("FFDF75")
		marks[i] = mark
	end
	local warning = label(center, "총구 막힘", 0, 108, 22, 14, "FFB362")
	warning.Position = xy(-54, 23)
	warning.TextStrokeTransparency = 0.12
	local function update(enabled, a, kind, reach, hit, blocked)
		layer.Enabled = enabled
		if not enabled then
			return
		end
		local close = blocked or (kind == "wall" and reach < 5)
		local tint = rgb(if close then "FFA149" elseif kind == "hit" then mint else snow)
		dot.BackgroundColor3 = tint
		warning.Visible = close
		for i, b in bars do
			local r = 10 + math.floor(a.kick * 34 + 0.5)
			b[1].Position = xy(r * b[3][1], r * b[3][2])
			b[2].BackgroundColor3 = tint
			marks[i].Visible = hit > 0
		end
	end
	return layer, update
end
function Panel.create(gui, touch, names, selectView, reset, compare, erase, special)
	local screen = Instance.new("ScreenGui")
	screen.Name = "Controls"
	screen.Enabled = true
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	screen.DisplayOrder = 8
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = gui
	local sight, updateSight = makeSight(gui)
	local safe = ui("Frame", screen, nil, 0, 0)
	safe.Size = UDim2.fromScale(1, 1)
	local panel = ui("Frame", safe, dark, 650, 54, 15)
	panel.AnchorPoint = anchor(0.5, 0)
	panel.Position = UDim2.new(0.5, 0, 0, 10)
	panel.BackgroundTransparency = 0.05
	local controls = {}
	for i, mode in names do
		local b = ui("TextButton", panel, "263D50", 136, 42, 10)
		b.Position = xy(6 + (i - 1) * 141, 6)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 17
		b.Text = touch and mode.name or i .. "   " .. mode.name
		b.Activated:Connect(function()
			selectView(i)
		end)
		controls[i] = b
	end
	local restart = ui("TextButton", panel, "3A4E5D", 111, 42, 10)
	restart.Position = xy(429, 6)
	restart.Font = Enum.Font.GothamBold
	restart.TextSize = 16
	restart.Text = touch and "재시작" or "R   재시작"
	restart.TextColor3 = rgb(snow)
	restart.Activated:Connect(function()
		reset()
	end)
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
	button(panel, 545, 6, 99, 42, touch and "비교" or "B   비교", compare)
	local function centered(width, h, base, y)
		local frame = ui("Frame", safe, dark, width, h, 14)
		frame.AnchorPoint = anchor(0.5, base)
		frame.Position = UDim2.new(0.5, 0, base, y)
		return frame
	end
	local w = 608
	local bottom = centered(w, 78, 1, -9)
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
	for i = 1, 4 do
		ammo[i] = bar(163 + (i - 1) * 36, 12, 31, 29, "FFE494")
	end
	local pulse = button(bottom, 316, 7, 126, 38, "", special)
	local enemy = at(bottom, "", 451, 5, 146, 24, 16, "FF92A1")
	local life = bar(457, 31, 136, 10, "FF6078")
	local hint = at(bottom, "", 2, 46, w - 4, 28, 15, snow)
	local notice = centered(274, 42, 0.5, 0)
	notice.Position = UDim2.new(0.5, 0, 0.5, 0)
	local text = label(notice, "", 0, 274, 42, 17, mint)
	local board = centered(680, 306, 0.5, 0)
	board.Visible = false
	at(board, "시점별 전투 기록    /    일시정지", 0, 7, 680, 43, 21, mint)
	local widths = { 122, 72, 94, 82, 92, 92, 94 }
	local rows = {}
	for i = 0, 3 do
		local row = ui("Frame", board, if i == 0 then nil else "263D50", 648, 39, 8)
		row.Position = xy(16, 51 + i * 43)
		rows[i] = {}
		local x = 0
		for j, title in
			{ "시점", "시간", "명중/발사", "명중률", "준 피해", "받은 피해", "처치/사망" }
		do
			rows[i][j] = at(
				row,
				i == 0 and title or "",
				x,
				0,
				widths[j],
				39,
				i == 0 and 15 or 17,
				i == 0 and mint or snow
			)
			x += widths[j]
		end
	end
	at(
		board,
		"공격은 발사 시점, 피격은 맞은 시점에 기록됩니다. 재시작해도 기록은 유지됩니다.",
		0,
		222,
		680,
		26,
		14,
		"C6D7E5"
	)
	button(
		board,
		65,
		255,
		262,
		40,
		touch and "기록 삭제 및 재시작" or "X   기록 삭제 및 재시작",
		erase
	)
	local resume = button(board, 353, 255, 262, 40, touch and "계속하기" or "B   계속하기", compare)
	resume.BackgroundColor3 = rgb(mint)
	resume.TextColor3 = rgb(dark)
	local extra = Instance.new("UIScale")
	extra.Parent = board
	local badge = Instance.new("UIScale")
	badge.Parent = notice
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	local lower = Instance.new("UIScale")
	lower.Parent = bottom
	local function resize()
		scale.Scale =
			math.clamp(math.min((safe.AbsoluteSize.X - 16) / 650, safe.AbsoluteSize.Y / 525), 0.45, 1.16)
		extra.Scale =
			math.max(0.1, math.min(1.16, (safe.AbsoluteSize.X - 14) / 680, (safe.AbsoluteSize.Y - 14) / 306))
		badge.Scale = scale.Scale
		lower.Scale = math.min(scale.Scale, math.max(0.42, (safe.AbsoluteSize.X - 20) / w))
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
	return {
		screen = screen,
		plate = plate,
		thumb = thumb,
		safe = safe,
		sight = sight,
		update = function(duel, comparing, kind, reach, lookYaw, blocked)
			local a, b = duel.player, duel.bot
			local mode = a.mode
			updateSight(
				mode == 3 and not comparing and screen.Enabled and a.hp > 0 and duel.phase ~= "ko",
				a,
				kind,
				reach,
				duel.hitmark,
				blocked
			)
			for i, control in controls do
				control.BackgroundColor3 = rgb(i == mode and mint or "263D50")
				control.TextColor3 = rgb(i == mode and dark or snow)
			end
			panel.Visible = not comparing
			bottom.Visible = not comparing
			board.Visible = comparing
			notice.Visible = not comparing and duel.phase == "ko"
			if comparing then
				for i, r in duel.stats do
					local data = {
						names[i].name,
						string.format("%.1f초", r.seconds),
						r.hits .. "/" .. r.shots,
						r.shots > 0 and string.format("%.0f%%", 100 * r.hits / r.shots) or "–",
						tostring(r.dealt),
						tostring(r.taken),
						r.kills .. "/" .. r.deaths,
					}
					for j, value in data do
						rows[i][j].Text = value
					end
				end
				return
			end
			if duel.phase == "ko" then
				text.Text = string.format("%s   ·   %.1f초 후 재배치", duel.result, duel.wait)
			end
			hp.Text = "나    " .. a.hp .. " / " .. duel.health
			hp.TextColor3 = rgb(a.flash > 0 and "FF7E80" or mint)
			enemy.Text = (b.wind > 0 and "발사 임박  " or "BOT    ") .. b.hp .. " / " .. duel.health
			enemy.TextColor3 = rgb(duel.hitmark > 0 and snow or b.wind > 0 and "FFCE53" or "FF92A1")
			health.Size = UDim2.fromScale(a.hp / duel.health, 1)
			life.Size = UDim2.fromScale(b.hp / duel.health, 1)
			for i, cell in ammo do
				cell.Size = UDim2.fromScale(i <= a.ammo and 1 or i == a.ammo + 1 and a.reload or 0, 1)
			end
			pulse.Text = (touch and "펄스  " or "E  펄스  ")
				.. (a.energy >= 100 and "준비" or math.floor(a.energy) .. "%")
			pulse.BackgroundColor3 = rgb(a.energy >= 100 and "FFE494" or "304D64")
			pulse.TextColor3 = rgb(a.energy >= 100 and dark or snow)
			local dx, dz = b.x - a.x, b.z - a.z
			local angle = math.atan2(dx, -dz) - lookYaw
			local behind = mode ~= 1 and math.cos(angle) < 0.5
			if duel.phase == "ready" and mode == 3 then
				hint.Text = touch and "오른쪽 드래그로 중앙 조준 및 연사    ·    왼쪽 이동"
					or "마우스 상하좌우 조준     WASD 이동     좌클릭 연사     E 펄스     B 기록"
			elseif duel.phase == "ready" then
				hint.Text = touch and "왼쪽으로 이동하거나 오른쪽을 눌러 발사하면 시작"
					or "WASD 이동 또는 좌클릭 발사로 시작     ·     V 시점 전환     B 기록"
			elseif behind and duel.phase == "live" then
				hint.Text = math.sin(angle) > 0 and "봇 방향     오른쪽으로 회전  →"
					or "←  왼쪽으로 회전     봇 방향"
			elseif touch then
				hint.Text = mode == 1
						and "왼쪽 이동    /    오른쪽 드래그로 방향 조준 및 연사"
					or "왼쪽 이동    /    오른쪽 드래그로 회전 및 연사"
			else
				hint.Text =
					"WASD 이동     좌클릭 연사     우클릭 / E 펄스     V 시점 전환     H 안내 숨김"
			end
		end,
	}
end
return Panel
