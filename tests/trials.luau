local C = require("../src/shared/Catalog")
local S = require("../src/server/Match")
local G = require("../src/shared/Geo")
local rounds = tonumber(...) or 1
for sample = 1, rounds do
	for _, id in C.modeOrder do
		local s = S.new(id, nil, 1301 * sample)
		for _, a in s.actors do
			assert(G.inside(s.map, a.x, a.z, C.radius - 0.001), id .. " spawn " .. a.i)
		end
		local frames = 0
		while not s.finished and frames < 10000 do
			s:step(C.tick)
			frames += 1
			if frames % 2 == 0 then
				table.clear(s.fx)
			end
			if frames % 6 == 0 then
				for _, a in s.actors do
					assert(a.hp >= 0 and a.hp <= a.max and a.x == a.x and a.z == a.z)
					assert(
						G.inside(s.map, a.x, a.z, C.radius - 0.02),
						id .. " stuck in geometry at " .. a.x .. " " .. a.z
					)
				end
			end
		end
		assert(s.finished, id)
		local kills, dam, work = 0, 0, 0
		for _, a in s.actors do
			kills += a.kills
			dam += a.damage
			work += a.obj
		end
		print(
			string.format(
				"%2d %-8s %5.1fs   %5.1f - %5.1f    K%02d    D%05d    O%3d   winner %d   %s",
				sample,
				id,
				s.t,
				s.scores[1],
				s.scores[2],
				kills,
				dam,
				work,
				s.winner,
				s.reason
			)
		)
	end
end
