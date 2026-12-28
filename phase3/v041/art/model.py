import bpy as b,bmesh, os,math,sys
from math import pi,tau,sin,cos,sqrt,copysign,radians,atan2
from mathutils import Vector as V, Matrix as Mat,Euler
b.ops.wm.read_factory_settings(use_empty=True)
S=b.context.scene
S.name='Windy | Courier Atelier'
S.view_settings.view_transform='AgX'
S.view_settings.look='AgX - Medium High Contrast'
S.render.engine='CYCLES'
S.cycles.use_denoising=False
S.cycles.samples=6
S.cycles.max_bounces=4
S.cycles.sample_clamp_indirect=3.0
S.cycles.use_light_tree=False
S.cycles.diffuse_bounces=2
S.render.resolution_percentage=100
S.render.image_settings.file_format='PNG'
S.render.film_transparent=False
S.render.image_settings.color_mode='RGB'
S.world=b.data.worlds.new('Softbox | Skylight')
S.world.color=(.48,.43,.41)
S.unit_settings.system='NONE'
b.context.preferences.filepaths.save_version=0
U=4.30/762
def collection(name,parent=None):
 obj=b.data.collections.new(name);(parent or S.collection).children.link(obj);return obj
main=collection('WINDY   |   Courier 01')
studio=collection('STUDIO   |   cameras + lights')
section=None
refs=[]
def group(name,loc=(0,0,0),parent=None):
 global section,pivot
 section=collection(name,main)
 pivot=b.data.objects.new(name.split('  ')[-1]+' • pivot',None);section.objects.link(pivot);pivot.empty_display_type='PLAIN_AXES';pivot.empty_display_size=.115
 pivot.location=V(loc)*U
 if parent:
  pivot.parent=parent;pivot.location-=parent.matrix_world.translation
 b.context.view_layer.update()
 return pivot
root=group('00  ROOT')
def rgb(h):
 return tuple((((k/255+.055)/1.055)**2.4 if k>10 else k/255/12.92) for k in bytes.fromhex(h))+(1,)
maps={}
def material(name,c,r=.6,metal=0,tex=None,size=130,amount=.18,dist=.35):
 m=b.data.materials.new(name);m.use_nodes=True;m.diffuse_color=rgb(c);m.roughness=r;m.metallic=metal
 nt=m.node_tree;ns=nt.nodes;link=nt.links.new
 p=ns.get('Principled BSDF');p.inputs['Base Color'].default_value=rgb(c);p.inputs['Roughness'].default_value=r;p.inputs['Metallic'].default_value=metal
 p.inputs['Specular IOR Level'].default_value=.32 if metal<.25 else .5
 if tex:
  if tex not in maps:
   img=b.data.images.load(os.path.abspath(tex+'.png'));img.colorspace_settings.name='Non-Color';img.pack();img.filepath='//textures/'+tex+'.png';maps[tex]=img
  def node(typ,x,y):
   n=ns.new('ShaderNode'+typ);n.location=x,y;return n
  co=node('TexCoord',-1200,240)
  sc=node('VectorMath',-1000,240);sc.operation='SCALE';sc.inputs['Scale'].default_value=1/(size*U);link(co.outputs['Object'],sc.inputs[0])
  t=node('TexImage',-800,240);t.image=maps[tex];t.projection='BOX';t.projection_blend=.24;link(sc.outputs[0],t.inputs[0]);t.label=tex+'  •  seamless grain'
  bump=node('Bump',-260,-130);bump.inputs['Strength'].default_value=amount;bump.inputs['Distance'].default_value=dist*U;link(t.outputs[0],bump.inputs['Height']);link(bump.outputs[0],p.inputs['Normal'])
  mul=node('MixRGB',-270,220);mul.blend_type='MULTIPLY';mul.inputs[0].default_value=.24;mul.inputs[1].default_value=rgb(c);link(t.outputs[0],mul.inputs[2]);link(mul.outputs[0],p.inputs['Base Color'])
  rng=node('MapRange',-510,10);rng.inputs[3].default_value=r-.14;rng.inputs[4].default_value=r+.14;link(t.outputs[0],rng.inputs[0]);link(rng.outputs[0],p.inputs['Roughness'])
 return m
