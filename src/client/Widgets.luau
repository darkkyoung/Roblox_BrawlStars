local S = require(script.Parent.Shapes)
local U = {
	ink = "142A46",
	quiet = "526A80",
	paper = "FFFCF4",
	teal = "088981",
	yellow = "FFCA38",
	hot = "FF714E",
	blue = "1D97D5",
	snow = "FFFFFF",
}
local at = UDim2.fromOffset
function U.corner(p, n)
	local a = Instance.new("UICorner")
	a.CornerRadius = UDim.new(0, n)
	a.Parent = p
end
function U.stroke(p, c, w, t)
	local a = Instance.new("UIStroke")
	a.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	a.Thickness = w
	a.Color = S.col(c)
	a.Transparency = t or 0
	a.Parent = p
	return a
end
function U.gradient(p, top, bottom, angle)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(S.col(top), S.col(bottom))
	g.Rotation = angle or 90
	g.Parent = p
	return g
end
function U.rect(parent, x, y, w, h, c, r, t)
	local p = Instance.new("Frame")
	p.Position = at(x, y)
	p.Size = at(w, h)
	p.BorderSizePixel = 0
	p.BackgroundColor3 = S.col(c or U.ink)
	p.BackgroundTransparency = t or 0
	if r and r > 0 then
		U.corner(p, r)
	end
	p.Parent = parent
	return p
end
function U.text(m, str, x, y, w, h, n, c, align, heavy)
	local a = Instance.new("TextLabel")
	a.Position = at(x, y)
	a.Size = at(w, h)
	a.BackgroundTransparency = 1
	a.Font = heavy and Enum.Font.GothamBlack or Enum.Font.GothamBold
	a.TextColor3 = S.col(c or U.ink)
	a.TextSize = n
	a.Text = str
	a.TextXAlignment = align == "L" and Enum.TextXAlignment.Left
		or align == "R" and Enum.TextXAlignment.Right
		or Enum.TextXAlignment.Center
	a.TextWrapped = true
	a.RichText = false
	a.Parent = m
	return a
end
function U.card(m, x, y, w, h, color, r)
	U.rect(m, x, y + 5, w, h, U.ink, r or 18, 0.67)
	local p = U.rect(m, x, y, w, h, color or U.paper, r or 18)
	U.stroke(p, "FFFFFF", 1.5, 0.5)
	return p
end
function U.button(m, str, x, y, w, h, bg, fg, n, cb, round)
	local a = Instance.new("TextButton")
	a.Position = at(x, y)
	a.Size = at(w, h)
	a.BorderSizePixel = 0
	a.BackgroundColor3 = S.col(bg)
	a.Font = Enum.Font.GothamBold
	a.TextColor3 = S.col(fg)
	a.TextSize = n or 20
	a.Text = str
	a.AutoButtonColor = true
	a.Name = str ~= "" and str or "Select"
	a.Parent = m
	U.corner(a, round or 13)
	-- Activated supplies an InputObject and a click count. Actions take no arguments.
	if cb then
		a.Activated:Connect(function()
			cb()
		end)
	end
	return a
end
function U.fill(m, x, y, w, h, bg, fg)
	local track = U.rect(m, x, y, w, h, bg, h * 0.5)
	local fill = U.rect(track, 0, 0, w, h, fg, h * 0.5)
	return fill
end
function U.pct(p, f)
	p.Size = UDim2.fromScale(math.clamp(f, 0, 1), 1)
end
-- Small pictograms built from GUI geometry keep this place independent of asset IDs.
function U.glyph(parent, id, x, y, c)
	local base = U.rect(parent, x, y, 58, 58, U.ink, 0, 1)
	local function mark(a, b, w, h, r, angle, color)
		local k = U.rect(base, a - w / 2, b - h / 2, w, h, color or c, r)
		k.Rotation = angle or 0
		return k
	end
	local function ring(a, b, d, t)
		local p = mark(a, b, d, d, d / 2)
		p.BackgroundTransparency = 1
		U.stroke(p, c, t)
	end
	if id == "relay" or id == "emblem" then
		mark(29, 29, 33, 33, 5, 45)
		mark(29, 29, 19, 19, 3, 45, U.ink)
		mark(29, 29, 8, 8, 1, 45)
	elseif id == "ball" then
		ring(31, 27, 36, 4)
		mark(31, 27, 15, 15, 6, 45)
		for j = 1, 3 do
			mark(13, 36 + j * 4, 13, 2, 1, -19)
		end
	elseif id == "clash" then
		for _, a in { -45, 45 } do
			mark(29, 29, 7, 46, 3, a)
		end
		mark(14, 44, 15, 4, 2, 45)
		mark(44, 44, 15, 4, 2, -45)
	elseif id == "zone" then
		ring(29, 29, 38, 4)
		ring(29, 29, 21, 3)
		mark(29, 29, 8, 8, 5)
	elseif id == "beacon" then
		ring(29, 22, 24, 3)
		mark(29, 22, 11, 11, 6)
		mark(29, 36, 4, 21, 2)
		mark(29, 47, 31, 5, 2)
	elseif id == "push" then
		mark(21, 26, 27, 23, 4)
		mark(42, 30, 13, 16, 3)
		for _, a in { 16, 41 } do
			mark(a, 42, 11, 11, 6)
		end
	elseif id == "flag" then
		mark(15, 30, 5, 42, 2)
		mark(31, 19, 26, 20, 3, 9)
	elseif id == "raid" then
		mark(29, 29, 41, 38, 6)
		mark(29, 29, 24, 24, 12, 0, U.ink)
		mark(29, 29, 11, 11, 6)
	elseif id == "boss" then
		mark(29, 31, 42, 29, 8)
		mark(29, 13, 4, 11, 2)
		mark(29, 9, 9, 9, 5)
		for _, a in { 20, 38 } do
			mark(a, 30, 8, 11, 4, 0, U.ink)
		end
	elseif id == "solo" then
		mark(29, 18, 19, 19, 10)
		mark(29, 39, 33, 18, 8)
	elseif id == "duo" then
		for _, a in { 17, 41 } do
			mark(a, 20, 15, 15, 8)
			mark(a, 39, 20, 17, 7)
		end
	else
		for j = 1, 3 do
			mark(j * 14, 29, 9, 22, 4, -18)
		end
		mark(29, 46, 36, 5, 2)
	end
	return base
end
return U
