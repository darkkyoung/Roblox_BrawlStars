-- Offline safety rig: 19 joint pivots with native parts, using exactly the same tracks.
local P = {}
function P.build(r)
	local cf, rot = CFrame.new, CFrame.Angles
	for _, row in r.rows do
		local o = Instance.new("Part")
		o.Size = Vector3.new(0.08, 0.08, 0.08)
		o.Transparency = 1
		o.Name = row[1]
		o.CFrame = cf(row[9], row[10], row[11])
		o.Parent = r.model
		r.nodes[row[1]] = o
	end
	local function unit(key, tint, x, y, z, w, h, d, b, A)
		local o = Instance.new("Part")
		o.Shape = if b then Enum.PartType.Ball else Enum.PartType.Block
		o.Material = Enum.Material.SmoothPlastic
		o.Size = Vector3.new(w, h, d)
		o.Color = Color3.fromHex(tint)
		o.Massless = true
		o.CanCollide = false
		o.CanQuery = false
		o.CanTouch = false
		o.CFrame = cf(x, y, z) * (A or cf(0, 0, 0))
		o.Parent = r.model
		local fix = Instance.new("WeldConstraint")
		fix.Part0 = r.nodes[key]
		fix.Part1 = o
		fix.Parent = o
		return o
	end
	local c, f, g, o, b, s = "FFE3C9", "FFB67C", "FFAC17", "FF721F", "55332E", "EC441A"
	unit("Body", o, 0, 1.97, 0, 1.28, 1.32, 0.94, true)
	unit("Body", c, 0, 2, -0.39, 0.37, 0.69, 0.1)
	unit("Body", s, 0, 2.50, 0, 1.32, 0.49, 1.27, true)
	unit("Body", b, 0, 1.54, 0, 1.35, 0.2, 0.88)
	unit("Body", c, 0, 1.54, -0.46, 0.32, 0.3, 0.1)
	unit("Pouch", o, 0.63, 1.18, -0.46, 0.53, 0.6, 0.4, false, rot(0, -0.3, -0.14))
	unit("Pouch", c, 0.67, 1.18, -0.66, 0.19, 0.19, 0.04, false, rot(0, -0.3, 0.64))
	unit("Head", o, 0, 3.37, 0, 1.88, 1.76, 1.79, true)
	unit("Head", o, 0, 4.08, 0, 0.8, 0.42, 0.88, true)
	unit("Head", b, 0, 3.42, 0, 1.95, 0.29, 1.91, true)
	unit("Head", c, 0, 3.04, -0.52, 1.41, 1.12, 0.91, true)
	unit("Head", f, 0, 3.03, -0.62, 1.16, 0.94, 0.85, true)
	unit("Head", b, 0, 2.88, -1.035, 0.22, 0.14, 0.042, true)
	unit("Head", s, 0, 2.85, -1.058, 0.13, 0.06, 0.024, true)
	unit("Pack", o, 0, 1.85, 0.60, 1.07, 1, 0.56)
	unit("Pack", c, 0, 2.08, 0.85, 0.91, 0.48, 0.15)
	unit("Pack", b, 0, 1.76, 0.9, 0.22, 0.74, 0.13)
	unit("Pack", g, 0, 2.41, 0.96, 0.16, 0.43, 0.14)
	local function shell(tint, z, len, d)
		local barrel = unit("Air", tint, 0, 2, z, len, d, d, false, rot(0, math.pi / 2, 0))
		barrel.Shape = Enum.PartType.Cylinder
	end
	shell("D35510", -1.08, 0.78, 0.48)
	shell(b, -0.72, 0.15, 0.46)
	shell(g, -1.34, 0.09, 0.52)
	shell(c, -1.51, 0.28, 0.60)
	shell("132442", -1.652, 0.035, 0.42)
	unit("Air", b, 0, 1.71, -0.82, 0.21, 0.47, 0.19, false, rot(0.27, 0, 0))
	unit("Air", b, 0, 1.73, -1.29, 0.17, 0.32, 0.17, true)
	unit("Air", g, 0, 2.32, -1.23, 0.12, 0.25, 0.25, true)
	unit("Air", "132442", 0, 2.34, -1.23, 0.127, 0.20, 0.20, true)
	unit("Needle", c, 0, 2.37, -1.23, 0.136, 0.082, 0.02)
	unit("Rotor", g, 0, 2.31, -0.914, 0.054, 0.19, 0.05)
	for i = 0, 15 do
		local t = i * math.pi / 8
		unit(
			"Ring",
			"38FFFF",
			0.15 * math.cos(t),
			2 + 0.15 * math.sin(t),
			-1.674,
			0.036,
			0.067,
			0.029,
			false,
			rot(0, 0, t)
		).Material =
			Enum.Material.Neon
	end
	for _, a in { -1, 1 } do
		unit("Head", b, 0.151 * a, 3.216, -1.024, 0.18, 0.048, 0.065, false, rot(0, 0, 0.32 * a))
		unit("Head", "67F8FF", 0.41 * a, 3.87, -0.96, 0.18, 0.06, 0.04, true, rot(0, 0, 0.32))
		unit("Air", g, 0.238 * a, 2, -1.04, 0.055, 0.26, 0.26, true)
		for i = 0, 7 do
			local t = i * math.pi / 4
			unit(
				"Rotor",
				g,
				0.067 * a + 0.056 * math.cos(t),
				2.42 + 0.056 * math.sin(t),
				-0.914,
				0.04,
				0.056,
				0.04,
				false,
				rot(0, 0, t)
			)
		end
		local k = if a == 1 then "R" else "L"
		unit("Head", b, 0.14 * a, 3.10, -1.037, 0.093, 0.215, 0.05, true)
		unit("Head", c, 0.36 * a, 3.79, -0.735, 0.71, 0.61, 0.33, true)
		unit("Head", "0B4788", 0.36 * a, 3.81, -0.812, 0.56, 0.46, 0.30, true)
		unit("Head", c, 0.79 * a, 3.01, 0, 0.25, 0.45, 0.47, true)
		unit("Body", b, a * 0.39, 2.04, -0.34, 0.21, 0.79, 0.19, false, rot(0, 0, 0.18 * a))
		unit("Arm" .. k, o, 0.61 * a, 2.13, 0, 0.60, 0.61, 0.6, true)
		unit("Arm" .. k, c, 0.735 * a, 1.96, 0, 0.57, 0.31, 0.55, true, rot(0, 0, 0.7 * a))
		unit("Elbow" .. k, f, 0.88 * a, 1.8, 0, 0.43, 0.63, 0.43, true, rot(0, 0, 0.7 * a))
		unit("Hand" .. k, b, 1.13 * a, 1.48, -0.05, 0.61, 0.76, 0.60, true, rot(0, 0, 0.52 * a))
		unit("Thigh" .. k, o, 0.31 * a, 1.20, 0, 0.65, 0.85, 0.69, true)
		unit("Boot" .. k, c, 0.39 * a, 0.768, 0, 0.66, 0.26, 0.71)
		unit("Boot" .. k, o, 0.4 * a, 0.47, -0.04, 0.64, 0.63, 0.75)
		unit("Boot" .. k, b, 0.43 * a, 0.105, -0.16, 0.79, 0.21, 1.02)
		unit("Boot" .. k, c, 0.43 * a, 0.265, -0.4, 0.65, 0.35, 0.55, true)
		for i = 0, 11 do
			local t = i * math.pi / 6
			unit(
				"Key",
				g,
				a * 0.205 + 0.16 * math.cos(t),
				2.59 + 0.16 * math.sin(t),
				0.94,
				0.126,
				0.103,
				0.148,
				false,
				rot(0, 0, t)
			)
		end
	end
end
return P
