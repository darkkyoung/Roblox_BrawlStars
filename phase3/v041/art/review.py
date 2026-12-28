import bpy as b, json,struct,sys,os,math,numpy as np
from mathutils import Matrix as M,Vector as V
S=b.context.scene
C=b.data.collections['WINDY   |   Courier 01']
for o in list(C.all_objects):b.data.objects.remove(o,do_unlink=True)
b.data.collections.remove(C,do_unlink=True)
b.data.orphans_purge(do_recursive=True)
buf=open('windy.bin','rb').read()
uvsize=768
pixels=np.frombuffer(buf,offset=4,count=768,dtype=np.uint8).reshape((256,3))[np.frombuffer(buf,offset=772,count=768**2,dtype=np.uint8)].reshape((768,768,3))
m=b.data.materials.new('Baked');m.use_nodes=True
im=b.data.images.load(os.path.abspath('Windy_Atlas.png'))
src=np.empty(768**2*4,dtype='f');im.pixels.foreach_get(src)
assert np.max(np.abs(src.reshape((768,768,4))[::-1,:,:3]*255-pixels))<.02
nt=m.node_tree;tex=nt.nodes.new('ShaderNodeTexImage');tex.image=im;tex.location=(-400,230)
bs=nt.nodes['Principled BSDF']
# Shader on baked diffuse bands. A silhouette threshold makes the rim view dependent.
S.view_settings.view_transform='Standard';S.view_settings.look='None'
S.view_settings.exposure=0
S.world.node_tree.nodes.get('Background.001').inputs[0].default_value=(.83,.81,.8,1)
floor=b.data.objects['Cyclorama • warm stone']
for node in floor.active_material.node_tree.nodes:
 if node.type=='AMBIENT_OCCLUSION':node.inputs[0].default_value=(.83,.81,.8,1)
def node(kind,x,y):
 n=nt.nodes.new('ShaderNode'+kind);n.location=(x,y);return n
def link(a,aa,c,cc):nt.links.new(a.outputs[aa],c.inputs[cc])
nt.nodes.remove(bs)
tex.location=(-650,200)
geo=node('NewGeometry',-910,-180)
dot=node('VectorMath',-670,-180);dot.operation='DOT_PRODUCT'
link(geo,'Normal',dot,0);link(geo,'Incoming',dot,1)
mask=node('Math',-420,-165);mask.operation='LESS_THAN';mask.inputs[1].default_value=.148;link(dot,'Value',mask,0)
mix=node('MixRGB',-128,115);mix.inputs[2].default_value=(.036,.009,.007,1)
link(mask,0,mix,0);link(tex,0,mix,1)
emit=node('Emission',100,160);link(mix,0,emit,0)
nt.nodes['Material Output'].location=(360,160);link(emit,0,nt.nodes['Material Output'],0)
p=772+768**2
R=M(((-1,0,0),(0,0,1),(0,1,0)))
objs={}
for row in json.load(open('skeleton.json')):
 key=row[0];nv,nu,nf=struct.unpack_from('<HHH',buf,p);p+=6
 pts=[];norms=[]
 for i in range(nv):
  numbers=struct.unpack_from('<hhhbbb',buf,p);p+=9
  pts.append(R@V(numbers[:3])/12000);norms.append(R@V(numbers[3:]).normalized())
 uv=[]
 for j in range(nu):
  u,v=struct.unpack_from('<HH',buf,p);p+=4
  uv.append((u/65535,1-v/65535))
 f=[];ut=[]
 for i in range(nf):
  z=struct.unpack_from('<HHHHHH',buf,p);p+=12;f.append(z[::2]);ut.extend(uv[j] for j in z[1::2])
 mesh=b.data.meshes.new(key);mesh.from_pydata(pts,[],f);mesh.update()
 for t in mesh.polygons:t.use_smooth=True
 mesh.normals_split_custom_set_from_vertices(norms)
 lay=mesh.uv_layers.new()
 for t,v in zip(lay.data,ut):t.uv=v
 mesh.materials.append(m);o=b.data.objects.new(key,mesh);objs[key]=o;S.collection.objects.link(o)
assert p==len(buf)
frames={}
for line in open('poses.txt'):
 _,name,key,*q=line.split();q=list(map(float,q))
 mx=(R@M((q[3:6],q[6:9],q[9:12])).transposed()@R).to_4x4();mx.translation=R@V(q[:3]);frames.setdefault(name,{})[key]=mx
cams=sorted((o for o in S.objects if o.type=='CAMERA'),key=lambda o:o.name)
def pose(name):
 item=frames[name]
 offset=item['Body'].translation.copy();offset.z=0
 for k,o in objs.items():
  o.matrix_world=M.Translation(-offset)@item[k]
 b.context.view_layer.update()
 low=min((o.matrix_world@v.co).z for k,o in objs.items()for v in o.data.vertices)
 print('GROUND',name,low,flush=True)
for a in frames:pose(a)
S.render.resolution_x=800;S.render.resolution_y=960;S.cycles.samples=10
for s in sys.argv[sys.argv.index('--')+1:]:
 a,i=s.split('_');pose('idle' if a=='weapon' else a);S.camera=cams[int(i)];S.render.filepath=os.path.abspath('probe_'+s+'.png')
 if a=='weapon':
  S.render.resolution_x=S.render.resolution_y=710
  for k,o in objs.items():o.hide_render=k not in ('Air','Rotor','Needle','Ring')
  floor.hide_render=True
  cam=S.camera;cam.data.ortho_scale=1.47
  target=objs['Air'].matrix_world.translation.copy()
  cam.location=target+cam.rotation_euler.to_matrix()@V((0,0,10))
 b.ops.render.render(write_still=True)
