"""Rasterize triplanar surface albedo and contact occlusion to the game UVs.
The 16 x 16 color ramp atlas is used by both the rig file and the place."""
import numpy as np, json, base64, struct
from pathlib import Path
from scipy.ndimage import map_coordinates,distance_transform_edt
from PIL import Image
D=json.load(open('lite.json'))
N=768
# Rectangles with independent gutters, in texture pixels. Y increases down the image.
rects={1:(0,0,320,272),2:(320,0,228,272),3:(548,0,220,272),
       4:(0,272,258,224),5:(258,272,258,224),6:(516,272,252,224),
       7:(0,496,160,154),8:(160,496,224,154),9:(384,496,184,154),12:(568,496,200,154),
       10:(0,650,180,118),16:(180,650,172,118),17:(352,650,130,118),
       13:(482,650,114,118),14:(596,650,86,118),15:(682,650,86,118)}
maps={k:np.asarray(Image.open(k+'.png'),float)/255 for k in ['Hide','Suede','RibKnit','Twill']}
periods={1:154,2:145,3:117,4:101,5:135,6:135,7:161,8:151,9:112}
pix=np.zeros((N,N),np.uint8)
colors=[]
for ci,(mat,(x,y,w,h)) in enumerate(rects.items()):
 field=np.full((h,w),-1.)
 for d in D['parts']:
  if d['mat']!=mat:continue
  u=np.array(d['uv']);u[:,1]=1-u[:,1];u=u*([w-14,h-14])+[7,7]
  d['uv']=((u+[x,y])/N).round(7).tolist()
  xyz=np.array(d['v']);normals=np.array(d['n']);ao=np.array(d['ao'])
  for i,tri in enumerate(np.array(d['f'])):
   a,b,c=u[i*3:i*3+3]; p=b-a;q=c-a;det=p[0]*q[1]-p[1]*q[0]
   if abs(det)<1e-9:continue
   lo=np.floor(np.minimum(np.minimum(a,b),c)).astype(int);hi=np.ceil(np.maximum(np.maximum(a,b),c)).astype(int)
   Y,X=np.mgrid[lo[1]:hi[1],lo[0]:hi[0]]
   X0=X+.5-a[0];Y0=Y+.5-a[1]
   f=(X0*q[1]-Y0*q[0])/det;g=(p[0]*Y0-p[1]*X0)/det
   ok=(f>=0)&(g>=0)&(f+g<=1)
   if not ok.any():continue
   weights=np.stack((1-f[ok]-g[ok],f[ok],g[ok]),axis=1)
   P=weights@xyz[tri];T=weights@normals[tri];T/=np.maximum(np.linalg.norm(T,axis=1,keepdims=True),1e-7)
   val=weights@ao[tri]
   if d['tex']:
    mix=T**6;mix/=np.maximum(mix.sum(1,keepdims=True),1e-6)
    uvw=P*512/(periods[mat]*4.30/762)
    grain=sum(mix[:,k]*map_coordinates(maps[d['tex']],uvw[:,[(k+1)%3,(k+2)%3]].T,order=1,mode='grid-wrap')for k in range(3))
    val*=.973+(grain-.5)*(.27 if mat in (3,7,8) else .19)
   # Gentle sky reflection for the lens and brass, independent of arena lighting.
   if mat in (10,16):
    val*=.93+.11*T[:,2]+.16*np.exp(-((T[:,2]-.62)/.145)**2)
   if mat in (13,14,15):val=np.maximum(.89,val)
   field[Y[ok],X[ok]]=val
  rgb=np.array(d['rgb'])
 assert (field>0).any(),mat
 shade=field[tuple(distance_transform_edt(field<0,return_distances=False,return_indices=True))]
 ramp=np.linspace(.58,1.18,16)
 colors.extend(np.uint8(np.clip(np.rint(rgb[None,:]*ramp[:,None]),0,255)).tolist())
 pix[y:y+h,x:x+w]=ci*16+np.clip(np.rint((shade-.58)/.04),0,15).astype('uint8')
palette=np.array(colors,dtype='uint8')
Image.fromarray(palette[pix]).save('Windy_Atlas.png')
json.dump(D,open('baked.json','w'),separators=(',',':'))
# Encode only data, no executable code. Vertex positions relative to each part's AABB center.
def rb(v):return np.asarray(v)[...,[0,2,1]]*[-1,1,1]
def pack(fmt,*args):return struct.pack('<'+fmt,*args)
blob=bytearray(pack('HH',N,N)+palette.tobytes()+pix.tobytes())
meta=[]
for name,(parent,pivot) in D['bones'].items():
 group=[d for d in D['parts'] if d['bone']==name]
 p=rb(pivot);anc=rb(D['bones'][parent][1]) if parent else np.zeros(3)
 if not group:continue
 verts=np.concatenate([rb(d['v']) for d in group]);center=(verts.min(0)+verts.max(0))/2
 vout=bytearray();faces=bytearray();uvmap={};offset=0
 for d in group:
  for co,n in zip(rb(d['v']),rb(d['n'])):
   vout+=pack('hhhbbb',*np.rint((co-center)*12000).astype(int),*np.rint(n*127).astype(int))
  for j,tri in enumerate(d['f']):
   for k,index in enumerate(tri):
    uv=tuple(np.rint(np.array(d['uv'][3*j+k])*65535).astype(int))
    faces+=pack('HH',index+offset,uvmap.setdefault(uv,len(uvmap)))
  offset+=len(d['v'])
 uvout=b''.join(pack('HH',*uv) for uv in uvmap)
 blob+=pack('HHH',offset,len(uvmap),len(faces)//12)+vout+uvout+faces
 meta.append([name,parent,*np.round(p-anc,7),*np.round(center-p,7),*np.round(center,7)])
Path('windy.bin').write_bytes(blob)
Path('skeleton.json').write_text(json.dumps(meta,indent=1))
print('Bones',len(meta)+1,'Bytes',len(blob))
