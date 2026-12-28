"""Convert compact data into a Blender armature with rigid weights and editable actions.
Run from the Windy studio scene to reuse its lights and cameras."""
import bpy as b,math,json,os,sys
from mathutils import Matrix,Vector
from math import radians
D=json.load(open('baked.json'));C=json.load(open('Clips.json'))
S=b.context.scene
S.render.fps=60;S.name='Windy | Phase 3  •  Combat'
for t in list(b.data.texts):b.data.texts.remove(t)
collection=b.data.collections['WINDY   |   Courier 01']
for o in list(collection.all_objects):b.data.objects.remove(o,do_unlink=True)
b.data.collections.remove(collection,do_unlink=True)
b.data.orphans_purge(do_recursive=True)
rig=b.data.armatures.new('Windy • 16 joints')
arm=b.data.objects.new('Windy • Rig',rig)
S.collection.objects.link(arm);arm.show_in_front=True;arm.data.display_type='STICK'
b.context.view_layer.objects.active=arm
b.ops.object.mode_set(mode='EDIT')
for name,(parent,head) in D['bones'].items():
 bone=rig.edit_bones.new(name);bone.head=head;bone.tail=Vector(head)+Vector((0,.32,0))
 if parent:bone.parent=rig.edit_bones[parent]
b.ops.object.mode_set(mode='OBJECT')
# Every vertex has exactly one unit influence, including the wind-up key and pouch.
verts=[];tris=[];uv=[];ns=[];groups={}
for d in D['parts']:
 i=len(verts);verts.extend(d['v']);ns.extend(d['n']);uv.extend((u,1-v) for u,v in d['uv'])
 tris.extend(tuple(i+j for j in f)for f in d['f'])
 groups.setdefault(d['bone'],[]).extend(range(i,len(verts)))
mesh=b.data.meshes.new('Courier • game topology');mesh.from_pydata(verts,[],tris);mesh.update()
game=b.data.objects.new('Windy • Baked',mesh);S.collection.objects.link(game)
for f in mesh.polygons:f.use_smooth=True
mesh.normals_split_custom_set_from_vertices(ns)
lay=mesh.uv_layers.new(name='WindyAtlas')
for loop,p in zip(lay.data,uv):loop.uv=p
game.parent=arm
for name,indices in groups.items():game.vertex_groups.new(name=name).add(indices,1,'REPLACE')
mod=game.modifiers.new('Windy  /  rigid weights','ARMATURE');mod.object=arm
m=b.data.materials.new('Windy • Baked fabric + AO');m.use_nodes=True
nt=m.node_tree;bs=nt.nodes['Principled BSDF'];bs.inputs['Roughness'].default_value=.65
tex=nt.nodes.new('ShaderNodeTexImage');tex.image=b.data.images.load(os.path.abspath('Windy_Atlas.png'));tex.image.pack();tex.image.filepath='//Windy_Atlas.png';tex.location=(-400,230)
nt.links.new(tex.outputs['Color'],bs.inputs['Base Color']);mesh.materials.append(m)
arm.animation_data_create()
for label,(seconds,tracks) in C.items():
 act=b.data.actions.new('Windy_'+label);act.use_fake_user=True;arm.animation_data.action=act
 for bone in arm.pose.bones:
  bone.rotation_mode='QUATERNION';seq=tracks.get(bone.name,[[0]*6,[0]*6])
  for j,(rx,ry,rz,x,y,z) in enumerate(seq):
   bone.location=(-x,z,y)
   bone.rotation_quaternion=(Matrix.Rotation(radians(-rx),3,'X')@Matrix.Rotation(radians(ry),3,'Z')@Matrix.Rotation(radians(rz),3,'Y')).to_quaternion()
   t=1+seconds*60*j/(len(seq)-1)
   for path in ('location','rotation_quaternion'):bone.keyframe_insert(data_path=path,frame=t,group=bone.name)
 for f in act.fcurves:
  for point in f.keyframe_points:point.interpolation='LINEAR'
def choose(label,t=0):
 arm.animation_data.action=b.data.actions['Windy_'+label];S.frame_end=round(C[label][0]*60)+1;S.frame_set(1+round((S.frame_end-1)*t));b.context.view_layer.update()
choose('Idle')
for screen in b.data.screens:
 for a in screen.areas:
  if a.type=='VIEW_3D':
   v=a.spaces.active;v.overlay.show_overlays=False;v.shading.type='SOLID';v.shading.color_type='TEXTURE';v.shading.show_cavity=False
b.context.preferences.filepaths.save_version=0
S.render.filepath='//Windy_Game.png'
b.ops.wm.save_as_mainfile(filepath=os.path.abspath('Windy_Game.blend'),compress=True)
print('Rig',len(verts),len(mesh.polygons),len(rig.bones),len(b.data.actions),tex.image.packed_file.size,flush=True)
if '--' in sys.argv:
 cams=sorted((o for o in S.objects if o.type=='CAMERA'),key=lambda a:a.name)
 for spec in sys.argv[sys.argv.index('--')+1:]:
  label,t,i=spec.split('_')
  if label=='Rest':rig.pose_position='REST'
  else:rig.pose_position='POSE';choose(label,float(t))
  S.camera=cams[int(i)];S.render.resolution_x=590;S.render.resolution_y=720;S.cycles.samples=20
  S.render.filepath=os.path.abspath(spec+'.png');b.ops.render.render(write_still=True)
