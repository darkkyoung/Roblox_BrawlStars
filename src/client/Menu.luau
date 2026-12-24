local C = require(game.ReplicatedStorage.Rush.Catalog)
local U = require(script.Parent.Widgets)
local Fig = require(script.Parent.Figures)
local T, B, R, K = U.text, U.button, U.rect, U.card
local ink, white, paper, yellow, teal, muted = U.ink, U.snow, U.paper, U.yellow, U.teal, U.quiet
local Menu = {}
Menu.__index = Menu
local function portrait(m, k, skin, x, y, w, h)
	local a = Instance.new("ViewportFrame")
	a.BackgroundTransparency = 1
	a.Size = UDim2.fromOffset(w, h)
	a.Position = UDim2.fromOffset(x, y)
	a.Ambient = Color3.fromRGB(190, 190, 205)
	a.LightColor = Color3.fromRGB(255, 242, 217)
	a.LightDirection = Vector3.new(-0.7, -1, 0.4)
	a.Parent = m
	local cam = Instance.new("Camera")
	cam.FieldOfView = 36
	cam.CFrame = CFrame.lookAt(Vector3.new(-4.7, 5.9, -9.14), Vector3.new(0, 2.36, 0))
	cam.Parent = a
	a.CurrentCamera = cam
	Fig.make(a, k, skin)
end
local function cta(m, str, x, y, w, h, callback)
	local a = B(m, str, x, y, w, h, white, ink, 25, callback, 15)
	U.gradient(a, "FFE380", "FFBD27")
	-- Gradient affects text too, so draw the label as a separate white-space sibling.
	a.Text = ""
	T(a, str, 0, 0, w, h, 25, ink, nil, true)
	U.stroke(a, "F8A62B", 2)
	return a
end
function Menu.new(parent, state, action)
	return setmetatable({ root = parent, state = state, act = action, view = "home" }, Menu)
end
function Menu:base(view)
	self.view = view
	local m = self.root
	m:ClearAllChildren()
	local st = self.state
	R(m, -2000, -1500, 5280, 3720, "0A233D", 0, view == "home" and 0.9 or 0.31)
	local top = R(m, 32, 20, 1216, 64, ink, 18, 0.02)
	U.glyph(top, "emblem", 3, 3, yellow)
	T(top, "PARCEL", 66, 6, 133, 52, 28, white, "L", true)
	T(top, "RUSH", 191, 6, 95, 52, 28, yellow, "L", true)
	T(top, "v" .. C.version, 286, 10, 62, 45, 16, "A0BACF", "L")
	local pr = st.pr
	T(
		top,
		"Lv. " .. (1 + math.floor(pr.xp / 300)) .. "     " .. pr.games .. "전  " .. pr.wins .. "승",
		420,
		9,
		300,
		45,
		19,
		white,
		"R"
	)
	T(top, "◆  " .. pr.coins, 745, 9, 119, 45, 20, yellow, "R")
	B(
		top,
		st.touch and C.views[st.view] .. "  ↻" or "V   " .. C.views[st.view],
		890,
		9,
		168,
		46,
		"294B67",
		white,
		18,
		function()
			self.act.camera()
			self:show(view)
		end
	)
	B(top, view == "home" and "조작법" or "홈으로", 1069, 9, 135, 46, "34627A", white, 18, function()
		self:show(view == "home" and "help" or "home")
	end)
	return m, st
