-- Add the image and mesh contract to the Phase 2 mock host. This does not render Roblox.
local target,quality=(...)
local simulateFailure = select(2,...)=="parts"
local assets=new("AssetService","AssetService",game)
local Content={fromObject=function(x)return x end}
local madeV,madeF,madeU,madeM=0,0,0,0
local failures=0
warn=function(x)
 if simulateFailure and string.find(x,"[Windy]",1,true) then failures+=1 else error(x) end
end
cf.Inverse=cf.inverse
function cf:Lerp(q,t)
 local x=(self.x*(1-t)+q.x*t):norm()
 local z=x:cross(self.y*(1-t)+q.y*t):norm()
 return pose(self.Position*(1-t)+q.Position*t,x,z:cross(x),z)
end
function methods:CreateEditableImage(opts)
 assert(opts.Size.X==768 and opts.Size.Y==768)
 return {WritePixelsBuffer=function(_,_,size,data)
  assert(buffer.len(data)==size.X*size.Y*4)
  for i=3,buffer.len(data)-1,4 do assert(buffer.readu8(data,i)==255) end
 end,Destroy=function()end}
end
function methods:CreateEditableMesh()
 madeM+=1
 if simulateFailure and madeM==4 then return nil end
 local points,norms,uvs,faces=0,0,0,0
 return {
  AddVertex=function(_,q)points+=1;madeV+=1;return points+11000 end,
  AddNormal=function(_,q)norms+=1;assert(math.abs(q:norm().Y-q.Y)<.0001);return norms+21000 end,
  AddUV=function(_,q)uvs+=1;madeU+=1;assert(q.X>=0 and q.X<=1 and q.Y>=0 and q.Y<=1);return uvs+31000 end,
  AddTriangle=function(_,a,b,c)
   assert(math.min(a,b,c)>11000 and math.max(a,b,c)<=11000+points and a~=b and b~=c and a~=c)
   faces+=1;madeF+=1;return faces+41000
  end,
  SetFaceNormals=function(_,i,t) assert(i==41000+faces and #t==3 and math.min(unpack(t))>21000 and math.max(unpack(t))<=21000+norms) end,
  SetFaceUVs=function(_,i,t) assert(i==41000+faces and #t==3 and math.min(unpack(t))>31000 and math.max(unpack(t))<=31000+uvs) end,
  Destroy=function()end
 }
end
function methods:CreateMeshPartAsync(_,opts)
 assert(opts.CollisionFidelity==Enum.CollisionFidelity.Box)
 return new("MeshPart")
end
