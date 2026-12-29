local S = require("../src/Squad")
for level=1,3 do
	local wins = {0,0}
	for turn=0,5 do
		local s = S.new()
		s.difficulty=level
		s.angle=turn*math.pi/3
		for frame=1,120*181 do
			s:step({})
			if frame%12==0 then table.clear(s.events) end
			if s.winner then break end
		end
		if s.winner~=0 then wins[s.winner]+=1 end
		print(level,turn,s.winner,math.floor(s.t),s.totals[1],s.totals[2])
	end
	print("South/North wins",level,wins[1],wins[2])
end
