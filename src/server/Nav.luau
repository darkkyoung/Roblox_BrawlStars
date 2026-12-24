-- Visibility graph, built once per map. Only start/target visibility varies by bot.
local G = if script then require(game.ReplicatedStorage.Rush.Geo) else require("../shared/Geo")
local N = {}
local cache = {}
function N.get(m)
	if cache[m.id] then
		return cache[m.id]
	end
	local nodes = {}
	for _, b in m.blocks do
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local x, z = b.x + sx * (b.w / 2 + 2.12), b.z + sz * (b.h / 2 + 2.12)
				if G.inside(m, x, z, 1.95) then
					table.insert(nodes, { x = x, z = z, cost = {}, next = {} })
				end
			end
		end
	end
	for i, a in nodes do
		for j, b in nodes do
			a.cost[j] = G.clear(m, a, b, 1.75) and G.dist(a, b) or math.huge
			a.next[j] = j
		end
	end
	for k, knot in nodes do
		for _, a in nodes do
			for j in nodes do
				local d = a.cost[k] + knot.cost[j]
				if d < a.cost[j] then
					a.cost[j], a.next[j] = d, a.next[k]
				end
			end
		end
	end
	cache[m.id] = nodes
	return nodes
end
function N.point(s, a, b)
	local m = s.map
	if G.clear(m, a, b, 1.58) then
		return b
	end
	local best = math.huge
	local answer = b
	local candidates = {}
	for i, node in s.nodes do
		if G.clear(m, node, b, 1.58) then
			candidates[i] = G.dist(node, b)
		end
	end
	for _, node in s.nodes do
		if G.clear(m, a, node, 1.58) then
			local d = G.dist(node, a)
			for j, tail in candidates do
				local t = d + node.cost[j] + tail
				if t < best then
					best = t
					answer = if d < 0.45 then s.nodes[node.next[j]] else node
				end
			end
		end
	end
	return answer
end
return N
