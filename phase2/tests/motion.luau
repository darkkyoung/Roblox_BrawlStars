local L = require("../src/Layout")
local M = require("../src/Motion")
local function near(x, y)
	assert(math.abs(x - y) < 1e-5, tostring(x) .. " != " .. tostring(y))
end
local function clear(a)
	for _, w in L.walls do
		local dx = math.max(0, math.abs(a.x - w.x) - w.w * 0.5)
		local dz = math.max(0, math.abs(a.z - w.z) - w.d * 0.5)
		assert(dx * dx + dz * dz >= L.radius ^ 2 - 1e-6, w.id .. " overlap at " .. a.x .. "," .. a.z)
	end
end
local switches = 0
for _, hz in { 15, 30, 60, 120, 240 } do
	for mode = 1, 3 do
		local a = M.new(L, mode)
		-- Face the camera north for the straight corridor test.
		a.yaw -= M.lookYaw(a)
		for _ = 1, 3 * hz do
			M.step(L, a, 0, 1, 1 / hz)
			clear(a)
		end
		near(a.x, 0)
		near(a.z, -25)
		for _ = 1, 3 * hz do
			M.step(L, a, 0, 1, 1 / hz)
			clear(a)
		end
		near(a.z, -L.h + L.radius)
		a = M.new(L, mode)
		-- Face the camera north for the straight corridor test.
		a.yaw -= M.lookYaw(a)
		for _ = 1, hz / 2 do
			M.step(L, a, 1, 1, 1 / hz)
		end
		near(a.x, L.speed * (math.floor(hz / 2) / hz) / math.sqrt(2))
		for _ = 1, 60 do
			local x, z, yaw = a.x, a.z, a.yaw
			M.view(a, a.mode % 3 + 1)
			switches += 1
			near(x, a.x)
			near(z, a.z)
			near(yaw, a.yaw)
		end
		M.step(L, a, 0, 0, 0.012)
		near(a.speed, 0)
	end
end
local a = M.new(L)
a.x, a.z = 0, 9
M.face(a, 25, 9)
local x, z, blocked = M.aim(L, a, 45)
assert(blocked)
near(x, 4.35)
near(z, 9)
for _ = 1, 30 do
	M.step(L, a, 1, 1, 1 / 60)
	clear(a)
end
near(a.x, 4.5 - L.radius)
near(a.z, 9 - 8 / math.sqrt(2))
M.view(a, 2)
M.step(L, a, 0, 1, 0.05)
near(a.x, 4.5 - L.radius)
M.view(a, 3)
M.face(a, -15, a.z)
assert(M.occludes(L.walls[3], a, M.camera(a, 16 / 9)))
assert(not M.occludes(L.walls[1], a, M.camera(a, 16 / 9)))
M.view(a, 1)
near(math.deg(M.camera(a, 16 / 9).pitch), 83)
assert(not M.occludes(L.walls[3], a, M.camera(a, 16 / 9)))
for _, aspect in { 4 / 3, 16 / 9, 21 / 9, 9 / 16 } do
	for mode = 1, 3 do
		for _, delta in { -5000, 0, 5000 } do
			a = M.new(L, mode)
			M.rotate(a, 200, delta)
			local cam = M.camera(a, aspect)
			local back = (cam.z - a.z) * math.cos(cam.yaw) - (cam.x - a.x) * math.sin(cam.yaw)
			for _, height in { 0, 4.3 } do
				local t = math.atan2(cam.y - height, back) - cam.pitch
				local y = 0.5 + 0.5 * math.tan(t) / math.tan(math.rad(cam.fov * 0.5))
				assert(y > 0.1 and y < (mode == 3 and 0.999 or 0.87), mode .. " clipped at " .. y)
			end
		end
	end
end
math.randomseed(329)
a = M.new(L)
local function noise()
	return 2 * math.random() - 1
end
for n = 1, 3000 do
	local right, forward = noise(), noise()
	M.view(a, 1 + n % 3)
	M.rotate(a, noise() * 700, noise() * 170)
	local dt = 1 / ({ 12, 20, 30, 60, 90, 120 })[1 + n % 6]
	for _ = 1, 20 do
		local beforeX, beforeZ = a.x, a.z
		M.step(L, a, right, forward, dt)
		clear(a)
		assert(a.speed <= L.speed + 0.0001, table.concat({ n, beforeX, beforeZ, a.x, a.z, a.speed }, ","))
	end
end
print(
	"OK: 60000 motion samples, " .. switches .. " view changes, 36 framing checks, sight lines and wall slide"
)
