"""Create a reusable Collection asset from the editable studio file."""
import bpy as b, os
s=b.context.scene
studio=b.data.collections['STUDIO   |   cameras + lights']
for o in list(studio.objects):
 b.data.objects.remove(o,do_unlink=True)
b.data.collections.remove(studio)
for t in list(b.data.texts):b.data.texts.remove(t)
s.name='Windy  •  Collection asset'
s.render.engine='BLENDER_WORKBENCH'
s.display.shading.color_type='MATERIAL'
s.world.use_nodes=False
s.world.color=(.25,.25,.25)
c=b.data.collections['WINDY   |   Courier 01']
c.asset_mark()
c.asset_data.description='Windy • Parcel Rush. Courier in A-pose with pivot groups and packed surface maps. Unrigged art master.'
for tag in ('Courier','Windy','Character','Parcel Rush'):c.asset_data.tags.new(tag)
preview=os.path.abspath('Render_0.png')
if os.path.isfile(preview):
 with b.context.temp_override(id=c):
  b.ops.ed.lib_id_load_custom_preview(filepath=preview)
b.data.orphans_purge(do_recursive=True)
b.context.preferences.filepaths.save_version=0
b.ops.wm.save_as_mainfile(filepath=os.path.abspath('Windy_Collection.blend'),compress=True)
