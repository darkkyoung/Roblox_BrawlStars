if unavailable then
	assert(warnings==1 and yardModel.ArtMode=="Parts" and yardModel.G01.Block)
	print("No mesh budget fallback OK")
else
	assert(made==12 and faces==19352 and yardModel.MeshGroups==32 and yardModel.ArtMode=="Blender")
	for _,row in require(client.Yard).grass do
		local parts = yardModel[row.id]:GetChildren()
		assert(#parts==1 and parts[1].ClassName=="MeshPart")
		assert(math.abs(parts[1].Size.X-row.w)<.3 and math.abs(parts[1].Size.Z-row.d)<.3)
	end
	print("Single mesh per patch and baked triangle indices OK",faces)
end
