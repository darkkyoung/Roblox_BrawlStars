"""Author in local joint coordinates (-Z forward). Track columns are Euler XYZ degrees, translation in studs."""
import json,math
from math import pi,sin,cos
def ready():
 p={'Body':[-2,0,0],'Head':[2,0,0],'Key':[0,0,0]}
 for k,s in [('R',1),('L',-1)]:
  p['Arm'+k]=[39,39*s,-30*s];p['Elbow'+k]=[49,22*s,-1*s];p['Hand'+k]=[3,-9*s,0]
 return p
def clip(t,name):
 p=ready()
 def add(k,x=0,y=0,z=0,dx=0,dy=0,dz=0):
  a=p.get(k,[]);p[k]=[v+w for v,w in zip(a+[0]*(6-len(a)),[x,y,z,dx,dy,dz])]
 a=t*2*pi
 if name=='Idle':
  add('Body',1.6*sin(a),2*sin(a),.8*cos(a),0,.017*(1-cos(a)))
  add('Head',-1.5*sin(a),3*sin(a),1.5*cos(a));add('Key',0,0,11*sin(a))
  add('Pack',2*sin(a-.4));add('Pouch',0,0,2*sin(a))
  for k in ['R','L']:add('Arm'+k,-2*sin(a))
 if name=='Run':
  add('Body',-8-2*cos(2*a),7*sin(a),-5*sin(a))
  add('Head',7+2*sin(2*a),-5*sin(a),3*sin(a))
  add('Key',0,0,20*sin(2*a));add('Pack',5*sin(2*a),0,6*sin(a))
  add('Pouch',12*sin(a+1),0,-10*cos(a))
  for k,s in [('R',1),('L',-1)]:
   r=a+(0 if s==1 else pi)
   knee=max(0,-cos(r))
   add('Thigh'+k,29*sin(r)+13*knee)
   add('Boot'+k,-38*knee-6+4*sin(r))
   add('Arm'+k,6-7*sin(r),-2*s,2*s);add('Elbow'+k,5*sin(r))
  # Solve root height from both feet at every authored contact sample.
  levels=[]
  for k in ['R','L']:
   thigh,boot=[math.radians(p[j+k][0]) for j in ('Thigh','Boot')]
   levels.append(1.366-.525*cos(thigh)-.841*cos(thigh+boot)+min(.637*sin(thigh+boot),-.327*sin(thigh+boot)))
  add('Root',0,0,0,0,-min(levels)+.055*sin(a)**2)
 if name in ('Fire','Pulse','Hit'):
  # Fast attack and a slower settle
  v=sin(pi*t)**.88*(1-t)*1.57
  if name=='Hit':
   add('Body',10*v,-7*v,9*v);add('Head',-8*v,8*v,-10*v);add('Pack',6*v);add('Key',0,0,-27*v)
  else:
   if name=='Pulse':v*=1.85
   add('Body',5*v,0,0,0,0,.042*v);add('Head',-3*v);add('Key',0,0,18*v)
   for k,s in [('R',1),('L',-1)]:
    add('Arm'+k,-12*v,0,6*v*s);add('Elbow'+k,14*v);add('Hand'+k,7*v)
 if name=='Down':
  v=min(1,t*1.3);v=v*v*(3-2*v)
  add('Root',0,0,-86*v,0,1.04*math.sin(1.5*v)-.15*v*v,0)
  add('Body',11*v);add('Head',-7*v,0,-4*v);add('Key',0,0,42*v)
  for k,s in [('R',1),('L',-1)]:
   add('Arm'+k,-31*v,0,22*s*v);add('Elbow'+k,-38*v)
 if name=='Spawn':
  h=sin(t*2*pi)*(1-t)
  add('Root',0,0,0,0,.36*(1-t)**3,0)
  add('Body',-12*h,0,0,0,-.14*h,0);add('Head',8*h);add('Key',0,0,26*h)
 # The blaster moves on its own recoil rail. Rotor turns about the vertical axis.
 u=sin(pi*t) if name in ('Fire','Pulse') else 0
 p['Air']=[0,0,0,0,0,u*(.09 if name=='Pulse' else .05)]
 p['Rotor']=[0,360*t if name=='Pulse' else 180*t if name=='Fire' else 9*sin(a),0]
 p['Needle']=[55*u-12*sin(a),0,0]
 p['Ring']=[0,0,0,0,0,-.044*u]
 return {k:[round(i,5) for i in v+[0]*(6-len(v))] for k,v in p.items()}
clips={}
for name,seconds,count in [('Idle',2.4,16),('Run',.4,16),('Fire',.19,8),('Pulse',.34,12),('Hit',.22,8),('Down',.65,18),('Spawn',.46,12)]:
 samples=[clip(i/count,name) for i in range(count+1)]
 clips[name]=[seconds,{bone:[s[bone] for s in samples] for bone in samples[0]}]
json.dump(clips,open('Clips.json','w'),separators=(',',':'))
