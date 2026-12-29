local S = require("../src/Squad")
local Y = require("../src/Yard")
local N = require("../src/Pursuit")
local R = require("../src/Roles")
local G = require("../src/Gems")
local s = S.new()
local cells,counts = {},{}
for _,list in {Y.walls,Y.grass} do
	for _,r in list do
		for x=r.x-r.w/2+3,r.x+r.w/2-3,6 do
			for z=r.z-r.d/2+3,r.z+r.d/2-3,6 do
				local k = x*1000+z
				assert(x%6==0 and z%6==0 and not cells[k])
				cells[k] = r.kind
				counts[r.kind] = (counts[r.kind] or 0)+1
			end
		end
	end
end
for k,v in cells do assert(cells[-k]==v) end
assert(counts.grass==76 and counts.stone==40 and counts.crate==8 and counts.edge==88)
local queue,seen = {s.graph[0]},{[s.graph[0]]=true}
local i=1
while queue[i] do
	for _,p in queue[i].links do
		if not seen[p] then
			table.insert(queue,p)
			seen[p]=true
		end
	end
	i+=1
end
assert(#queue==19*23-48)
for _,a in s.units do
	assert(seen[s.graph[a.x/6*40+a.z/6]] and not R.bush(a))
end
print("21x25 rotational symmetry and connected tiles",#queue)
local inputs = {}
for id=1,6 do inputs[id]={x=0,f=0,yaw=0} end
local function ticks(n)
	for _=1,n do s:step(inputs) end
end
ticks(362)
assert(#s.gems==1)
s.units[1].x,s.units[1].z = s.gems[1].x,s.gems[1].z
ticks(25)
assert(s.totals[1]==1 and #s.gems==0)
s.units[1].gems=10
ticks(2)
assert(s.lead==1)
s.units[4].gems=10
ticks(2)
assert(s.lead==0 and s.hold==0)
s:hit(s.units[1],s.units[4],500,{victims={}})
ticks(1)
assert(#s.gems==10 and s.lead==1 and s.totals[2]==0)
for _,g in s.gems do assert(N.clear(s.map,g,g,1)) end
s:reset()
s.units[1].gems=10
ticks(1800)
assert(not s.winner)
ticks(1)
assert(s.winner==1)
local before=s.t
ticks(60)
assert(before==s.t)
s:reset()
s.t=G.duration-0.005
ticks(1)
assert(s.winner==0)
print("Drop, tie cancellation, hold, freeze and timeout OK")
for level=1,3 do
	s:reset()
	s.difficulty=level
	for frame=1,120*181 do
		s:step({})
		if frame%6==0 then
			assert(s.issued==#s.gems+s.totals[1]+s.totals[2])
			table.clear(s.events)
		end
		if s.winner then break end
	end
	print("Bot match",level,math.floor(s.t),s.totals[1],s.totals[2],#s.gems,s.winner)
	assert(s.winner and s.totals[1]+s.totals[2]>=10)
end
