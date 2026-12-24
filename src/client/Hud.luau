local kit = game.ReplicatedStorage.Rush
local C = require(kit.Catalog)
local U, S, Menu = require(script.Parent.Widgets), require(script.Parent.Shapes), require(script.Parent.Menu)
local T, B, R, K = U.text, U.button, U.rect, U.card
local ink, white, teal, gold = U.ink, U.snow, U.teal, U.yellow
local H = {}
H.__index = H
local function clock(t)
	local n = math.ceil(math.max(0, t))
	return string.format("%02d:%02d", math.floor(n / 60), n % 60)
end
local function thumb(m, x, y, r, c, label)
	local a = R(m, x - r, y - r, r * 2, r * 2, ink, r, 0.27)
	U.stroke(a, white, 2, 0.36)
	local dot = R(a, r * 0.42, r * 0.42, 1.16 * r, 1.16 * r, c, r, 0.09)
	U.stroke(dot, white, 2, 0.4)
	T(dot, label, 0, 0, 1.16 * r, 1.16 * r, 20, ink)
	a.Active = true
	return { zone = a, dot = dot, x = x, y = y, r = r }
end
function H.new(m, state, me, map, roster, act)
	local self = setmetatable(
		{ m = m, me = me, field = map, state = state, mode = C.modes[map.id], roster = roster, act = act },
		H
	)
	local h = C.heroes[roster[me].hero]
	local banner = R(m, 407, 13, 466, 65, ink, 20, 0.035)
	self.a = T(banner, "", 5, 3, 162, 59, 25, "65DCFF", nil, true)
	self.clock = T(banner, "", 165, 3, 136, 59, 28, white, nil, true)
	self.b = T(banner, "", 300, 3, 162, 59, 25, "FF8595", nil, true)
	local remark = R(m, 396, 85, 488, 37, ink, 13, 0.18)
	self.obj = T(remark, "", 3, 0, 482, 37, 17, white)
	self.score = R(m, 17, 15, 264, 55, ink, 14, 0.08)
	local myTeam = roster[me].team
	T(self.score, self.mode.name, 15, 2, 182, 29, 20, white, "L", true)
	local badge = if self.mode.style == "boss"
		then "3인 협동"
		elseif self.mode.style == "solo" then "개인전"
		else C.teamNames[myTeam] .. " 팀"
	R(self.score, 16, 36, 10, 10, C.teamColors[myTeam], 5)
	T(self.score, badge, 32, 29, 160, 23, 15, white, "L")
	B(self.score, "≡", 205, 6, 51, 43, "375775", white, 28, act.stats)
	self.camera = B(m, "", 991, 15, 193, 55, ink, white, 18, act.camera)
	B(m, "메뉴", 1192, 15, 71, 55, ink, white, 17, act.pause)
	local stats = R(m, state.touch and 380 or 22, 607, state.touch and 520 or 329, 98, ink, 18, 0.07)
	local w = state.touch and 520 or 329
	T(stats, h.name, 16, 7, 110, 32, 22, gold, "L", true)
	self.hp = T(stats, "", 116, 7, w - 133, 32, 18, white, "R")
	self.life = U.fill(stats, 16, 44, w - 32, 14, "39536D", "6AEFA9")
	self.ammo = {}
	local size = (w - 32 - (h.ammo - 1) * 5) / h.ammo
	for i = 1, h.ammo do
		self.ammo[i] = U.fill(stats, 16 + (i - 1) * (size + 5), 68, size, 14, "38516E", "63DBFF")
	end
	self.special = B(
		m,
		"",
		state.touch and 931 or 1014,
		state.touch and 477 or 607,
		state.touch and 105 or 163,
		94,
		ink,
		white,
		18,
		nil,
		22
	)
	self.dash = B(
		m,
		"",
		state.touch and 954 or 1184,
		state.touch and 594 or 607,
		state.touch and 107 or 79,
		94,
		ink,
		white,
		17,
		nil,
		22
	)
	self.special.TextWrapped = true
	self.dash.TextWrapped = true
	self.dash.Active = true
	self.special.Active = true
	self.special.Activated:Connect(act.special)
	self.dash.Activated:Connect(act.dash)
	self.power = U.fill(self.special, 10, 74, state.touch and 85 or 143, 8, "64778B", gold)
	if state.touch then
		self.left = thumb(m, 142, 565, 97, "E5EFF6", "이동")
		self.right = thumb(m, 1157, 555, 98, "FF9766", "공격")
	else
		self.hint = R(m, 376, 652, 531, 42, ink, 12, 0.15)
		self.tip = T(self.hint, "", 0, 0, 531, 42, 16, white)
	end
	local radar = R(m, 18, 81, 166, 108, ink, 13, 0.26)
	self.radar = radar
	self.dots = {}
	self.objDot = R(radar, 0, 0, 12, 12, gold, 2)
	self.objDot.Rotation = 45
	self.objDot.Visible = false
	for i, p in roster do
		local k = i == me and 13 or 8
		local dot = R(radar, 0, 0, k, k, i == me and gold or C.teamColors[p.team], 8)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		U.stroke(dot, i == me and white or ink, 1.5)
		self.dots[i] = dot
	end
	self.notice = R(m, 406, 488, 468, 64, ink, 16, 0.1)
	self.note = T(self.notice, "", 5, 4, 458, 56, 21, white)
	self.start = K(m, 239, 235, 802, 194, ink)
	self.title = T(self.start, "", 25, 18, 752, 66, 33, gold, nil, true)
	self.rule = T(self.start, "", 39, 92, 724, 81, 21, white)
	self.start.Visible = false
	self.notice.Visible = false
	return self
