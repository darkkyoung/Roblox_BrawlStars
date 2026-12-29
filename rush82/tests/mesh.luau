-- Mock only the engine surface. The production loader consumes the actual baked data.
local service = new("AssetService","AssetService",game)
local task = {wait=function() end}
local Content = {fromObject=function(x) return x end}
local unavailable = testTouch
local warnings, made, faces = 0,0,0
local function warn(_,reason)
	warnings+=1
	assert(unavailable,tostring(reason))
end
local function meshMock()
	local v,c,n,t = {},{},{},{}
	return {
		AddColor=function(_,color,alpha) assert(alpha==1) table.insert(c,color) return #c end,
		AddNormal=function() table.insert(n,true) return #n end,
		AddVertex=function(_,point) table.insert(v,point) return #v end,
		AddTriangle=function(_,a,b,d)
			assert(v[a] and v[b] and v[d] and a~=b and b~=d and d~=a)
			table.insert(t,true)
			faces+=1
			return #t
		end,
		SetFaceColors=function(_,face,ids) assert(t[face] and #ids==3 and c[ids[1]]) end,
		SetFaceNormals=function(_,face,ids) assert(t[face] and #ids==3 and n[ids[1]]) end,
	}
end
function methods:CreateEditableMesh()
	if unavailable then return nil end
	return meshMock()
end
function methods:CreateMeshPartAsync(_,options)
	assert(options.CollisionFidelity==Enum.CollisionFidelity.Box)
	made+=1
	return new("MeshPart")
end
function methods:SetAttribute(k,v) self[k]=v end
function methods:Clone()
	assert(self.Anchored and not self.CanCollide and not self.CanTouch and not self.CanQuery)
	local copy = new(self.ClassName,self.Name)
	copy.Size=self.Size
	return copy
end
for _,id in {"Quarry","Rails","Cart","Pad1","Pad2","Pad3","Pad4","Pad5","Pad6"} do
	new("Model",id,yardModel)
end
for _,id in {"Mine","Quarry","Rails","Cart","Pad1","Pad2","Pad3","Pad4","Pad5","Pad6"} do
	yardModel[id].ChildAdded=signal()
	new("Part","Block",yardModel[id])
end
