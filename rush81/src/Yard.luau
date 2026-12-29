-- Tile centres are indexed from (0,0) at the northwest corner, rim included.
local T = if script then require(script.Parent.Tuning) else require("./Tuning")
local Y = {
	w = 76, h = 92, cell = 8, start = { x = 0, z = 80 },
	radius = T.Radius, speed = T.MoveSpeed, walls = {}, grass = {}, pitch = 67,
}
local function rect(list, s, x, z, u, v, kind)
	table.insert(list, {
		x = (x + u - 20) * 4 * s, z = (z + v - 24) * 4 * s,
		w = (u - x + 1) * 8, d = (v - z + 1) * 8,
		kind = kind, h = kind == "grass" and 4 or 9,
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
	return ({0,-32,32})[(i-1)%3+1]*s, 80*s
end
-- Near orthographic. Preserve north and favour the opposing half for either team.
function Y.camera(a, aspect, depth)
	local pitch = math.rad(Y.pitch)
	local t = math.tan(math.rad(T.Fov/2))
	local k = t/math.tan(pitch)
	local h = depth * math.max(1, 1.05/math.max(0.5,aspect))
	local distance = h*0.5*math.sin(pitch)*(1-k*k)/t
	local width = distance*t*aspect
	local x = math.clamp(a.x,-math.max(0,88-width),math.max(0,88-width))
	x = math.clamp(x,a.x-width*0.62,a.x+width*0.62)
	local limit = math.max(0,110-h/2)
	local z = math.clamp(a.z + (a.team == 1 and -10 or 10),-limit,limit)
	z = math.clamp(z,a.z-h*0.30,a.z+h*0.30)
	if depth>=200 then x,z=0,0 end
	return {x=x,y=distance*math.sin(pitch),z=z+h*k/2+distance*math.cos(pitch),pitch=pitch,fov=T.Fov}
end
return Y
