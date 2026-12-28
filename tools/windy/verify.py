import bpy as b,bmesh,sys,os,json
from mathutils.bvhtree import BVHTree
from mathutils import Vector as V
S=b.context.scene
obs=[o for o in b.data.collections['WINDY   |   Courier 01'].all_objects if o.type=='MESH']
def analyze():
 dg=b.context.evaluated_depsgraph_get()
 stats=dict(meshes=len(obs),materials=len(set(o.active_material for o in obs)),base_polygons=0,viewport_triangles=0,uv=0,non_manifold={},non_manifold_final={},maps={},unpacked_libraries=len(b.data.libraries))
 positions=[];accel={}
 for im in b.data.images:
  if im.source=='FILE':
   stats['maps'][im.name]=[list(im.size),bool(im.packed_file)]
 for ob in obs:
  stats['base_polygons']+=len(ob.data.polygons)
  if ob.data.uv_layers.active:stats['uv']+=1
  ev=ob.evaluated_get(dg);me=ev.data;me.calc_loop_triangles()
  stats['viewport_triangles']+=len(me.loop_triangles)
  for part,key in [(ob.data,'non_manifold'),(me,'non_manifold_final')]:
   bm=bmesh.new();bm.from_mesh(part)
   n=sum(not e.is_manifold for e in bm.edges)
   if n:stats[key][ob.name]=n
   if key.endswith('final'):
    bm.transform(ev.matrix_world)
    accel[ob.name]=BVHTree.FromBMesh(bm,epsilon=.00008)
    positions.extend([v.co.z for v in bm.verts])
   bm.free()
 stats['height']=max(positions)-min(positions)
 adj={k:set() for k in accel}
 for i,(k,a) in enumerate(accel.items()):
  for n,y in list(accel.items())[:i]:
   if a.overlap(y):
    adj[k].add(n);adj[n].add(k)
 remaining=set(adj);stats['components']=[]
 while remaining:
  part=set();queue=[remaining.pop()]
  while queue:
   n=queue.pop()
   if n in part:continue
   part.add(n);queue.extend(adj[n]-part)
  remaining-=part
  stats['components'].append(len(part) if len(part)>20 else sorted(part))
 print('QA',json.dumps(stats,ensure_ascii=False))
 with open('QA.json','w') as f:json.dump(stats,f,ensure_ascii=False,indent=2)
 assert stats['uv']==len(obs) and len(stats['maps'])==4 and all(v[1] for v in stats['maps'].values())
if '--' not in sys.argv or 'qa' in sys.argv:analyze()
if '--' in sys.argv:
 cameras=sorted([o for o in S.objects if o.type=='CAMERA'],key=lambda o:o.name)
 for i in sys.argv[sys.argv.index('--')+1:]:
  if not i.isdigit():continue
  S.camera=cameras[int(i)]
  S.render.resolution_x,S.render.resolution_y,S.cycles.samples=(1248,1440,68) if int(i)>=3 else (816,1096,60)
  S.render.filepath=os.path.abspath('Render_'+i+'.png')
  b.ops.render.render(write_still=True)