orange=material('01  Mandarin  /  brushed pilot leather','FF7722',.52,0,'Suede',154,.24,.46)
suit=material('02  Clementine  /  twill','FF761A',.65,0,'Twill',145,.23,.45)
ivory=material('03  Oat milk  /  rib knit','FFE6CB',.78,0,'RibKnit',117,.29,.52)
trim=material('04  Vanilla  /  painted trim','FFE3C1',.41,0,'Suede',101,.12,.32)
strap=material('05  Cocoa  /  leather','523932',.56,0,'Hide',135,.27,.5)
boot=material('06  Espresso  /  soles','432E2C',.67,0,'Suede',135,.24)
mitten=material('07  Truffle  /  suede','5F433F',.72,0,'Suede',161,.26,.48)
scarf=material('08  Vermilion  /  wool','D7370D',.78,0,'RibKnit',151,.32,.74)
pack=material('09  Tangerine  /  satchel','EE6A13',.52,0,'Hide',112,.22)
gold=material('10  Brass  /  clockwork','FFA718',.32,.72)
bronze=material('11  Antique brass','B96514',.35,.63)
face=material('12  Peach  /  soft vinyl','FFAE68',.64)
ink=material('13  Coffee  /  inlay','20100D',.52)
mouth=material('14  Cherry  /  inner','571619',.67)
tongue=material('15  Coral  /  smile','FF5142',.55)
glass=material('16  Cloud  /  smoked enamel','5B6880',.44,.20)
glass.node_tree.nodes['Principled BSDF'].inputs['Coat Weight'].default_value=.055
seam=material('17  Burnt orange  /  stitching','C7490C',.69)
soletrim=material('18  Meringue  /  piping','FFCB8C',.52)
def mesh(name,pts,faces,mat,origin=None,sub=0,bevel=0,sm=True):
 # Broad helmet, high cuffs, heavier boots and cartoon mitts.
 if section.name[:2] in ('01','02','03'):
  pts=[(x*1.158,y*1.09,443+(z-450)*1.025) for x,y,z in pts]
 if section.name[:2] in ('08','10','09','06'):
  f={'08':1.14,'10':1.16,'09':1.06,'06':1.045}[section.name[:2]]
  s=-1 if section.name.endswith('R') else 1
  center={'08':181,'10':32,'09':35,'06':91}[section.name[:2]]
  pts=[(x*f+s*center*(1-f),y*f,z if section.name[:2]!='08' else 271+1.11*(z-271)) for x,y,z in pts]
 org=V(origin) if origin is not None else sum([V(p) for p in pts],V())/len(pts)
 me=b.data.meshes.new(name);me.from_pydata([(V(p)-org)*U for p in pts],[],faces);me.update()
 bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);bm.to_mesh(me);bm.free()
 o=b.data.objects.new(name,me);section.objects.link(o);o.parent=pivot;o.location=org*U-pivot.matrix_world.translation
 o.data.materials.append(mat);refs.append(o)
 for f in me.polygons:f.use_smooth=sm
 if bevel:bev(o,bevel)
 if sub:
  mod=o.modifiers.new('Soft form','SUBSURF');mod.levels=1;mod.render_levels=sub
 return o
def bev(o,k,segments=4):
 m=o.modifiers.new('Rolled edges','BEVEL');m.width=k*U;m.segments=segments;m.limit_method='ANGLE';m.angle_limit=.50;m.harden_normals=True
 n=o.modifiers.new('Weighted highlights','WEIGHTED_NORMAL');n.keep_sharp=True
def sp(x,q):return copysign(abs(x)**q,x)
def rot(a=(0,0,0)):return Euler([radians(k) for k in a],'XYZ').to_matrix()
def axes(axis):return V((0,0,1)).rotation_difference(V(axis).normalized()).to_matrix()
def grid(name,rows,mat,sub=1,closed=False,caps=True,org=None,bevel=0):
 n=len(rows[0]);k=len(rows);pts=sum(rows,[]);faces=[]
 for i in range(k if closed else k-1):
  for j in range(n):
   u,v=i*n,((i+1)%k)*n;l=(j+1)%n
   faces.append((u+j,u+l,v+l,v+j))
 if caps and not closed:faces+=[tuple(range(n-1,-1,-1)),tuple(range((k-1)*n,k*n))]
 return mesh(name,pts,faces,mat,org,sub,bevel)
def box(name,c,d,bevel,mat,R=None):
 R=R or Mat.Identity(3);a,b1,h=[k*.5 for k in d]
 pts=[V(c)+R@V((x,y,z)) for z in [-h,h] for x,y in [(-a,-b1),(a,-b1),(a,b1),(-a,b1)]]
 return mesh(name,pts,[(0,3,2,1),(4,5,6,7)]+[(j,(j+1)%4,4+(j+1)%4,4+j)for j in range(4)],mat,c,bevel=bevel)