end
function Menu:home()
	local m, st = self:base("home")
	local mode = C.modes[st.id]
	local hero = C.heroes[st.hero]
	local left = K(m, 38, 148, 154, 319, ink)
	for i, item in
		{
			{ "모드 선택", "modes" },
			{ "캐릭터", "fighters" },
			{ "도색 상점", "shop" },
			{
				"전적",
				"profile",
			},
		}
	do
		local y = (i - 1) * 75 + 14
		B(left, item[1], 10, y, 134, 65, i == 1 and yellow or "2B4560", i == 1 and ink or white, 20, function()
			self:show(item[2])
		end, 12)
	end
	local sel = K(m, 240, 573, 425, 88, ink)
	R(sel, 18, 15, 8, 58, hero.color, 4)
	T(sel, hero.name, 44, 10, 170, 38, 27, white, "L", true)
	T(sel, hero.role .. "  /  " .. hero.skill, 44, 44, 233, 33, 17, "B6D6E9", "L")
	B(sel, "변경", 298, 17, 108, 54, "315571", white, 19, function()
		self:show("fighters")
	end)
	local card = K(m, 750, 137, 491, 520, paper, 24)
	local header = R(card, 0, 0, 491, 146, white, 23)
	U.gradient(header, mode.color, "183750", 24)
	R(header, 21, 23, 65, 65, ink, 19, 0.21)
	U.glyph(header, mode.id, 24, 26, white)
	T(header, mode.name, 107, 14, 337, 49, 33, white, "L", true)
	T(header, mode.en .. "    /    " .. mode.players, 108, 62, 365, 33, 18, white, "L")
	T(header, mode.map, 24, 98, 227, 34, 18, white, "L")
	B(header, "모드 변경   ›", 302, 97, 169, 36, ink, white, 17, function()
		self:show("modes")
	end)
	T(card, mode.rule, 25, 158, 441, 75, 20, ink, "L")
	T(card, "참가 방식", 25, 249, 430, 26, 17, muted, "L")
	for i, txt in { "혼자 + 봇", "서버 합류" } do
		local on = (i == 2) == st.pool
		B(
			card,
			txt,
			24 + (i - 1) * 225,
			287,
			218,
			54,
			on and teal or "DFE9EC",
			on and white or muted,
			20,
			function()
				st.pool = i == 2
				self:home()
			end
		)
	end
	T(
		card,
		st.pool and "같은 서버에서 8초 동안 모집 후 봇으로 채웁니다."
			or "빈자리는 봇이 맡습니다. 바로 시작할 수 있어요.",
		23,
		350,
		445,
		43,
		16,
		muted,
		"L"
	)
	cta(card, "경기 시작    ▶", 23, 418, 445, 77, self.act.join)
end
function Menu:modes()
	local m, st = self:base("modes")
	T(m, "모드 선택", 42, 96, 350, 56, 31, white, "L", true)
	T(m, "카드를 누르면 해당 모드가 선택됩니다", 612, 103, 620, 40, 18, white, "R")
	for i, id in C.modeOrder do
		local q = C.modes[id]
		local x = 38 + (i - 1) % 4 * 304
		local y = 159 + math.floor((i - 1) / 4) * 175
		local cell = B(m, "", x, y, 289, 157, paper, ink, 20, function()
			st.id = id
			self:show("home")
		end, 18)
		local panel = R(cell, 10, 10, 269, 84, white, 12)
		U.gradient(panel, q.color, "21384E", 15)
		U.glyph(panel, id, 7, 11, white)
		T(panel, q.name, 73, 7, 189, 38, 23, white, "L", true)
		T(panel, q.en, 73, 47, 189, 26, 16, white, "L")
		T(cell, q.players, 15, 102, 115, 42, 18, ink, "L")
		T(cell, q.map, 114, 102, 157, 42, 16, muted, "R")
		if st.id == id then
			U.stroke(cell, yellow, 4)
			local dot = R(cell, 254, -7, 37, 37, yellow, 19)
			T(dot, "✓", 0, 0, 37, 37, 22, ink)
		end
	end
end
function Menu:fighters()
	local m, st = self:base("fighters")
	local row = K(m, 38, 120, 748, 552)
	T(row, "캐릭터 선택", 22, 8, 300, 54, 27, ink, "L", true)
	T(row, "모든 캐릭터 사용 가능", 345, 13, 379, 44, 17, muted, "R")
	for i, h in C.heroes do
		local a = B(
			row,
			"",
			20 + ((i - 1) % 3) * 239,
			71 + math.floor((i - 1) / 3) * 235,
			226,
			222,
			i == st.hero and "FFF0C0" or "E2EDEF",
			ink,
			20,
			function()
				st.hero = i
				self.act.hero()
				self:fighters()
			end,
			15
		)
		R(a, 12, 12, 202, 6, h.color, 4)
		portrait(a, i, st.pr.paint, 7, 16, 212, 143)
		T(a, h.name, 0, 151, 226, 34, 21, ink, nil, true)
		T(a, h.role, 0, 183, 226, 28, 16, muted)
		if i == st.hero then
			U.stroke(a, yellow, 3)
		end
	end
	local h = C.heroes[st.hero]
	local right = K(m, 807, 120, 434, 552, ink)
	T(right, h.name, 24, 19, 200, 52, 33, white, "L", true)
	T(right, h.role, 230, 21, 179, 49, 18, yellow, "R")
	for i, opt in
		{
			{ "체력", h.hp, 180 },
			{ "사거리", h.range, 53 },
			{ "이동 속도", h.speed, 17 },
			{
				"최대 탄수",
				h.ammo,
				6,
			},
		}
	do
		local y = 81 + (i - 1) * 47
		T(right, opt[1], 25, y, 113, 32, 17, "C8E1ED", "L")
		U.pct(U.fill(right, 139, y + 10, 191, 11, "35516A", h.color), opt[2] / opt[3])
		T(right, tostring(opt[2]), 335, y, 71, 31, 19, white, "R")
	end
	R(right, 23, 277, 388, 1, "39546E")
	T(right, h.skill, 25, 296, 385, 36, 24, yellow, "L")
	T(right, h.desc, 25, 347, 385, 86, 20, white, "L")
	cta(right, "이 캐릭터로 출전", 21, 461, 392, 68, function()
		self:show("home")
	end)
