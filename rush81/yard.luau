local Y = require("./src/Yard")
for _,list in {Y.walls,Y.grass} do
	for _,r in list do print(r.id,r.kind,r.x,r.z,r.w,r.d,r.h) end
end
for i=1,6 do print("Pad"..i,"pad",Y.spawn(i)) end