def loft(name,c,rings,mat,e=1,R=None,n=32,sub=1,warp=None):
 R=R or Mat.Identity(3);rows=[]
 for ring in rings:
  z,rx,ry,*extra=ring;cx,cy=(extra+[0,0])[:2];row=[]
  for i in range(n):
   t=tau*i/n;x=rx*sp(sin(t),e)+cx;y=-ry*sp(cos(t),e)+cy
   row.append(V(c)+R@V(warp(x,y,z,t) if warp else (x,y,z)))
  rows.append(row)
 return grid(name,rows,mat,sub,org=c)
def oval(name,c,r,mat,e=1,ez=None,R=None,n=32,k=18):
 rings=[]
 for i in range(k+1):
  a=pi*((i+.025)/(k+.05)-.5);s=sp(cos(a),ez or e);rings.append((r[2]*sp(sin(a),ez or e),r[0]*s,r[1]*s))
 return loft(name,c,rings,mat,e,R,n)
def barrel(name,c,r,h,b,mat,R=None,e=1,n=32,warp=None):
 rx,ry=r if type(r) in (list,tuple) else (r,r);rings=[]
 for sign in [-1,1]:
  for angle in ([90,64,32,0] if sign<0 else [0,32,64,90]):
   a=radians(angle);f=b*(1-cos(a));rings.append((sign*(h/2-b+b*sin(a)),rx-f,ry-f))
 return loft(name,c,rings,mat,e,R,n,1,warp)
def rod(name,A,B,r,edge,m,e=1):
 a,d=V(A),V(B);return barrel(name,(a+d)/2,r,(d-a).length,edge,m,axes(d-a),e)
def pipe(name,points,r,mat,loop=False,n=10,sub=1):
 rows=[];points=list(map(V,points));prev=None
 for i,p in enumerate(points):
  tang=(points[(i+1)%len(points) if loop else min(i+1,len(points)-1)]-points[i-1 if loop else max(0,i-1)]).normalized()
  side=tang.cross(prev or V((0,0,1)))
  if side.length<.001:side=tang.cross(V((0,1,0)))
  side.normalize();up=side.cross(tang).normalized();prev=up
  rows.append([p+(side*cos(tau*j/n)+up*sin(tau*j/n))*r for j in range(n)])
 return grid(name,rows,mat,sub,loop)
def ribbon(name,points,mat):
 rows=[]
 for x,y,z,w,h,angle in points:
  R=rot((0,angle,0));rows.append([V((x,y,z))+R@V((w*sp(cos(j*tau/20),.38),h*sp(sin(j*tau/20),.38),0)) for j in range(20)])
 return grid(name,rows,mat,2)
cyan=material("18 Sky flash","28EDFF")
head=group('01  Head',(0,0,449),root)
# face and warm shadow of the leather lining
oval('Hood • inside',(0,-17.7,544),(108,111,95),boot,.56,.62)
oval('Face • cushion',(0,-42,547),(93,88,99),face,.60,.55,n=48,k=24)
for s in (-1,1):
 oval('Eye '+str(s),(26*s,-130,551),(9,4.5,19.8),ink,.8,.62,n=20)
 oval('Glint '+str(s),(s*26+2,-134,558),(2.6,1.1,3.4),ivory,.96,n=12,k=9)
 box('Brow '+str(s),(s*30,-131,574),(41,7,10),3,ink,rot((0,-s*21,s*3)))
# smile, projected on the face and layered
def fy(x,z):return -42-88*max(.005,((1-abs((z-547)/99)**(2/.55))**(.55/.60)-abs(x/93)**(2/.60)))**(.60/2)
def patch(name,outline,offset,m):
 outline=[(x*1.32,501+(z-500)*1.22+x*.25)for x,z in outline]
 cx=sum(x for x,z in outline)/len(outline);cz=sum(z for x,z in outline)/len(outline)
 rows=[]
 for f in [.008,.3,.58,.88,.99,1]:
  row=[]
  for x,z in outline:
   u=cx+(x-cx)*f;v=cz+(z-cz)*f;row.append((u,fy(u,v)-offset,v))
  rows.append(row)
 # closed back inset
 for d in [.9,1.6]:
  rows.append([(x,y+d,z) for x,y,z in rows[-1]] if d<1 else [(x,y+d,z) for x,y,z in rows[-1]])
 return grid(name,rows,m,2)
