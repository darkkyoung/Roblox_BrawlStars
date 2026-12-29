-- Pure server rules. Only the server assigns ownership and resolves pickups.
local N = if script then require(script.Parent.Pursuit) else require("./Pursuit")
local G = {target=10, hold=15, duration=180, interval=5}
function G.reset(s)
	s.gems, s.totals, s.issued, s.nextGem = {}, {0,0}, 0, 3
	s.lead, s.hold, s.winner, s.restart = 0, 0, nil, 0
end
local function loose(s,x,z,delay)
	table.insert(s.gems,{x=x,z=z,ready=s.t+delay})
end
function G.drop(s,a)
	for i=1,a.gems do
		local theta = i*2.39996
		local radius = 2 + 0.75*math.sqrt(i)
		local p = {x=a.x+radius*math.cos(theta),z=a.z+radius*math.sin(theta)}
		if not N.clear(s.map,a,p,1.5) then
			p = a
		end
		loose(s,p.x,p.z,0.35)
	end
	a.gems = 0
end
function G.step(s,dt)
	if s.t >= s.nextGem and s.issued < 40 then
		local angle = (s.angle or 0) + (s.issued%2)*math.pi + math.floor(s.issued/2)*1.23
		loose(s,6*math.cos(angle),6*math.sin(angle),0.18)
		s.nextGem += G.interval
		s.issued += 1
	end
	for j=#s.gems,1,-1 do
		local g = s.gems[j]
		if s.t < g.ready then continue end
		local best, nearest = nil, 3.6^2
		-- Alternate the exact-distance tie break between sides.
		for k=1,6 do
			local a = s.units[(k-1+s.issued%2*3)%6+1]
			local d = (a.x-g.x)^2+(a.z-g.z)^2
			if a.hp>0 and d<nearest and N.clear(s.map,a,g,0) then
				best, nearest = a,d
			end
		end
		if best then
			best.gems += 1
			table.remove(s.gems,j)
		end
	end
	local totals = {0,0}
	for _,a in s.units do totals[a.team] += a.gems end
	s.totals = totals
	local lead = totals[1] == totals[2] and 0 or (totals[1]>totals[2] and 1 or 2)
	if lead == 0 or totals[lead]<G.target then
		s.lead,s.hold = 0,0
	elseif lead ~= s.lead then
		s.lead,s.hold = lead,G.hold
	else
		s.hold = math.max(0,s.hold-dt)
	end
	if s.t+1e-8 >= G.duration or (s.lead~=0 and s.hold<1e-8) then
		s.winner,s.restart = lead,5
	end
end
-- Let the closest teammate collect. Other bots retain combat positioning.
function G.goal(s,a)
	if s.lead==a.team and a.gems>0 then
		return {x=0,z=a.team==1 and 65 or -65}
	end
	local goal, cost = nil, math.huge
	for _,g in s.gems do
		local d = (a.x-g.x)^2+(a.z-g.z)^2
		if d>=cost then continue end
		local collect = true
		for _,b in s.units do
			if b.team==a.team and b.hp>0 and b~=a and not s.inputs[b.id]
				and (b.x-g.x)^2+(b.z-g.z)^2 < d then
				collect=false
				break
			end
		end
		if collect then goal,cost = g,d end
	end
	return goal
end
return G
