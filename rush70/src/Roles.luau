local T = if script then require(script.Parent.Tuning) else require("./Tuning")
local R = { names = { "윈디", "탱커", "저격수" }, skills = { "돌풍", "충격파", "관통탄" } }
R.defaults = {}
for i, values in
	{
		{ 120, 10, 26, 1.5, 42, 47 },
		{ 220, 11, 42, 1.7, 18, 40 },
		{ 85, 9, 45, 2.2, 60, 85 },
	}
do
	local c = table.clone(T.Defaults)
	c.Health, c.MoveSpeed, c.Damage, c.Reload, c.Range, c.BoltSpeed = table.unpack(values)
	R.defaults[i] = c
end
function R.valid(data, role)
	if type(data) ~= "table" then
		return nil
	end
	local out = {}
	for _, f in T.Fields do
		local key, _, step, lo, hi = table.unpack(f)
		local v = data[key]
		if key == "Range" then
			hi = 72
		end
		if type(v) ~= "number" or not (v >= lo and v <= hi) then
			return nil
		end
		local base = R.defaults[role][key]
		out[key] = math.clamp(math.round((base + step * math.round((v - base) / step)) * 100) / 100, lo, hi)
	end
	return out
end
R.grass = {}
for _, s in { -1, 1 } do
	for _, g in { { -30, 18, 24, 12 }, { 36, 18, 12, 18 }, { -6, 48, 18, 12 }, { 9, 0, 6, 18 } } do
		table.insert(R.grass, { x = g[1] * s, z = g[2] * s, w = g[3], d = g[4] })
	end
end
function R.bush(a)
	for i, g in R.grass do
		if math.abs(a.x - g.x) <= g.w / 2 and math.abs(a.z - g.z) <= g.d / 2 then
			return i
		end
	end
	return nil
end
function R.spawn(id)
	local s = id <= 3 and 1 or -1
	return ({ 0, -24, 24 })[(id - 1) % 3 + 1] * s, 36 * s
end
return R
