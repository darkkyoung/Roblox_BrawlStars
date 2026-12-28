-- The pack contains indexed atlas pixels, then 19 joint-local meshes. No web requests.
local S = game:GetService("AssetService")
local Geometry = {}
local function decode(folder)
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local map = {}
	for i = 1, #chars do
		map[string.byte(chars, i)] = i - 1
	end
	map[61] = 0
	local chunks = {}
	local count = tonumber(folder:WaitForChild("Count").Value)
	for i = 1, count do
		chunks[i] = folder:WaitForChild(tostring(i)).Value
	end
	local s = table.concat(chunks)
	local out = buffer.create(#s / 4 * 3)
	local j = 0
	for i = 1, #s, 4 do
		local a, b, c, d = string.byte(s, i, i + 3)
		local x = ((map[a] * 64 + map[b]) * 64 + map[c]) * 64 + map[d]
		buffer.writeu8(out, j, bit32.rshift(x, 16))
		buffer.writeu8(out, j + 1, bit32.rshift(x, 8))
		buffer.writeu8(out, j + 2, x)
		j += 3
	end
	return out
end
function Geometry.load(folder, rig)
	local src = decode(folder)
	local offset = 0
	local function u16()
		local n = buffer.readu16(src, offset)
		offset += 2
		return n
	end
	local w, h = u16(), u16()
	assert(w == 768 and h == 768, "Windy atlas")
	local lut = {}
	for i = 0, 255 do
		lut[i] = buffer.readu16(src, offset) + 65536 * buffer.readu8(src, offset + 2) + 4278190080
		offset += 3
	end
	local pixels = buffer.create(w * h * 4)
	for i = 0, w * h - 1 do
		buffer.writeu32(pixels, i * 4, lut[buffer.readu8(src, offset + i)])
	end
	offset += w * h
	local size = Vector2.new(w, h)
	local image = assert(S:CreateEditableImage({ Size = size }), "Windy image budget")
	table.insert(rig.keep, image)
	image:WritePixelsBuffer(Vector2.new(0, 0), size, pixels)
	local texture = Content.fromObject(image)
	for _, row in rig.rows do
		local vc, uc, fc = u16(), u16(), u16()
		local mesh = assert(S:CreateEditableMesh(), "Windy mesh budget")
		table.insert(rig.keep, mesh)
		local v, n, uv = {}, {}, {}
		for j = 0, vc - 1 do
			local x, y, z =
				buffer.readi16(src, offset), buffer.readi16(src, offset + 2), buffer.readi16(src, offset + 4)
			v[j] = mesh:AddVertex(Vector3.new(x / 12000, y / 12000, z / 12000))
			local i, k, l =
				buffer.readi8(src, offset + 6), buffer.readi8(src, offset + 7), buffer.readi8(src, offset + 8)
			local r = math.sqrt(i * i + k * k + l * l)
			n[j] = mesh:AddNormal(Vector3.new(i / r, k / r, l / r))
			offset += 9
		end
		for j = 0, uc - 1 do
			local x, y = u16(), u16()
			uv[j] = mesh:AddUV(Vector2.new(x / 65535, y / 65535))
		end
		for _ = 1, fc do
			local a, i, b, j, c, k = u16(), u16(), u16(), u16(), u16(), u16()
			local f = mesh:AddTriangle(v[a], v[b], v[c])
			mesh:SetFaceNormals(f, { n[a], n[b], n[c] })
			mesh:SetFaceUVs(f, { uv[i], uv[j], uv[k] })
		end
		local part = S:CreateMeshPartAsync(
			Content.fromObject(mesh),
			{ CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise }
		)
		part.Name = row[1]
		part.Parent = rig.model
		part.TextureContent = texture
		part.Color = Color3.fromRGB(255, 255, 255)
		part.Material = Enum.Material.SmoothPlastic
		if row[1] == "Ring" then
			part.Material = Enum.Material.Neon
		end
		rig.nodes[row[1]] = part
	end
	assert(buffer.len(src) - offset <= 2)
end
return Geometry
