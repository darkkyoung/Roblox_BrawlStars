local testTouch = (...) == "touch"
input.TouchEnabled = testTouch
input.MouseEnabled = not testTouch
local menu = new("GuiService", "GuiService", game)
menu.MenuIsOpen = false
local script = new("LocalScript", "Play", client)
local yardModel = new("Model","CrystalYard",workspace)
new("Model","Mine",yardModel)
for _, list in {require(client.Yard).walls, require(client.Yard).grass} do
	for _,row in list do
		local group = new("Model",row.id,yardModel)
		group.ChildAdded = signal()
		new("Part","Block",group)
	end
end
local stage = new("Model", "TestCourse", game.ReplicatedStorage)
for _, row in require(client.Layout).walls do
	local group = new("Model", row.id, stage)
	group.ChildAdded = signal()
	new("Part", "Block", group)
end
UDim2.new = function(...)
	return { ... }
end
local vectorMeta = getmetatable(vec())
vectorMeta.__index = function(self, k)
	if k == "Magnitude" then
		return math.sqrt(self.X ^ 2 + self.Y ^ 2 + self.Z ^ 2)
	end
	return vectorMeta[k]
end
local pointer = vec(640, 360)
local delta = vec()
function methods:GetMouseDelta()
	return delta
end
function methods:GetMouseLocation()
	return pointer
end
function methods:ViewportPointToRay(x, y)
	local scale = math.tan(math.rad(self.FieldOfView * 0.5))
	local u = (x - 640) / 360 * scale
	local w = (360 - y) / 360 * scale
	return { Origin = self.CFrame.Position, Direction = self.CFrame:dir(vec(u, w, -1)) }
end
cam.ViewportSize = vec(1280, 720)
moveModels = true
function methods:WorldToViewportPoint(world)
	local camPoint = self.CFrame:inverse() * CFrame.new(world)
	local p = camPoint.Position
	local k = self.ViewportSize.Y / (-2 * p.Z * math.tan(math.rad(self.FieldOfView / 2)))
	local x, y = self.ViewportSize.X / 2 + p.X * k, self.ViewportSize.Y / 2 - p.Y * k
	return vec(x, y, -p.Z), p.Z < 0 and x >= 0 and y >= 0 and x <= self.ViewportSize.X and y <= self.ViewportSize.Y
end
