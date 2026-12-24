-- Coordinates on the XZ plane in studs. Every solid visible on the court
-- is shared by the renderer, swept bullets, movement solver and bot planner.
local F = {}
function F.get(id)
	local m = { id = id, w = 54, h = 32, blocks = {}, shrubs = {}, pads = {}, marks = {}, route = {} }
	local function box(x, z, w, h, kind)
		table.insert(m.blocks, { x = x, z = z, w = w, h = h, kind = kind or "wall" })
	end
	local function pair(x, z, w, h, k)
		box(x, z, w, h, k)
		box(-x, -z, w, h, k)
	end
	local function four(x, z, w, h, k)
		pair(x, z, w, h, k)
		pair(x, -z, w, h, k)
	end
	local function flowers(x, z, r)
		table.insert(m.shrubs, { x = x, z = z, r = r })
		table.insert(m.shrubs, { x = -x, z = -z, r = r })
	end
	if id == "relay" then
		box(0, 0, 10, 8, "press")
		pair(24, -18, 10, 6, "garden")
		pair(25, 8, 6, 6, "crate")
		pair(7, -21, 5, 5, "crate")
		pair(36, 19, 6, 6, "crate")
		flowers(32, -23, 4)
		m.docks = { { x = -42, z = 0 }, { x = 42, z = 0 } }
		for i = 1, 6 do
			local t = i * math.pi / 3
			table.insert(m.marks, { x = math.cos(t) * 15, z = math.sin(t) * 9 })
		end
	elseif id == "zone" then
		m.h = 34
		pair(0, -21, 18, 6, "garden")
		pair(8, -16, 5, 6, "garden")
		pair(-34, -16, 6, 5, "crate")
		pair(-35, 21, 7, 4)
		flowers(0, 25, 4)
		flowers(41, -9, 3)
		m.marks = { { x = -18, z = 0 }, { x = 18, z = 0 } }
	elseif id == "ball" then
		m.h = 31
		pair(0, 21, 16, 5, "garden")
		four(34, 16, 7, 3)
		m.goals = { { x = -m.w, z = 0 }, { x = m.w, z = 0 } }
		for _, x in { -23, 23 } do
			for _, z in { -23, 23 } do
				table.insert(m.pads, { x = x, z = z })
			end
		end
	elseif id == "push" then
		m.w = 59
		m.h = 35
		m.route = {
			{ x = -49, z = 12 },
			{ x = -30, z = 12 },
			{ x = -12, z = 0 },
			{ x = 12, z = 0 },
			{ x = 30, z = -12 },
			{
				x = 49,
				z = -12,
			},
		}
		pair(29, 2, 14, 5, "garden")
		pair(9, 16, 11, 5)
		pair(43, 22, 6, 6, "crate")
		pair(-37, -19, 13, 10, "roof")
		flowers(20, 24, 4)
	elseif id == "clash" then
		pair(-15, -9, 15, 4)
		pair(-19, 12, 5, 9)
		pair(35, 18, 6, 6, "crate")
		pair(-34, 1, 4, 8, "garden")
		pair(8, -23, 7, 5, "crate")
		box(0, 0, 6, 6, "garden")
		flowers(-9, 20, 4)
		flowers(25, -17, 4)
	elseif id == "squad" then
		box(0, 0, 13, 9, "hub")
		pair(0, 7, 10, 4, "garden")
		pair(24, 15, 5, 12)
		pair(18, -17, 12, 4)
		pair(40, -15, 5, 5, "crate")
		flowers(36, 17, 4)
		flowers(0, 13, 3.5)
	elseif id == "solo" or id == "duo" then
		m.w = 51
		m.h = 51
		m.island = true
		box(0, 0, 11, 11, id == "solo" and "spool" or "dome")
		if id == "duo" then
			four(18, 18, 12, 4)
			four(28, 9, 5, 7, "garden")
			four(8, 34, 5, 5, "crate")
		else
			pair(17, 13, 11, 4)
			pair(18, -16, 4, 10)
			pair(0, 29, 7, 5, "garden")
			pair(31, -4, 5, 6, "garden")
			pair(30, 20, 6, 6, "crate")
		end
		flowers(-32, 16, 4)
		flowers(13, 33, 4)
		flowers(0, -15, 3)
		for i = 1, 8 do
			local a = math.pi / 4 * i + 0.22
			local r = if i % 2 == 0 then 17 else 31
			table.insert(
				m.marks,
				{ x = r * math.cos(a), z = r * math.sin(a), kind = i % 3 == 0 and "med" or "cell" }
			)
		end
	elseif id == "raid" then
		m.w = 59
		pair(-17, 9, 15, 4)
		pair(-23, 6, 4, 8)
		pair(7, 23, 14, 5, "garden")
		pair(-34, -13, 6, 6, "crate")
		flowers(16, -20, 4)
		m.docks = { { x = -48, z = 0 }, { x = 48, z = 0 } }
	elseif id == "beacon" then
		m.w = 56
		m.h = 36
		pair(30, 19, 11, 6, "garden")
		pair(0, 22, 8, 4)
		pair(-36, 4, 5, 6, "crate")
		flowers(38, 22, 4)
		m.route = {
			{ x = -20, z = -13 },
			{ x = 0, z = 1 },
			{ x = 20, z = 13 },
			{ x = 19, z = -12 },
			{ x = 0, z = -4 },
			{
				x = -19,
				z = 12,
			},
		}
	elseif id == "flag" then
		m.w = 59
		m.h = 34
		m.docks = { { x = -48, z = 0 }, { x = 48, z = 0 } }
		box(0, 0, 7, 12, "garden")
		pair(6, 5, 7, 4, "garden")
		pair(-29, -7, 5, 12)
		pair(28, -16, 12, 4)
		pair(-5, 22, 13, 5, "garden")
		flowers(33, 7, 4)
		flowers(-15, 14, 4)
	elseif id == "boss" then
		m.w = 48
		m.h = 34
		pair(-38, -24, 6, 6, "crate")
		pair(37, -26, 8, 6, "crate")
		pair(-41, 6, 5, 9)
		flowers(-31, -26, 3)
	else
		error("Unknown map " .. tostring(id))
	end
	return m
end

function F.spawn(m, i, team)
	if m.island then
		local a = (
			m.id == "duo" and (team - 1) * math.pi / 2 + math.pi * 0.25 + (i % 2 == 1 and -0.12 or 0.12)
			or (i - 1) * math.pi / 4
		) + math.pi * 0.5
		return math.cos(a) * 40, math.sin(a) * 40
	end
	if m.id == "boss" then
		return (i - 2) * 14, 24
	end
	local side = team == 1 and -1 or 1
	local offset = (i - 1) % 3 - 1
	return side * (m.w - 7), -side * offset * 11
end
return F