end
function Menu:shop()
	local m, st = self:base("shop")
	local pr = st.pr
	self.swatch = self.swatch or pr.paint
	local picked = self.swatch
	local row = K(m, 41, 125, 669, 520)
	T(row, "도색 상점", 24, 19, 534, 47, 29, ink, "L", true)
	T(
		row,
		"이번 접속 동안 경기에서 받은 코인을 사용할 수 있어요.",
		24,
		70,
		623,
		42,
		17,
		muted,
		"L"
	)
	for i, paint in C.paints do
		local card = B(
			row,
			"",
			22 + ((i - 1) % 3) * 211,
			130 + math.floor((i - 1) / 3) * 184,
			197,
			166,
			"E2EBEB",
			ink,
			20,
			function()
				self.swatch = i
				self:shop()
			end,
			16
		)
		local color = i == 1 and C.heroes[st.hero].color or paint[2]
		R(card, 62, 14, 72, 72, color, 38)
		U.glyph(card, "emblem", 69, 21, white)
		T(card, paint[1], 0, 89, 197, 31, 19, ink)
		T(
			card,
			pr.paint == i and "장착 중" or pr.owned[i] and "보유" or ("◆  " .. paint[3]),
			0,
			121,
			197,
			33,
			18,
			teal
		)
		if picked == i then
			U.stroke(card, teal, 3)
		end
	end
	local preview = K(m, 730, 125, 511, 520, ink)
	portrait(preview, st.hero, picked, 8, 13, 494, 321)
	T(preview, C.paints[picked][1], 10, 332, 491, 43, 26, white, nil, true)
	T(preview, "도색은 외형에만 적용됩니다.", 10, 378, 491, 30, 16, "ADC9DE")
	local ok = pr.owned[picked] or C.paints[picked][3] <= pr.coins
	local btn = pr.paint == picked and "장착 완료"
		or pr.owned[picked] and "장착"
		or ok and ("구매 후 장착   ◆ " .. C.paints[picked][3])
		or "코인 부족"
	if ok and pr.paint ~= picked then
		cta(preview, btn, 23, 430, 465, 66, function()
			self.act.paint(picked)
		end)
	else
		R(preview, 23, 430, 465, 66, "314F67", 15)
		T(preview, btn, 23, 430, 465, 66, 21, white)
	end
end
function Menu:profile()
	local m, st = self:base("profile")
	local card = K(m, 217, 144, 846, 439)
	local p = st.pr
	T(card, "이번 접속 기록", 37, 20, 751, 62, 31, ink, "L", true)
	local k = math.floor(p.xp / 300)
	T(card, "Lv. " .. (1 + k), 37, 103, 290, 48, 31, teal, "L")
	T(card, (p.xp % 300) .. " / 300 XP", 335, 105, 465, 40, 22, ink, "R")
	U.pct(U.fill(card, 39, 160, 765, 17, "CCDEDD", teal), (p.xp % 300) / 300)
	for i, row in { { "참가", p.games }, { "승리", p.wins }, { "처치", p.kills }, { "코인", p.coins } } do
		local tile = R(card, 39 + (i - 1) * 194, 216, 181, 130, "E3EDF0", 16)
		T(tile, row[1], 5, 12, 171, 42, 18, muted)
		T(tile, tostring(row[2]), 5, 48, 171, 65, 34, ink, nil, true)
	end
	T(card, "전적과 도색은 서버를 나가면 초기화됩니다.", 36, 368, 773, 40, 17, muted, "L")