end
function H:overlay(key)
	if self.modal then
		self.modal:Destroy()
		self.modal = nil
	end
	self.pop = key
	if not key then
		return
	end
	local m = R(self.m, 0, 0, 1280, 720, ink, 0, 0.46)
	self.modal = m
	if key == "stats" then
		local a = K(m, 156, 68, 968, 577)
		T(a, "경기 기록", 33, 12, 300, 62, 27, ink, "L", true)
		B(a, "닫기", 806, 16, 129, 48, ink, white, 19, function()
			self:overlay()
		end)
		Menu.stats(a, self.w, self.me, 34, 85)
		T(
			a,
			"목표 수치는 모드에 따라 배달 횟수 또는 점유 시간(초)입니다.",
			35,
			512,
			895,
			44,
			17,
			U.quiet,
			"L"
		)
	else
		local a = K(m, 320, 190, 640, 328)
		T(a, "경기 메뉴", 30, 20, 580, 60, 32, ink, nil, true)
		T(
			a,
			"메뉴가 열려 있어도 경기는 계속됩니다.\n나가면 봇이 내 자리를 대신합니다.",
			32,
			90,
			576,
			94,
			20,
			U.quiet
		)
		B(a, "로비로 나가기", 27, 220, 278, 76, "DCE9ED", ink, 21, self.act.leave)
		B(a, "계속하기", 317, 220, 296, 76, gold, ink, 23, function()
			self:overlay()
		end)
	end
end
local function team(v)
	return v == 0 and "중립" or v == 3 and "경합 중" or C.teamNames[v] .. " 점유"