patch('Smile • contour',[(-23,514),(-19,514),(0,512),(19,514),(23,514),(23,507),(20,496),(13,488),(4,484),(-4,484),(-13,488),(-20,496),(-23,507)],1.6,ink)
patch('Smile • inside',[(-21,511),(0,510),(21,511),(20,499),(12,490),(0,485),(-12,490),(-20,499)],2.05,mouth)
patch('Smile • tongue',[(-17,495),(-13,500),(-5,502),(5,502),(13,500),(17,495),(10,488),(0,485),(-10,488)],2.55,tongue)
# curved pilot shell. Front aperture cut into the ring profile
helmet=group('02  Pilot cap',(0,0,591),head)
def phase(t):return abs((t+pi)%tau-pi)
def interp(t,knots):
 for (x,y),(x2,y2) in zip(knots,knots[1:]):
  if t<=x2:return y+(y2-y)*(t-x)/(x2-x)
 return knots[-1][1]
def edge(t):
 return interp(math.degrees(phase(t)),[(0,601),(9,600),(21,594),(31,586),(37,577),(40,568),(42,552),(44,492),(47,486),(51,484),(65,484),(87,490),(115,493),(145,498),(180,498)])
def shell(t,f):
 a=f*math.acos((edge(t)-589)/151)
 k=sin(a)**.94
 if a>pi/2:k=1-(1-k)*.52
 return V((151*k*sin(t),-147*k*cos(t)+3,589+151*cos(a)))
angles=[radians(i) for i in sorted(set(list(range(0,360,5))+[s*x%360 for s in [-1,1] for x in [36,38,39,41,42,43,44,46,48,52]]))]
rows=[[shell(t,f) for t in angles] for f in [.004,.06,.14,.22,.31,.4,.48,.55,.64,.72,.8,.88,.94,.984,1]]
for k,z in [(.985,-6),(.92,-7),(.85,5),(.78,18)]:
 rows.append([(v.x*k,v.y*k,v.z+z)for v in [shell(t,1)for t in angles]])
rows.append([(94*sin(t),-94*cos(t),639) for t in angles])
grid('Aviator • sculpted crown',rows,orange,2,org=(0,0,590))
# face-opening trim along dome lower boundary
path=[shell(t,1)+V((-sin(t)*8,cos(t)*8,-2)) for t in angles]
rows=[]
for i,p in enumerate(path):
 t=angles[i];axis=(path[(i+1)%len(path)]-path[i-1]).normalized()
 radial=V((sin(t),-cos(t),0));lat=axis.cross(radial).normalized();out=lat.cross(axis).normalized()
 rows.append([p+lat*sp(sin(j*tau/16),.8)*19+out*sp(cos(j*tau/16),.78)*18 for j in range(16)])
grid('Shearling • aperture roll',rows,ivory,2,True)
for s in [-1,1]:
 oval('Ear pad '+str(s),(s*137,17,534),(20,38,36),trim,.91,.92)
# stitched crown gores
for t in (0,pi,1.18,-1.18,2.02,-2.02):
 pipe('Crown • panel seam',[shell(t,i/34) for i in range(4,34)],1.28,seam,False,8)
oval('Crown • quilted top',(0,-6,728),(74,75,36),orange,.79,.86,n=40)
pipe('Cap • crown binding',[(72*sin(tau*i/48),-6-73*cos(tau*i/48),727)for i in range(48)],1.8,pack,True)
for s in [-1,1]:
 pipe('Top • seam',[ (s*42,-6+65*sp(sin(radians(i)),.85),728+32*sp(cos(radians(i)),.89))for i in range(-95,96,10)],1.25,seam)
# pitched strap and chunky goggles
gogs=group('03  Goggles',(0,0,593),head)
def band(t):
 return interp(math.degrees(phase(t)),[(0,677),(25,665),(42,640),(59,615),(83,596),(115,587),(150,584),(180,584)])
def strappt(t,d,z):
 h=band(t)+z;k=sqrt(1-((h-589)/151)**2)**.94 if h>589 else 1
 return V(((151*k+d)*sin(t),3-(147*k+d)*cos(t),h))
