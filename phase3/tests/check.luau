local rig=dummy.windy
assert(#rig.joints==15 and rig.actor==actor)
if simulateFailure then
 assert(failures==1 and rig.model.Name=="Windy_Parts" and #rig.keep==0)
else
 assert(failures==0 and rig.model.Name=="Windy")
 assert(madeV==8127 and madeF==15898 and madeM==15 and #rig.keep==16)
end
for _,j in rig.joints do
 assert(j.motor.Part0 and j.motor.Part1 and not j.motor.Part1.CanCollide)
end
local function capture(name)
 if testTouch or simulateFailure then return end
 local function out(k,q)
  local dat={"POSE",name,k}
  for _,v in {q.Position,q.x,q.y,q.z} do
   for _,n in {v.X,v.Y,v.Z} do assert(n==n);table.insert(dat,tostring(n)) end
  end
  print(table.concat(dat," "))
 end
 local global={[rig.nodes.Root]=rig.nodes.Root.CFrame}
 for _,j in rig.joints do
  local m=j.motor
  global[m.Part1]=global[m.Part0]*m.C0*m.C1:Inverse()
  out(j.key,global[m.Part1])
 end
 out("Gun",dummy.gun.CFrame)
 out("Lamp",dummy.lamp.CFrame)
 out("Camera",cam.CFrame)
end
press("R");draw(65)
capture("idle")
local now=rig.clock
press("B");draw(20);assert(now==rig.clock);press("B")
input.keys[K.W]=true;draw(17);assert(rig.run>.9);capture("run")
input.keys[K.W]=false
assert(duel:fire(false,false));draw(2);assert(rig.shot<.1 and rig.clip[1]==.19);capture("fire")
draw(18);actor.energy=100
assert(duel:fire(false,true));draw(3);assert(rig.shot<.1 and rig.clip[1]==.34);capture("pulse")
actor.flash=.16;draw(2);assert(rig.flash.Enabled and rig.pain<.1);capture("hit")
actor.hp=0;duel.result="다시 도전";duel.phase="ko";duel.wait=1.75;draw(46)
assert(rig.fall>.65 and rig.nodes.Root.CFrame.Position.Y>0)
capture("down")
draw(62);assert(actor.hp==120 and rig.clock<.1);capture("spawn")
print("Windy OK",simulateFailure and "native parts" or "baked",#rig.joints,madeV,madeF,madeU)
