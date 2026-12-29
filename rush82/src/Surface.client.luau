-- Optional local visuals. Collision, bush concealment and shots always use Yard rectangles.
local assets = game:GetService("AssetService")
local folder = script.Parent
local yard = workspace:FindFirstChild("CrystalYard") or game:GetService("ReplicatedStorage"):FindFirstChild("CrystalYard") or workspace:WaitForChild("CrystalYard")
local Y = require(folder:WaitForChild("Yard"))
local art = folder:WaitForChild("Art")
local cache = {}
local function hex(s, i)
	return tonumber(string.sub(s,i,i+3),16)
end
local function bake(name)
	local data = require(art:WaitForChild(name))
	local mesh = assert(assets:CreateEditableMesh(), "EditableMesh budget exhausted")
	local vertices, colors = {}, {}
	for i,c in data.colors do
		colors[i] = mesh:AddColor(Color3.fromHex(c),1)
	end
	local v, f, size = data.vertices, data.faces, data.size
	for i=1,#v,12 do
		table.insert(vertices,mesh:AddVertex(Vector3.new(
			hex(v,i)/100-size[1]/2,hex(v,i+4)/100-size[2]/2,hex(v,i+8)/100-size[3]/2)))
	end
	for i=1,#f,14 do
		local face = mesh:AddTriangle(vertices[hex(f,i)],vertices[hex(f,i+4)],vertices[hex(f,i+8)])
		local c = colors[tonumber(string.sub(f,i+12,i+13),16)]
		mesh:SetFaceColors(face,{c,c,c})
		local normal = mesh:AddNormal()
		mesh:SetFaceNormals(face,{normal,normal,normal})
		if (i-1) % (14*600) == 0 then task.wait() end
	end
	local template = assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
	template.Name = name
	template.Anchored = true
	template.CanCollide, template.CanQuery, template.CanTouch = false,false,false
	template.Color = Color3.fromHex("FFFFFF")
	template.Material = Enum.Material.SmoothPlastic
	template.Size = Vector3.new(table.unpack(size))
	local result = {template=template, mesh=mesh, offset=data.offset}
	cache[name] = result
	return result
end
local function replace(groupName, name, x, z)
	local group = yard:WaitForChild(groupName)
	local source = cache[name] or bake(name)
	local p = source.template:Clone()
	local o = source.offset
	local sink = string.sub(groupName,1,3)=="Pad" and .32 or 0
	p.CFrame = CFrame.new(x+o[1],o[2]-sink,z+o[3])
	-- Leave the baked Part version intact until we have a functional replacement.
	local old = group:GetChildren()
	if old[1] then p.LocalTransparencyModifier = old[1].LocalTransparencyModifier end
	p.Parent = group
	group.ChildAdded:Connect(function(child)
		if child.Name == "Block" then child:Destroy() end
	end)
	for _,child in old do
		if child.Name == "Block" then child:Destroy() end
	end
end
local completed = 0
local function install(id,name,x,z)
	replace(id,name,x,z)
	completed += 1
	yard:SetAttribute("MeshGroups",completed)
end
local ok,reason = pcall(function()
	for _,g in Y.grass do
		install(g.id,g.w~=g.d and "Leaves32" or g.w==18 and "Leaves33" or "Leaves22",g.x,g.z)
	end
	install("Mine","Amethyst",0,0)
	for _,w in Y.walls do
		if w.kind ~= "edge" then
			install(w.id,w.kind=="crate" and "Break22" or w.w==18 and "Wall32" or "Wall22",w.x,w.z)
		end
	end
	for i=1,6 do
		local x,z = Y.spawn(i)
		install("Pad"..i,z<0 and "NorthPad" or "SouthPad",x,z)
	end
	install("Quarry","Cliffs",0,0)
	install("Rails","Railway",0,0)
	install("Cart","OreCarts",0,0)
end)
yard:SetAttribute("ArtMode",ok and "Blender" or completed>0 and "Mixed" or "Parts")
if not ok then warn("Crystal Yard | Using built-in geometry where needed",reason) end
