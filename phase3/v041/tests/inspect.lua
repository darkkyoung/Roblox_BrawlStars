local out=...
local place=fs.read('../../builds/ParcelRush-Phase3-Windy-v0.4.1.rbxl','rbxl')
local function child(o,n)return assert(o:FindFirstChild(n),n) end
local client=child(child(child(place,'StarterPlayer'),'StarterPlayerScripts'),'Phase3')
local data=child(client,'WindyData')
local count=tonumber(child(data,'Count').Value)
local pieces={}
for i=1,count do
 local text=child(data,tostring(i))
 assert(text.ClassName=='StringValue')
 pieces[i]=tostring(text.Value)
end
fs.write(out..'/data.txt',table.concat(pieces),'txt')
local n=0
for _,c in ipairs(client:GetChildren()) do
 if c~=data then
  assert(c.ClassName==(c.Name=='Play' and 'LocalScript' or 'ModuleScript'))
  fs.write(out..'/'..c.Name..'.luau',tostring(c.Source),'txt')
  n=n+1
 end
end
assert(n==12,n)
local setup=child(child(place,'ServerScriptService'),'Setup')
assert(tostring(setup.Source)==tostring(fs.read('../../phase2/Setup.server.luau','txt')))
local court=child(child(place,'Workspace'),'TestCourse')
local total=0
for _,p in ipairs(court:GetDescendants())do
 if p.ClassName=='Part'then assert(p.Anchored and not p.CanCollide);total=total+1 end
end
assert(total==472)
print('RBXL OK',n+1,'scripts',total,'arena parts',count,'chunks')
