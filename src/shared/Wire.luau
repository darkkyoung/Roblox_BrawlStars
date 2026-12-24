-- Snapshots use a compact binary layout for moving objects. Immutable identity
-- (name, outfit, role, team) travels once on the reliable "begin" message.
local W = {}
local function pack(n)
	return math.clamp(math.round(n * 100), -32767, 32767)
end
local stride = 32
local codes = { shot = 1, aid = 2, pierce = 3, bolt = 4 }
local kinds = { "shot", "aid", "pierce", "bolt" }
function W.roster(s)
	local roster = {}
	for i, a in s.actors do
		roster[i] =
			{ name = a.name, bot = a.bot, team = a.team, hero = a.hero, paint = a.paint, max = a.max, i = i }
	end
	return roster
end
function W.write(s)
	local actors = buffer.create(#s.actors * stride)
	for i, a in s.actors do
		local j = (i - 1) * stride
		buffer.writei16(actors, j, pack(a.x))
		buffer.writei16(actors, j + 2, pack(a.z))
		buffer.writei16(actors, j + 4, pack(a.vx))
		buffer.writei16(actors, j + 6, pack(a.vz))
		buffer.writei8(actors, j + 8, math.round(a.ax * 120))
		buffer.writei8(actors, j + 9, math.round(a.az * 120))
		buffer.writeu8(actors, j + 10, math.ceil(a.hp))
		buffer.writeu8(actors, j + 11, a.ammo)
		buffer.writeu8(actors, j + 12, math.floor(a.energy))
		buffer.writeu8(actors, j + 13, a.carry)
		buffer.writeu8(actors, j + 14, a.bonus)
		buffer.writeu8(actors, j + 15, math.min(255, a.kills))
		buffer.writei16(actors, j + 16, pack(a.respawn))
		buffer.writeu16(actors, j + 18, pack(a.dashCd))
		buffer.writeu16(actors, j + 20, pack(a.reload))
		buffer.writeu8(
			actors,
			j + 22,
			(a.shield > 0 and 1 or 0)
				+ (a.invuln > 0 and 2 or 0)
				+ (a.blink > 0 and 4 or 0)
				+ (a.haste > 0 and 8 or 0)
				+ (a.bot and 16 or 0)
		)
		buffer.writeu8(actors, j + 23, math.min(a.deaths, 255))
		buffer.writeu16(actors, j + 24, math.min(65535, math.round(a.damage)))
		buffer.writeu16(actors, j + 26, math.floor(a.obj))
		buffer.writeu16(actors, j + 28, pack(a.delay))
		buffer.writeu16(actors, j + 30, pack(a.slow))
	end
	local shots = buffer.create(#s.shots * 16)
	for i, b in s.shots do
		local j = (i - 1) * 16
		buffer.writeu32(shots, j, b.id)
		buffer.writei16(shots, j + 4, pack(b.x))
		buffer.writei16(shots, j + 6, pack(b.z))
		buffer.writei16(shots, j + 8, pack(b.vx))
		buffer.writei16(shots, j + 10, pack(b.vz))
		buffer.writeu8(shots, j + 12, b.team)
		buffer.writeu8(shots, j + 13, codes[b.kind])
		buffer.writeu8(shots, j + 14, math.round(b.r * 100))
		buffer.writeu8(shots, j + 15, b.owner)
	end
	return {
		actors = actors,
		shots = shots,
		t = s.t,
		freeze = s.freeze,
		clock = math.max(0, s.mode.time - (s.id == "squad" and s.roundTime or s.t)),
		scores = s.scores,
		round = s.round,
		items = s.items,
		blasts = s.blasts,
		ball = s.ball,
		cart = s.cart,
		ring = s.ring,
		flags = s.flags,
		pulse = s.pulse,
		boss = s.boss,
		storm = s.storm,
		remaining = s.remaining,
		fx = s.fx,
	}
end
function W.read(w, roster)
	local ab = w.actors
	w.actors = {}
	for i, player in roster do
		local a = table.clone(player)
		local j = (i - 1) * stride
		a.x, a.z = buffer.readi16(ab, j) / 100, buffer.readi16(ab, j + 2) / 100
		a.vx, a.vz = buffer.readi16(ab, j + 4) / 100, buffer.readi16(ab, j + 6) / 100
		a.ax, a.az = buffer.readi8(ab, j + 8) / 120, buffer.readi8(ab, j + 9) / 120
		a.hp = buffer.readu8(ab, j + 10)
		a.ammo = buffer.readu8(ab, j + 11)
		a.energy = buffer.readu8(ab, j + 12)
		a.carry = buffer.readu8(ab, j + 13)
		a.bonus = buffer.readu8(ab, j + 14)
		a.kills = buffer.readu8(ab, j + 15)
		a.respawn = buffer.readi16(ab, j + 16) / 100
		a.dashCd = buffer.readu16(ab, j + 18) / 100
		a.reload = buffer.readu16(ab, j + 20) / 100
		local mask = buffer.readu8(ab, j + 22)
		a.shield = bit32.btest(mask, 1)
		a.safe = bit32.btest(mask, 2)
		a.flash = bit32.btest(mask, 4)
		a.haste = bit32.btest(mask, 8)
		a.bot = bit32.btest(mask, 16)
		a.deaths = buffer.readu8(ab, j + 23)
		a.damage = buffer.readu16(ab, j + 24)
		a.obj = buffer.readu16(ab, j + 26)
		a.delay = buffer.readu16(ab, j + 28) / 100
		a.slow = buffer.readu16(ab, j + 30) / 100
		w.actors[i] = a
	end
	local sb = w.shots
	w.shots = {}
	for j = 0, buffer.len(sb) - 16, 16 do
		table.insert(w.shots, {
			id = buffer.readu32(sb, j),
			x = buffer.readi16(sb, j + 4) / 100,
			z = buffer.readi16(sb, j + 6) / 100,
			vx = buffer.readi16(sb, j + 8) / 100,
			vz = buffer.readi16(sb, j + 10) / 100,
			team = buffer.readu8(sb, j + 12),
			kind = kinds[buffer.readu8(sb, j + 13)],
			r = buffer.readu8(sb, j + 14) / 100,
			owner = buffer.readu8(sb, j + 15),
		})
	end
	return w
end
return W