rows=[[strappt(t,d,z)for t in angles]for d,z in [(-4,-18),(-3,-24),(5,-24),(10,-21),(11,-16),(11,16),(10,21),(5,24),(-3,24),(-4,18)]]
grid('Goggles • wrap band',rows,strap,2,True)
for s in [-1,1]:
 t=s*1.04
 box('Band • keeper',strappt(t,8,0),(17,14,49),4,pack,rot((0,s*23,s*60)))
 R=rot((-28,s*10,s*21))
 c=V((s*62,-122,662))
 oval('Goggles • mounting pad',c+R@V((0,13,0)),(56,16,49),boot,.77,.76,R,n=36)
 def lensring(name,profile,m):
  rows=[]
  for depth,rx,rz in profile:
   rows.append([c+R@V((rx*sp(cos(j*tau/40),.77),depth,rz*sp(sin(j*tau/40),.77)))for j in range(40)])
  return grid(name,rows,m,2,True,org=c)
 lensring('Goggles • gasket',[(9,54,49),(10,60,55),(7,64,57),(-5,64,57),(-9,60,53),(-9,47,42),(9,46,41)],boot)
 lensring('Goggles • cream bezel',[(1,54,49),(0,62,55),(-6,63,56),(-22,63,56),(-28,59,52),(-29,48,41),(-27,45,38),(-15,44,37),(-1,44,37)],trim)
 oval('Goggles • skyglass',c+R@V((0,-13,0)),(48,10,41),glass,.78,.79,R,n=40)
 oval('Lens sparkle',c+R@V((-13,-22,11)),(18,2.8,6),cyan,.88,.9,R@rot((0,-20,0)),n=20,k=10)
box('Goggles • bridge',(0,-145,684),(47,28,30),10,trim,rot((-20,0,0)))
# Body and gear
torso=group('04  Coveralls',(0,0,287),root)
loft('Courier jacket',(0,0,0),[(253,79,50),(265,106,69),(278,111,77),(309,109,74),(368,92,69),(404,99,66),(425,82,54),(435,31,39)],suit,.76,n=40,sub=2)
ribbon('Jacket • knitted placket',[(0,-71,289,36,8,0),(0,-72,304,36,7,0),(0,-68,356,33,7,0),(0,-63,416,33,7,0)],ivory)
barrel('Jacket • hem',(0,0,295),(110,76),16,5,trim,e=.72)
oval('Trouser • yoke',(0,0,242),(96,67,47),suit,.76,.74)
pipe('Fly • edge',[(0,-67,254),(0,-68.4,230),(0,-60,209),(0,-45,200),(0,-36,196)],1.6,seam)
barrel('Belt • padded leather',(0,0,274),(116,83),39,6,strap,e=.68,n=44)
box('Belt • ivory clasp',(0,-86,275),(61,24,58),11,trim)
box('Belt • centre',(0,-99,275),(27,6,27),2.8,pack)
for s in (-1,1):
 box('Belt • loop',(s*100,-48,274),(16,23,40),5,strap,rot((0,0,35*s)))
 ribbon('Harness • shoulder webbing',[(s*x,y,z,w,h,s*a) for x,y,z,w,h,a in [(100,-42,293,14,10,-30),(98,-57,302,20,10,-39),(65,-72,332,20,12,-26),(54,-73,373,19,11,-10),(57,-66,415,19,11,2),(59,-35,436,19,15,0),(59,42,430,20,16,0),(63,79,403,23,12,0),(72,85,355,24,11,0)]],strap)
# tucked scarf, two sweeping vermilion folds
sc=group('05  Scarf',(0,0,433),torso)
def wrap(x,y,z,t):
 return (x,y, z-23*max(0,cos(t))**4+5*sin(t)+3*sin(2*t))
barrel('Scarf • draped fold',(0,-5,437),(111,105),52,23,scarf,e=.94,n=52,warp=wrap)
barrel('Scarf • top fold',(0,-4,452),(106,108),48,20,scarf,n=52,warp=lambda x,y,z,t:(x,y,z-12*max(0,cos(t))**3-4*sin(t*2)))
for s in [-1,1]:
 suffix=' R' if s==-1 else ' L'
 arm=group('06  Sleeve'+suffix,(s*94,0,390),torso)
 A=V((s*95,0,390));D=V((s*.651,-.04,-.76)).normalized()
 R=axes(D)
 def at(f):return A+f*D
 oval('Sleeve • cap',at(9),(51,51,57),suit,.95,.84,R)
 barrel('Sleeve • turnback',at(55),53,36,10,ivory,R)
 fore=group('07  Forearm'+suffix,at(69),arm)
 barrel('Forearm',at(93),39.8,86,15,face,R)
 hand=group('08  Glove'+suffix,at(131),fore)
 barrel('Glove • gauntlet',at(134),48,42,10,mitten,R)
 oval('Glove • mitten',at(175)+V((-s*5,0,-1)),(37,47,50),mitten,.88,.88,rot((0,-s*21,0)))
 oval('Glove • thumb',at(171)+V((-s*31,-33,-1)),(18,21,29),mitten,.94,.88,rot((0,-s*16,0)))
 thigh=group('09  Leg'+suffix,(s*50,0,240),root)
 R=rot((0,-s*9,0))
 barrel('Trouser • thigh',(s*54,1,211),(55.5,61),86,13,suit,R,e=.83)
 rod('Trouser • fold',(s*61,0,194),(s*66,0,145),54,10,orange)
 leg=group('10  Boot'+suffix,(s*65,0,150),thigh)
 R=rot((0,-s*4,0))
 barrel('Boot • fleece fold',(s*67,0,133),(60,63),49,10,ivory,R,e=.80)
 loft('Boot • upper',(s*78,0,0),[(22,54,67,0,-15),(39,55,69,0,-15),(56,54,68,0,-14),(76,52,62,0,-3),(103,50,58,0,1),(130,50,57,0,1)],orange,.74,R,n=36)
 barrel('Boot • rubber sole',(s*78,-28,18),(64,87),36,9,boot,e=.60,n=44)
 barrel('Boot • welt',(s*78,-28,42),(62,86),16,6,trim,e=.62,n=44)
 loft('Boot • toe cap',(s*78,-69,0),[(36,58,45),(44,59,46),(53,56,45),(72,48,37),(81,32,25),(83,4,5)],trim,.77,n=36,sub=2)
 for j in (-1,0,1):
  for d in (-1,1):
   box('Sole tread',(s*78+j*32,-28+d*(86-3*abs(j)),9),(6,6,17),2,ink)
