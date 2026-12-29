-- Distances in studs, durations in seconds. Restart Play after changing a setting.
local settings = {
	Health = 120,
	MoveSpeed = 15,
	Radius = 1.9,
	Damage = 26,
	Capacity = 3,
	Interval = 0.36,
	Reload = 1.5,
	Range = 42,
	BoltSpeed = 72,
	BoltRadius = 0.58,
	RegenDelay = 3,
	RegenRate = 12,
	Respawn = 1.75,
	Angles = { 65 },
	DefaultAngle = 1,
	Depth = 72,
	Fov = 15,
	Exercises = { "고정 표적", "이동 표적", "전투 봇", "엄폐물 전투", "특수기 연습" },
	DefaultExercise = 3,
	StrafeSpeed = 12,

	Difficulties = { "Easy", "Normal", "Hard" },
	PulseRange = 12,
	PulseArc = 70,
	PulseDelay = 0.2,
	PulseDamage = 18,
	Push = 4,
	PushTime = 0.25,
	Charge = 25,
	CrateHP = 52,
}

-- Key, name, increment, minimum, maximum. Used by the session-only editor.
settings.Fields = {
	{ "Health", "최대 체력", 10, 50, 250 },
	{ "Damage", "기본 피해량", 2, 6, 70 },
	{ "MoveSpeed", "이동 속도", 1, 6, 26 },
	{ "Radius", "피격 반경", 0.05, 0.75, 2.5 },
	{ "Capacity", "최대 탄약", 1, 1, 8 },
	{ "Interval", "발사 간격 (초)", 0.02, 0.1, 0.8 },
	{ "Reload", "한 발 충전 (초)", 0.05, 0.3, 2.5 },
	{ "Range", "사거리", 1, 12, 48 },
	{ "BoltSpeed", "탄속", 5, 20, 100 },
	{ "BoltRadius", "탄환 반경", 0.05, 0.15, 1 },
	{ "RegenDelay", "회복 대기 (초)", 0.25, 0, 6 },
	{ "RegenRate", "초당 회복량", 2, 0, 30 },
}
local defaults = {}
for _, row in settings.Fields do
	defaults[row[1]] = settings[row[1]]
end
settings.Defaults = defaults
function settings.key()
	local parts = {}
	for i, row in settings.Fields do
		parts[i] = string.format("%.4f", settings[row[1]])
	end
	return table.concat(parts, "/")
end
return settings
