"""Run in Blender with WindyV2_Master.blend. Retain silhouette and transfer limit normals."""
import bpy as b, math, json, bmesh
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
from mathutils.geometry import barycentric_transform
from math import sin,cos,sqrt
dg=b.context.evaluated_depsgraph_get()
C=b.data.collections['WINDY   |   Courier 01']
names=['Root','Head','Head','Head','Body','Body','Arm','Elbow','Hand','Thigh','Boot','Pouch','Pack','Key','Air','Rotor','Needle','Ring']
budgets={'Glint':52,'Brow':62,'Lens sparkle':95,'Sole tread':18,
 'AB shell':240,'AB seam':88,'AB bell':360,'AB rotor':212,'AB wind':84,'AB glow':254,'AB gauge':156,'AB rear':174,'AB dial':110,'AB tick':20,'AB pointer':28,'AB':98,
 'Hood':510,'Face':1000,'Eye':120,'contour':120,'inside':88,'tongue':94,
 'sculpted crown':1090,'aperture':720,'Ear':186,'panel seam':66,'quilted':300,'binding':96,'Top':54,'wrap band':428,'keeper':48,'mounting':112,'gasket':210,'bezel':366,'skyglass':190,'bridge':64,
 'Courier':278,'knitted':86,'hem':104,'yoke':152,'Fly':30,'padded':186,'clasp':82,'centre':36,'loop':40,'Harness':176,'Scarf':370,
 'Sleeve • cap':192,'turnback':160,'Forearm':158,'gauntlet':156,'mitten':184,'thumb':112,'thigh':186,'Trouser • fold':124,
 'fleece':174,'upper':146,'rubber':186,'welt':144,'toe cap':150,
 'Pouch • back':76,'rounded':124,'Pouch • face':100,'inlay':14,'backplate':84,'Pack • body':198,'pocket':94,'flap':146,'catch':66,'latch':44,'fitting':74,'hub':54,'collar':96,'post':74,'butterfly':680}
U=4.3/762
pivots={'Root':('',(0,0,0)),'Body':('Root',(0,0,249)),'Head':('Body',(0,0,452)),
 'Pouch':('Body',(-84,-62,274)),'Pack':('Body',(0,73,355)),'Key':('Pack',(0,166,459))}
for side,s in [('R',-1),('L',1)]:
 for k,p,x,y,z in [('Arm','Body',95,0,390),('Elbow','Arm',139,-3,338),('Hand','Elbow',179,-5,292),('Thigh','Root',51,0,242),('Boot','Thigh',65,0,149)]:
  pivots[k+side]=(p if p in ('Root','Body') else p+side,(x*s,y,z))
