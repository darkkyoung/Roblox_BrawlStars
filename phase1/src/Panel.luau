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
function Panel.create(gui, touch, names, selectView, reset)
	local screen = Instance.new("ScreenGui")
	screen.Name = "Controls"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	screen.DisplayOrder = 8
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = gui
	local safe = ui("Frame", screen, nil, 0, 0)
	safe.Size = UDim2.fromScale(1, 1)
	local panel = ui("Frame", safe, dark, 546, 54, 15)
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
	restart.Text = touch and "처음 위치" or "R   원위치"
	restart.TextColor3 = rgb(snow)
	restart.Activated:Connect(function()
		reset()
	end)
	local w = touch and 400 or 688
	local bottom = ui("Frame", safe, dark, w, 46, 13)
	bottom.AnchorPoint = anchor(0.5, 1)
	bottom.Position = UDim2.new(0.5, 0, 1, -12)
	bottom.BackgroundTransparency = 0.08
	local guide = label(bottom, "", 0, w - 104, 46, 16)
	local meter = label(bottom, "", w - 104, 104, 46, 16, mint)
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	local lower = Instance.new("UIScale")
	lower.Parent = bottom
	local function resize()
		scale.Scale =
			math.clamp(math.min((safe.AbsoluteSize.X - 16) / 546, safe.AbsoluteSize.Y / 525), 0.45, 1.16)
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
		update = function(mode, speed)
			if controls[mode].BackgroundColor3 ~= rgb(mint) then
				for i, b in controls do
					b.BackgroundColor3 = rgb(i == mode and mint or "263D50")
					b.TextColor3 = rgb(i == mode and dark or snow)
				end
				local text
				if touch then
					text = mode == 1 and "왼쪽 이동     오른쪽 조준"
						or "왼쪽 이동     오른쪽 시점 회전"
				else
					local middle = mode == 1 and "마우스  조준" or "마우스  회전"
					text = "WASD  이동      " .. middle .. "      V  시점 전환      H  안내 숨김"
				end
				guide.Text = text
			end
			local t = string.format("%.1f st/s", speed)
			if t ~= meter.Text then
				meter.Text = t
			end
		end,
	}
end
return Panel
