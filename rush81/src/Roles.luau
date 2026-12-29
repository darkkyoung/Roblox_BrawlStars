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
local Y = if script then require(script.Parent:WaitForChild("Yard")) else require("./Yard")
R.grass = Y.grass
function R.bush(a)
	for i, g in R.grass do
		if math.abs(a.x - g.x) <= g.w / 2 and math.abs(a.z - g.z) <= g.d / 2 then
			return i
		end
	end
	return nil
end
R.spawn = Y.spawn
return R