pivots.update({'Air':('Root',(0,-198,2/U)),'Rotor':('Air',(0,-162,2/U+60)),'Needle':('Air',(0,-218,2/U+60)),'Ring':('Air',(0,-291,2/U))})
data={'bones':{k:[p,[x*U for x in pos]] for k,(p,pos) in pivots.items()},'parts':[]}
parts=data['parts']; vtx=[];faces=[]; objects=[];groups={}
def rounded(v):return [round(float(a),7) for a in v]
for c in C.children:
 idx=int(c.name[:2])
 for ob in c.objects:
  if ob.type!='MESH':continue
  name=ob.name;key=names[idx]+(c.name[-1] if 6<=idx<=10 else '')
  if idx==13 and 'butterfly' not in name:key='Pack'
  target=next(v for k,v in budgets.items() if k in name)
  mat=ob.active_material;matid=int(mat.name[:2]);matid=9 if matid==17 else matid
  tex=next((n.image.name.split('.')[0] for n in mat.node_tree.nodes if n.type=='TEX_IMAGE'),None)
  ev=ob.evaluated_get(dg); src=b.data.meshes.new_from_object(ev)
  src.transform(ob.matrix_world);src.calc_loop_triangles()
  coords=[v.co.copy() for v in src.vertices]; norms=[n.vector.copy() for n in src.corner_normals]
  tris=[tuple(t.vertices) for t in src.loop_triangles];loops=[tuple(t.loops) for t in src.loop_triangles]
  high=BVHTree.FromPolygons(coords,tris,all_triangles=True)
  while src.uv_layers:src.uv_layers.remove(src.uv_layers[0])
  tmp=b.data.objects.new('Low',src);b.context.scene.collection.objects.link(tmp)
  dec=tmp.modifiers.new('Budget','DECIMATE');dec.ratio=min(1,target/len(tris));dec.use_collapse_triangulate=True
  b.context.view_layer.update()
  low=b.data.meshes.new_from_object(tmp.evaluated_get(dg))
  b.data.objects.remove(tmp,do_unlink=True)
  bm=bmesh.new();bm.from_mesh(low);bmesh.ops.triangulate(bm,faces=list(bm.faces));bm.to_mesh(low);bm.free()
  low.update()
  points=[v.co.copy() for v in low.vertices]
  if name.startswith("Hood"):
   for q in points:q.y+=.012*max(0,min(1,(-q.y-.47)*6))
   for j,q in enumerate(points):low.vertices[j].co=q
  ns=[]
  for j,q in enumerate(points):
   co,n,i,d=high.find_nearest(q)
   N=barycentric_transform(co,*[coords[j] for j in tris[i]],*[norms[j] for j in loops[i]]).normalized()
   if N.length<.5 or N.dot(low.vertices[j].normal)<.33:N=low.vertices[j].normal.copy()
   ns.append(rounded(N))
  fs=[list(t.vertices)for t in low.polygons]
  offset=len(vtx);faces.extend([[i+offset for i in f] for f in fs]);vtx.extend(points)
  parts.append(dict(name=name,bone=key,mat=matid,rgb=[round(255*(1.055*k**(1/2.4)-.055) if k>.00313 else 255*k*12.92) for k in mat.diffuse_color[:3]],tex=tex,v=list(map(rounded,points)),n=ns,f=fs))
  obj=b.data.objects.new('Retopo',low);b.context.scene.collection.objects.link(obj);objects.append(obj);groups.setdefault(matid,[]).append(obj)
  b.data.meshes.remove(src)
print('Vertices',len(vtx),'Triangles',len(faces),flush=True)
# Keep the UV charts of each fabric in their own rectangle so mip filtering does not spread between fabrics.
for m,objs in groups.items():
 b.ops.object.select_all(action='DESELECT')
 for o in objs:o.select_set(True)
 b.context.view_layer.objects.active=objs[0]
 b.ops.object.mode_set(mode='EDIT');b.ops.mesh.select_all(action='SELECT')
 b.ops.uv.smart_project(angle_limit=math.radians(65),island_margin=.008,correct_aspect=False,scale_to_bounds=True)
 b.ops.object.mode_set(mode='OBJECT')
for ob,d in zip(objects,parts):
 d['uv']=[rounded(t.uv) for t in ob.data.uv_layers.active.data]
print('Baking contact occlusion',flush=True)
tree=BVHTree.FromPolygons(vtx,faces,all_triangles=True)
samples=32
dirs=[V((sqrt(1-z*z)*cos(i*2.39996),sqrt(1-z*z)*sin(i*2.39996),z)) for i in range(samples) for z in [(i+.5)*2/samples-1]]
for part in parts:
 ao=[]
 for q,n in zip(part['v'],part['n']):
  n=V(n);q=V(q)+n*.012
  oc=0.;weight=0.
  for r in dirs:
   w=n.dot(r)
   if w<.06:continue
   d=tree.ray_cast(q,r,.34)[3]
   weight+=w
   if d is not None:oc+=w*(1-d/.34)
  ao.append(round(1-.35*oc/weight,4))
 part['ao']=ao
json.dump(data,open('lite.json','w'),separators=(',',':'))