bag=group('11  Parcel pouch',(-89,-39,281),torso)
pipe('Pouch • keeper',[(-33,-84,277),(-43,-91,276),(-54,-93,253),(-63,-96,223),(-89,-90,218)],11,strap)
C=V((-110,-72,207));R=rot((-5,8,-24))
def localBox(name,offset,d,bv,m):
 return box(name,C+R@V(offset),d,bv,m,R)
localBox('Pouch • back',(0,6,0),(99,54,106),16,strap)
localBox('Pouch • rounded case',(0,-8,0),(98,50,105),15,pack)
localBox('Pouch • face',(0,-29,-4),(89,20,89),9,orange)
def logo(pos):
 x,z=pos;return C+R@V((x,-39.8,z-5))
v=[(0,23),(20,12),(20,-11),(0,-23),(-20,-11),(-20,12)]
for a,c in list(zip(v,v[1:]+v[:1]))+[((0,0),v[i]) for i in [1,3,5]]:
 x,z=a;x2,z2=c;d=sqrt((x-x2)**2+(z-z2)**2)
 box('Parcel • inlay',(logo(a)+logo(c))/2,(d+2,2.4,4.8),.9,trim,R@rot((0,-math.degrees(atan2(z2-z,x2-x)),0)))
back=group('12  Rucksack',(0,71,354),torso)
box('Pack • backplate',(0,80,335),(171,60,173),26,strap)
box('Pack • body',(0,103,330),(187,96,178),32,pack)
box('Pack • pocket',(0,139,315),(141,36,137),17,orange)
box('Pack • flap',(0,139,366),(152,44,96),20,trim)
box('Pack • leather catch',(0,162,302),(39,21,129),7,strap)
box('Pack • latch',(0,174,282),(39,12,20),4,trim)
for s in (-1,1):
 box('Pack • shoulder fitting',(s*78,93,385),(38,57,54),13,strap)
# single swivel brass key with boolean-cut through holes
key=group('13  Wind-up key',(0,166,408),back)
rod('Key • hub',(0,131,398),(0,169,398),14,5,strap)
barrel('Key • collar',(0,166,399),25,17,5,gold)
barrel('Key • post',(0,166,427),17,60,4,gold)
# outer spanner outline viewed from behind
outline=[]
for s in [1,-1]:
 for i in range(49):
  a=radians(-143+286*i/48)
  outline.append((s*(35+40*cos(a)),459+s*40*sin(a)))
n=len(outline)
keymesh=mesh('Key • butterfly bow',[(x,y,z)for y in [151,181]for x,z in outline], [tuple(range(n)),tuple(range(n,2*n))]+[(j,(j+1)%n,n+(j+1)%n,n+j)for j in range(n)],gold,(0,166,459))
b.context.view_layer.objects.active=keymesh
for s in [-1,1]:
 b.ops.mesh.primitive_cylinder_add(vertices=48,radius=16*U,depth=80*U,location=V((s*35,166,459))*U,rotation=(pi/2,0,0))
 tool=b.context.object;b.context.view_layer.objects.active=keymesh
 m=keymesh.modifiers.new('Through bore','BOOLEAN');m.object=tool;m.operation='DIFFERENCE';m.solver='EXACT'
 b.ops.object.modifier_apply(modifier=m.name)
 b.data.objects.remove(tool,do_unlink=True)
