-- Stable ids are used on the wire and in profiles. Only the server assigns teams.
local C = { version = "0.1", tick = 1 / 30, radius = 1.62 }
C.views = { "탑다운", "높은 3인칭", "일반 3인칭" }
C.teamColors = { "16B9FF", "FA4967", "43D898", "F5BD36", "A270FF", "F174BF", "F48139", "53DBED" }
C.modeOrder = { "relay", "zone", "ball", "push", "clash", "squad", "solo", "duo", "raid", "beacon", "flag", "boss" }
C.default = "clash"
C.modes = {}
local function mode(id, en, name, seconds, limit, style, rule, map, color)
	C.modes[id] = {
		id = id,
		en = en,
		name = name,
		time = seconds,
		limit = limit,
		style = style,
		rule = rule,
		map = map,
		color = color,
		n = (style == "solo" or style == "duo") and 8 or (style == "boss" and 3 or 6),
		players = style == "solo" and "8인 개인"
			or style == "duo" and "2인 × 4팀"
			or style == "boss" and "3인 협동"
			or "3 대 3",
	}
end
mode(
	"relay",
	"Parcel Relay",
	"택배 릴레이",
	150,
	9,
	"team",
	"중앙에서 상자를 최대 3개 모아 우리 배송대에 9개를 먼저 배달하세요.",
	"순환 분류장",
	"12A997"
)
mode(
	"zone",
	"Zone Rally",
	"거점 쟁탈",
	150,
	100,
	"team",
	"빛나는 원을 단독으로 점령해 100점을 모으세요. 20초마다 거점이 바뀝니다.",
	"쌍둥이 정원",
	"388EE2"
)
mode(
	"ball",
	"Rocket Ball",
	"로켓볼",
	150,
	3,
	"team",
	"공을 잡고 공격으로 패스하거나 슛하세요. 상대 골대에 3골을 넣으세요.",
	"스프링 스타디움",
	"12A56F"
)
mode(
	"push",
	"Convoy Push",
	"화물 호위",
	165,
	100,
	"team",
	"트럭 옆에서 상대를 몰아내고 상대편 종점까지 미세요. 시간 종료 시 위치로 판정합니다.",
	"바람길 터미널",
	"D98225"
)
mode(
	"clash",
	"Team Clash",
	"팀 배틀",
	150,
	20,
	"team",
	"엄폐물을 활용해 상대 팀보다 먼저 20회 처치하세요.",
	"태엽 공방",
	"DB6045"
)
mode(
	"squad",
	"Last Squad",
	"최후의 분대",
	48,
	3,
	"team",
	"라운드 안에는 부활할 수 없습니다. 상대를 모두 쓰러뜨려 3승을 먼저 거두세요.",
	"봉인 창고",
	"7164CA"
)
mode(
	"solo",
	"Solo Survival",
	"솔로 생존",
	75,
	1,
	"solo",
	"폭풍을 피하고 배터리와 구급상자를 모아 마지막까지 살아남으세요.",
	"릴 섬",
	"9459D1"
)
mode(
	"duo",
	"Duo Survival",
	"듀오 생존",
	75,
	1,
	"duo",
	"두 명이 한 팀입니다. 폭풍 안에서 동료를 지키며 마지막 팀이 되세요.",
	"유리섬 교차로",
	"885CD0"
)
mode(
	"raid",
	"Depot Raid",
	"금고 공략",
	165,
	2,
	"team",
	"중앙 펄스 상자를 상대 금고에 2번 운반하세요. 운반자를 쓰러뜨리면 상자가 떨어집니다.",
	"금고 부두",
	"D85B68"
)
mode(
	"beacon",
	"Beacon Chase",
	"비콘 추격",
	150,
	180,
	"team",
	"비콘의 원 안에서 상대를 몰아내고 180점을 모으세요. 다음 위치는 노란색입니다.",
	"구름 발전소",
	"1395B9"
)
mode(
	"flag",
	"Flag Courier",
	"깃발 배송",
	165,
	3,
	"team",
	"상대 깃발을 훔쳐 우리 발판으로 3번 귀환하세요. 떨어진 우리 깃발은 닿으면 복귀합니다.",
	"수로 광장",
	"CB5A88"
)
mode(
	"boss",
	"Mega Loader",
	"메가 로더",
	150,
	1,
	"boss",
	"빨간 예고 범위를 피해 하역 로봇을 격파하세요. 세 명이 동시에 쓰러지면 패배합니다.",
	"제1 하역장",
	"CB7534"
)
C.heroes = {
	{
		name = "윈디",
		role = "기동 사수",
		color = "FC8A24",
		hp = 120,
		speed = 15,
		ammo = 4,
		reload = 0.74,
		damage = 26,
		range = 38,
		vel = 58,
		cd = 0.27,
		skill = "돌풍 배송",
		desc = "직선 공기포 • 특수기로 전진하며 부채꼴 충격탄을 발사합니다.",
	},
	{
		name = "모찌",
		role = "방어",
		color = "59D8AB",
		hp = 180,
		speed = 12,
		ammo = 3,
		reload = 1.05,
		damage = 17,
		range = 20,
		vel = 45,
		cd = 0.53,
		skill = "구름 방벽",
		desc = "근거리 산탄 • 주변 아군과 자신에게 방어막과 회복을 줍니다.",
	},
	{
		name = "로라",
		role = "돌격",
		color = "A46AEE",
		hp = 102,
		speed = 17,
		ammo = 6,
		reload = 0.48,
		damage = 16,
		range = 30,
		vel = 64,
		cd = 0.15,
		skill = "스핀 잼",
		desc = "빠른 연사 • 돌진하며 주변 적을 공격하고 느려지게 합니다.",
	},
	{
		name = "튜나",
		role = "지원",
		color = "F18BB3",
		hp = 118,
		speed = 14,
		ammo = 4,
		reload = 0.83,
		damage = 24,
		range = 37,
		vel = 56,
		cd = 0.34,
		skill = "응급 우편",
		desc = "적에게 피해, 다친 아군에게 회복 • 주변 아군을 크게 회복합니다.",
	},
	{
		name = "잉키",
		role = "투척",
		color = "389CF6",
		hp = 110,
		speed = 13,
		ammo = 3,
		reload = 1.14,
		damage = 39,
		range = 33,
		vel = 40,
		cd = 0.5,
		skill = "잉크 소나기",
		desc = "벽 너머에 범위 공격 • 지정 지점에 연속으로 잉크를 터뜨립니다.",
	},
	{
		name = "비트",
		role = "저격",
		color = "FFBF20",
		hp = 100,
		speed = 14,
		ammo = 3,
		reload = 1.22,
		damage = 43,
		range = 53,
		vel = 87,
		cd = 0.57,
		skill = "초고속 관통",
		desc = "장거리 정밀탄 • 여러 적을 관통하는 고속 펄스를 발사합니다.",
	},
}
C.paints = {
	{ "오리지널", "", 0 },
	{ "민트 소다", "26D8B7", 120 },
	{ "선셋", "FF6461", 160 },
	{ "블루베리", "6565F0", 200 },
	{ "레몬 크림", "FFD34A", 260 },
	{ "미드나잇", "264361", 320 },
}
C.botNames = { "보리", "하루", "체리", "콩이", "코코", "밤비", "두유", "루루" }
C.teamNames = { "블루", "코랄", "민트", "골드", "퍼플", "핑크", "오렌지", "아이스" }
function C.team(modeId, i)
	if modeId == "solo" then
		return i
	elseif modeId == "duo" then
		return math.ceil(i / 2)
	elseif modeId == "boss" then
		return 1
	end
	return i <= 3 and 1 or 2
end
return C
