"""Run in Blender on a fresh load of the packed game file."""
import bpy,math
a=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
assert len(a.data.bones)==20
game=a.children[0]
assert len(game.data.vertices)==10978 and len(game.data.polygons)==21384
assert all(len(v.groups)==1 and v.groups[0].weight==1 for v in game.data.vertices)
tex=bpy.data.images['Windy_Atlas.png']
assert tex.packed_file and tuple(tex.size)==(768,768)
assert len(bpy.data.actions)==7
for act in bpy.data.actions:
 a.animation_data.action=act
 scene=bpy.context.scene;max_delta=0
 for t in range(0,11):
  scene.frame_set(round(1+(act.frame_range[1]-1)*t/10))
  g=game.evaluated_get(bpy.context.evaluated_depsgraph_get())
  if t==0:initial=[v.co.copy() for v in g.data.vertices]
  for q in g.data.vertices:
   assert all(math.isfinite(x) for x in q.co)
   max_delta=max(max_delta,(q.co-initial[q.index]).length)
 assert max_delta>.008
 print(act.name,'max motion',round(max_delta,3))
print('Skin and texture checks OK')