bev(keymesh,6,5)
# Courier air blaster. In source units Z is up, firing toward -Y.
Z=2/U
air=group('14  Air blaster',(0,-198,Z),root)
# lathed shell, concentric rims and intake. Profiles are (depth, radius)
def lathe(name,profile,m,x=0,z=Z):
 return grid(name,[[(x+r*cos(tau*i/40),y,z+r*sin(tau*i/40)) for i in range(40)] for y,r in profile],m,1,True,False)
lathe('AB shell',[(-270,23),(-273,42),(-266,45),(-245,45),(-224,46),(-185,50),(-144,49),(-137,45),(-138,27)],orange)
lathe('AB seam',[(-245,42),(-245,46),(-242,46),(-242,42)],pack)
lathe('AB bell',[(-258,37),(-256,42),(-258,47),(-264,48),(-283,54),(-292,54),(-296,52),(-296,39),(-294,34),(-289,33),(-275,33),(-266,34)],trim)
lathe('AB bore',[(-267,30),(-267,37),(-287,36),(-290,31),(-287,23),(-273,22)],glass)
rod('AB cup',(0,-270,Z),(0,-278,Z),29,3,glass)
lathe('AB rear band',[(-153,32),(-156,48),(-151,51),(-138,51),(-134,47),(-135,33)],ivory)
lathe('AB rear dome',[(-142,24),(-137,45),(-123,43),(-108,38),(-100,32),(-98,22),(-101,20),(-135,20)],trim)
rod('AB vent',(0,-114,Z),(0,-100,Z),23,4,glass)
for a in (0,120,240):
 t=radians(a)
 oval('AB fins',(30*sin(t),-102,Z+30*cos(t)),(14,4,5),orange,.7,.7,rot((0,a,0)))
for s in (-1,1):
 rod('AB medallion',(s*43,-213,Z),(s*51,-213,Z),30,3,gold)
 rod('AB coin',(s*50,-213,Z),(s*52,-213,Z),25,1,pack)
 for h,L,r,up in [(8,4,5,1),(0,15,5,1),(-8,6,5,-1)]:
  pts=[(s*53,-231,Z+h),(s*53,-224,Z+h),(s*53,-214+L,Z+h)]
  for a in range(-90,155,20):
   pts.append((s*53,-213+L+r*cos(radians(a)),Z+h+up*r*(1+sin(radians(a)))))
  pipe('AB wind',pts,2.25,gold,n=8)
box('AB saddle',(0,-185,Z-43),(45,94,16),7,trim)
oval('AB grip',(0,-163,Z-60),(20,27,28),strap,.54,.55,rot((17,0,0)))
oval('AB pad',(0,-241,Z-47),(22,23,12),trim,.65)
oval('AB pad leather',(0,-241,Z-56),(20,19,12),strap,.65)
barrel('AB dial base',(0,-218,Z+47),25,10,4,trim)
rod('AB gauge',(-8,-218,Z+60),(8,-218,Z+60),23,4,gold)
for s in (-1,1):
 rod('AB dial',(6*s,-218,Z+60),(9*s,-218,Z+60),18,1,glass)
 for a in [-55,0,55]:
  t=radians(a)
  oval('AB tick',(9.1*s,-218+13*sin(t),Z+60+13*cos(t)),(1.1,1.1,2.5),trim,.6,.6,rot((-a,0,0)),n=12,k=8)
barrel('AB plate',(0,-162,Z+48),17,10,3,trim)
barrel('AB spindle',(0,-162,Z+59),7,16,2,gold)
spinner=group('15  Brass rotor',(0,-162,Z+60),air)
for s in (-1,1):
 lathe('AB rotor',[(-168,7),(-168,11),(-166,14),(-158,14),(-156,11),(-156,7),(-158,5),(-166,5)],gold,11*s,Z+73)
barrel('AB rotor stem',(0,-162,Z+65),5,14,2,gold)
needle=group('16  Pressure needle',(0,-218,Z+60),air)
for s in (-1,1):
 rod('AB pin',(s*9,-218,Z+60),(s*11,-218,Z+60),4,0.8,trim)
 rod('AB pointer',(s*10,-218,Z+60),(s*10,-211,Z+70),1.5,.6,trim)
ring=group('17  Muzzle light',(0,-291,Z),air)
lathe('AB glow',[(-287,23),(-287,29),(-291,29),(-292,25),(-291,23)],cyan)