end
function Menu:help()
	local m = self:base("help")
	local page = K(m, 126, 121, 1028, 531)
	T(page, "플레이 가이드", 36, 19, 679, 64, 32, ink, "L", true)
	local rows = {
		{ "WASD", "이동", "탑다운은 화면 기준, 3인칭은 카메라 기준으로 이동합니다." },
		{ "마우스", "조준", "탑다운에서 지면을 가리키거나 3인칭 시점을 돌리세요." },
		{
			"좌클릭",
			"기본 공격",
			"길게 눌러 연사합니다. 공을 가지고 있으면 킥으로 바뀝니다.",
		},
		{
			"우클릭 / E",
			"특수기",
			"명중하거나 시간이 지나면 충전됩니다. 게이지 100%에서 사용하세요.",
		},
		{
			"Q / Shift",
			"회피",
			"이동 방향으로 빠르게 이동합니다. 멈춘 상태에서는 조준 방향을 따릅니다.",
		},
		{
			"V / 1·2·3",
			"시점",
			"탑다운, 높은 3인칭, 일반 3인칭을 경기 중에 바로 바꿉니다.",
		},
		{
			"M / Tab",
			"메뉴·전적",
			"M으로 나가기 메뉴를 열고 Tab을 누르는 동안 팀별 기록을 봅니다.",
		},
	}
	for i, v in rows do
		local y = 92 + (i - 1) * 51
		R(page, 32, y, 165, 43, ink, 11)
		T(page, v[1], 32, y, 165, 43, 18, white)
		T(page, v[2], 218, y, 122, 43, 19, ink, "L")
		T(page, v[3], 333, y, 663, 43, 16, muted, "L")
	end
	T(
		page,
		"터치  •  왼쪽 스틱으로 이동하고 오른쪽 공격 버튼을 끌어 조준해요. 빈 곳을 쓸어 3인칭을 회전합니다.",
		34,
		460,
		957,
		55,
		17,
		teal,
		"L"
	)
end
function Menu:queue(id, names, seconds)
	self.view = "queue"
	local m = self.root
	m:ClearAllChildren()
	R(m, -2000, -1500, 5280, 3720, "0A233D", 0, 0.35)
	local page = K(m, 318, 160, 644, 381)
	T(page, C.modes[id].name, 30, 23, 584, 60, 34, ink, nil, true)
	T(
		page,
		("참가자 %d / %d     •     %d초 뒤 시작"):format(#names, C.modes[id].n, seconds),
		30,
		95,
		584,
		43,
		23,
		teal
	)
	T(page, table.concat(names, "   ·   "), 30, 139, 584, 118, 18, muted)
	B(page, "취소", 35, 286, 574, 63, ink, white, 21, self.act.leave)
end
function Menu:show(view)
	self[view](self)
end
function Menu:result(s, me, id, winner, reason, coins, xp)
	local m = self.root
	m:ClearAllChildren()
	self.view = "result"
	R(m, -2000, -1500, 5280, 3720, "071B30", 0, 0.28)
	local page = K(m, 158, 42, 964, 636)
	local win = s.actors[me].team == winner
	local name = winner == 0 and "무승부" or win and "승리!" or "패배"
	T(page, name, 33, 14, 254, 72, 44, win and teal or "DF554C", "L", true)
	local ending = reason
	if C.modes[id].style == "team" then
		local fmt = id == "push" and "%.1f%%  :  %.1f%%" or "%d  :  %d"
		ending = fmt:format(s.scores[1] + 0.0001, s.scores[2] + 0.0001) .. "    ·    " .. reason
	elseif s.boss then
		ending = reason .. "    ·    보스 HP " .. math.ceil(s.boss.hp)
	elseif winner > 0 then
		ending = reason .. "    ·    " .. C.teamNames[winner] .. " 승리"
	end
	T(page, C.modes[id].name .. "    /    " .. ending, 257, 16, 672, 40, 23, ink, "R")
	T(page, "+" .. xp .. " XP      ◆  +" .. coins, 420, 55, 507, 30, 19, teal, "R")
	Menu.stats(page, s, me, 32, 103)
	B(page, "로비", 31, 546, 277, 62, ink, white, 22, self.act.home)
	cta(page, "한 판 더", 327, 546, 604, 62, self.act.again)
end
function Menu.stats(page, w, me, x, y)
	local head = R(page, x, y, 900, 42, ink, 10)
	local col = {
		{ "참가자", 16, 196 },
		{ "캐릭터", 226, 150 },
		{ "처치", 385, 81 },
		{ "사망", 482, 81 },
		{ "피해", 581, 132 },
		{ "목표", 736, 144 },
	}
	for j, k in col do
		T(head, k[1], k[2], 0, k[3], 42, 17, white, j == 1 and "L" or nil)
	end
	for i, a in w.actors do
		local row = R(page, x, y + 46 + (i - 1) * 46, 900, 42, i == me and "FFEBAC" or "E3EBED", 8)
		R(row, 0, 5, 7, 32, C.teamColors[a.team], 4)
		local names = {
			a.name .. (a.bot and " · BOT" or i == me and " · 나" or ""),
			C.heroes[a.hero].name,
			a.kills,
			a.deaths,
			a.damage,
			a.obj,
		}
		for j, k in col do
			local t = T(row, tostring(names[j]), k[2], 0, k[3], 42, 17, ink, j == 1 and "L" or nil)
			t.TextWrapped = false
			t.TextTruncate = Enum.TextTruncate.AtEnd
		end
	end
end
return Menu
