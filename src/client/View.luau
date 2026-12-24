-- Camera belongs solely to the viewer. No camera state is sent to the simulation.
local View = {}
View.__index = View
local V, cf = Vector3.new, CFrame.new
local top = math.rad(83)
local settings = {
	{ back = 130 * math.cos(top), height = 130 * math.sin(top), lead = 0, fov = 31 },
	{ back = 21, height = 28.6, lead = 10.7, fov = 56 },
	{ back = 13.9, height = 10.8, lead = 8.8, fov = 61 },
}
function View.new()
	return setmetatable({ yaw = 0, pitch = 0, goal = 1 }, View)
end
function View:set(n, ax, az)
	if n == 1 then
		self.yaw = 0
	elseif self.goal == 1 then
		self.yaw = math.atan2(ax, -az)
	end
	self.pitch = 0
	self.goal = n
end
function View:turn(dx, dy)
	if self.goal == 1 then
		return
	end
	self.yaw = (self.yaw + dx * 0.0042) % (2 * math.pi)
	self.pitch = math.clamp(self.pitch + dy * 0.0022, -0.082, 0.19)
end
function View:axes()
	return math.sin(self.yaw), -math.cos(self.yaw)
end
function View:update(cam, pos, m, dt)
	local f = settings[self.goal]
	local x, z = pos.x, pos.z
	local ar = math.clamp(cam.ViewportSize.X / math.max(cam.ViewportSize.Y, 1), 0.55, 3)
	local fov = f.fov
	if self.goal == 1 then
		local span = math.max(2 * m.h + 5, (2 * m.w + 5) / ar)
		-- Preserve local situational awareness, even on the larger survival maps.
		span = math.clamp(span, 68, ar < 1.18 and 97 or 78)
		fov = math.deg(math.atan(span / 260) * 2)
		x = math.clamp(x * 0.86, -math.max(1, m.w - span * ar * 0.30), math.max(1, m.w - span * ar * 0.30))
		z = math.clamp(z * 0.86, -math.max(1, m.h - span * 0.255), math.max(1, m.h - span * 0.255))
	end
	local u, v = self:axes()
	local at = V(x, self.goal == 1 and 0 or 1.4, z)
	local dir = V(u, 0, v)
	local origin = V(x, f.height, z) - dir * f.back
	local target = at + dir * f.lead
	local nextCf = CFrame.lookAt(origin, target) * CFrame.Angles(-self.pitch, 0, 0)
	local k = self.pose and (1 - math.exp(-dt * 26)) or 1
	-- Do not rotate through the ground on a rear-facing switch.
	if self.last and self.last ~= self.goal then
		self.pose = nil
	end
	self.pose = self.pose and self.pose:Lerp(nextCf, k) or nextCf
	self.last = self.goal
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = self.pose
	cam.FieldOfView = fov
	cam.Focus = cf(target)
end
return View