# Studio
def point(obj,aim):obj.rotation_euler=(V(aim)-obj.location).to_track_quat('-Z','Y').to_euler()
def camera(name,angle,z=0,span=890):
 dat=b.data.cameras.new(name);dat.type='ORTHO';dat.ortho_scale=span*U;dat.clip_end=250
 o=b.data.objects.new(name,dat);studio.objects.link(o)
 o.location=(14*sin(radians(angle)),-14*cos(radians(angle)),2.16+z);point(o,(0,0,2.16));return o
front=camera('01 • Front',0);side=camera('02 • Right',90);rear=camera('03 • Back',180);hero=camera('04 • Windy',-26,2.14,898);quarter=camera('05 • Pack',144,2,898)
def light(name,c,power,w,tint):
 dat=b.data.lights.new(name,'AREA');dat.energy=power;dat.shape='DISK';dat.size=w;dat.color=tint
 o=b.data.objects.new(name,dat);studio.objects.link(o);o.location=c;point(o,(0,0,2))
light('01 • Key',(-4,-5,7.7),575,5,(1,.86,.75))
light('02 • Fill',(4,-4,4.8),295,4,(.76,.86,1))
light('03 • Rim',(2,3,7.4),645,4,(1,.86,.71))
light('04 • Rear',(-3,5,4),310,4,(1,.97,.95))
b.ops.mesh.primitive_plane_add(size=400,location=(0,0,-.003));floor=b.context.object;floor.name='Cyclorama • warm stone';floor.data.materials.append(material('Studio • shell','DED8D2',.86))
studio.objects.link(floor);S.collection.objects.unlink(floor)
# Seamless studio backdrop, visible from any camera.
S.world.use_nodes=True
nt=S.world.node_tree
sky=nt.nodes['Background']
sky.inputs['Color'].default_value=(.51,.46,.44,1)
paper=nt.nodes.new("ShaderNodeBackground")
paper.inputs[0].default_value=(1.16,1.09,1.03,1)
lightpath=nt.nodes.new("ShaderNodeLightPath");lightpath.location=(-640,470)
paper.location=(-320,-170);sky.location=(-320,90)
mix=nt.nodes.new("ShaderNodeMixShader");mix.location=(10,100)
nt.nodes['World Output'].location=(240,100)
for a,d in [(lightpath.outputs[0],mix.inputs[0]),(sky.outputs[0],mix.inputs[1]),(paper.outputs[0],mix.inputs[2]),(mix.outputs[0],nt.nodes['World Output'].inputs[0])]:nt.links.new(a,d)
def shot(i):
 S.camera=[front,side,rear,hero,quarter][i]
# Camera-only ground with a short contact shadow for the product views.
nt=floor.active_material.node_tree
base=nt.nodes['Principled BSDF'];base.location=(-340,-190)
ao=nt.nodes.new('ShaderNodeAmbientOcclusion');ao.inputs['Distance'].default_value=1.08;ao.samples=4;ao.location=(-640,410)
ao.inputs['Color'].default_value=(1.16,1.09,1.03,1)
em=nt.nodes.new('ShaderNodeEmission');em.location=(-320,340)
ray=nt.nodes.new('ShaderNodeLightPath');ray.location=(-640,90)
out=nt.nodes['Material Output'];out.location=(340,100)
blend=nt.nodes.new('ShaderNodeMixShader');blend.location=(50,100)
for a,d in [(ao.outputs[0],em.inputs[0]),(ray.outputs[0],blend.inputs[0]),(base.outputs[0],blend.inputs[1]),(em.outputs[0],blend.inputs[2]),(blend.outputs[0],out.inputs[0])]:nt.links.new(a,d)
S.render.resolution_x=1200;S.render.resolution_y=1400
shot(3)
for ob in studio.objects:ob.hide_set(True)
for ob in main.all_objects:
 if ob.type=='EMPTY':ob.hide_set(True)
b.ops.object.select_all(action='DESELECT');b.context.view_layer.objects.active=None
for screen in b.data.screens:
 for a in screen.areas:
  if a.type=='VIEW_3D':
   v=a.spaces.active;v.overlay.show_overlays=False;v.region_3d.view_location=(0,0,2.16);v.region_3d.view_distance=6.7;v.region_3d.view_perspective='ORTHO';v.region_3d.view_rotation=hero.rotation_euler.to_quaternion();v.shading.color_type='MATERIAL';v.shading.show_cavity=True;v.shading.cavity_type='WORLD'
   if v.shading.type=="SOLID" and v.shading.light=="STUDIO":v.shading.studio_light="paint.sl"
S.cycles.samples=96
S.cycles.adaptive_threshold=.022
S.render.filepath='//Windy_Render.png'
b.ops.wm.save_as_mainfile(filepath=os.path.abspath('WindyV2_Master.blend'),compress=True)