end
function H:update(w, watch)
	self.w = w
	local st = self.state
	local id = self.mode.id
	local a = w.actors[self.me]
	local h = C.heroes[a.hero]
	local left, right = w.scores[1], w.scores[2]
	local extra = self.mode.map
	local point
	self.a.Text = "●   " .. math.floor(left + 0.001)
	self.b.Text = math.floor(right + 0.001) .. "   ●"
	self.clock.Text = clock(w.clock)
	if w.boss then
		self.a.Text = "보스"
		self.b.Text = math.ceil(w.boss.hp / w.boss.max * 100) .. "%"
		extra = string.format("%d단계    •    %d / %d HP", w.boss.phase, math.ceil(w.boss.hp), w.boss.max)
		point = w.boss
	elseif self.field.island then
		local live = 0
		local teams = {}
		for _, p in w.actors do
			if p.hp > 0 then
				live += 1
				teams[p.team] = true
			end
		end
		local n = 0
		for _ in teams do
			n += 1
		end
		self.a.Text = id == "duo" and (n .. "팀 생존") or (live .. "명 생존")
		self.b.Text = a.kills .. " 처치"
		extra = "축소 중   •   안전 반경 " .. math.ceil(w.storm.r) .. "    /    배터리 " .. a.bonus
		point = w.storm
	elseif w.cart then
		self.a.Text = math.round(left) .. "%"
		self.b.Text = math.round(right) .. "%"
		extra = team(w.cart.team) .. "   •   트럭 가까이에서 밀기"
		point = w.cart
	elseif w.ring then
		extra = team(w.ring.team)
			.. "   •   다음 지점 "
			.. math.ceil(w.ring.wait)
			.. "초   /   "
			.. self.mode.limit
			.. "점 선취"
		point = w.ring
	elseif w.ball then
		extra = a.carry > 0 and "공 보유   •   공격으로 슛 또는 패스"
			or "3골 선취   •   공에 닿아 잡기"
		point = a.carry > 0 and self.field.goals[3 - a.team] or w.ball
	elseif id == "relay" then
		extra = "상자 " .. a.carry .. " / 3   •   " .. C.teamNames[a.team] .. " 배송대에 9개 배달"
		point = a.carry > 0 and self.field.docks[a.team] or { x = 0, z = 0 }
	elseif id == "flag" then
		extra = a.carry > 0 and "깃발 보유   •   아군 발판으로 귀환"
			or "상대 깃발을 가져와 3점 선취"
		point = a.carry > 0 and self.field.docks[a.team] or w.flags[3 - a.team]
	elseif id == "raid" then
		extra = a.carry > 0 and "펄스 보유   •   상대 금고로 돌진"
			or "중앙 펄스를 상대 금고에 두 번 전달"
		point = a.carry > 0 and self.field.docks[3 - a.team] or w.pulse
	elseif id == "squad" then
		extra = "라운드 " .. w.round .. " / 5   •   3승 선취"
	else
		extra = "20회 처치 선취   •   " .. a.kills .. " 처치   " .. a.deaths .. " 사망"
	end
	self.obj.Text = extra
	self.camera.Text = (st.touch and "↻  " or "V   ") .. C.views[st.view]
	self.hp.Text = (a.shield and "방벽   " or a.safe and "보호   " or a.slow > 0 and "감속   " or "")
		.. a.hp
		.. " / "
		.. a.max
	U.pct(self.life, a.hp / a.max)
	for i, p in self.ammo do
		U.pct(p, i <= a.ammo and 1 or i == a.ammo + 1 and a.reload / h.reload or 0)
	end
	local hot = a.energy >= 100
	self.special.Text = (st.touch and "특수기" or "E  " .. h.skill)
		.. "\n"
		.. (hot and "준비" or a.energy .. "%")
	self.special.BackgroundColor3 = S.col(hot and teal or ink)
	U.pct(self.power, a.energy / 100)
	self.dash.Text = (st.touch and "회피" or "Q")
		.. "\n"
		.. (a.dashCd > 0 and string.format("%.1f초", a.dashCd) or "준비")
	self.dash.BackgroundColor3 = S.col(a.dashCd > 0 and ink or "207BB2")
	if self.tip then
		self.tip.Text = (st.view == 1 and "마우스 조준" or "마우스로 회전")
			.. "    •    좌클릭 "
			.. (a.carry > 0 and w.ball and "킥" or "공격")
			.. "    •    E 특수기    •    Q 회피    •    M 메뉴"
	end
	local function uv(p)
		return UDim2.fromOffset(83 + p.x / self.field.w * 74, 54 + p.z / self.field.h * 47)
	end
	for i, p in w.actors do
		self.dots[i].Visible = p.hp > 0
		self.dots[i].Position = uv(p)
	end
	self.objDot.Visible = point ~= nil
	if point then
		self.objDot.AnchorPoint = Vector2.new(0.5, 0.5)
		self.objDot.Position = uv(point)
	end
	self.start.Visible = w.freeze > 0
	if w.freeze > 0 then
		self.title.Text = self.mode.name .. "     " .. math.ceil(w.freeze)
		self.rule.Text = self.mode.rule
	end
	self.notice.Visible = a.hp <= 0 and w.freeze <= 0
	self.note.Text = if a.respawn > 0
		then math.ceil(a.respawn) .. "초 뒤 부활"
		else "관전 중   •   " .. (w.actors[watch] and w.actors[watch].name or "경기장")
end
return H
