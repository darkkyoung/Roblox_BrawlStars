-- Tile centres are indexed from (0,0) at the northwest corner, rim included.
local T = if script then require(script.Parent.Tuning) else require("./Tuning")
local Y = {
	w = 57, h = 69, cell = 6, start = { x = 0, z = 60 },
	radius = T.Radius, speed = T.MoveSpeed, walls = {}, grass = {}, pitch = 67,
}
local function rect(list, s, x, z, u, v, kind)
	table.insert(list, {
		x = (x + u - 20) * 3 * s, z = (z + v - 24) * 3 * s,
		w = (u - x + 1) * 6, d = (v - z + 1) * 6,
		kind = kind, h = kind == "grass" and 4 or 6,
		id = string.format(kind == "grass" and "G%02d" or "W%02d", #list + 1),
	})
end
for _, s in {1,-1} do
	for _, r in {{4,5,6,6},{13,4,15,5},{8,9,9,10},{15,9,16,10},{3,10,4,11}} do
		rect(Y.walls,s,r[1],r[2],r[3],r[4],r[1]==3 and "crate" or "stone")
	end
	for _, r in {{1,4,3,6},{17,5,19,7},{5,8,7,9},{12,7,14,8},{1,10,2,11},{18,10,19,11}} do
		rect(Y.grass,s,r[1],r[2],r[3],r[4],"grass")
	end
	rect(Y.walls,s,0,0,20,0,"edge")
	rect(Y.walls,s,0,1,0,23,"edge")
end
function Y.spawn(i)
	local s = i <= 3 and 1 or -1
	return ({0,-24,24})[(i-1)%3+1]*s, 60*s
end
-- Near orthographic. Preserve north and favour the opposing half for either team.
Y.defaults = {depth=63, pitch=Y.pitch, fov=T.Fov, preset=1}
function Y.camera(a, aspect, settings)
	local pitch = math.rad(settings.pitch)
	local t = math.tan(math.rad(settings.fov/2))
	local k = t/math.tan(pitch)
	local overview = settings.preset == 3
	local depth = settings.preset == 2 and 48 or settings.depth
	local h = depth * math.max(1, 1.05/math.max(0.45,aspect))
	local x = a.x
	local z = a.z + (a.team == 1 and -1 or 1) * h * 0.075
	if overview then
		-- The near edge is narrower than the centre in a perspective projection.
		h = math.max(165, 136/(math.sin(pitch)*math.max(0.1,aspect)*(1-k)))
		x,z = 0,0
	else
		-- Pan towards the playfield at the rim, keeping the player in the middle 60%.
		local w = h*math.sin(pitch)*aspect*(1-k*k)
		local function follow(c, limit, span)
			local edge = math.max(0,limit-span/2)
			return math.clamp(math.clamp(c,-edge,edge),c-span*.17,c+span*.17)
		end
		x = follow(x,72,w)
		z = follow(z,87,h)
	end
	local distance = h*0.5*math.sin(pitch)*(1-k*k)/t
	return {x=x,y=distance*math.sin(pitch),z=z+h*k/2+distance*math.cos(pitch),pitch=pitch,fov=settings.fov}
end
return Y
