import numpy as np, zlib,struct
from scipy.ndimage import gaussian_filter
rng=np.random.default_rng(501)
N=512
y,x=np.indices((N,N))*2*np.pi/N
def grain(s):
 a=gaussian_filter(rng.standard_normal((N,N)),s,mode='wrap')
 return a/a.std()
def write(name,f):
 def chunk(t,b):
  return struct.pack('>I',len(b))+t+b+struct.pack('>I',zlib.crc32(t+b))
 m=np.clip(127+(f-f.mean())/f.std()*40,0,255).astype('uint8')
 open(name+'.png','wb').write(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',N,N,8,0,0,0,0))+chunk(b'IDAT',zlib.compress(b''.join(b'\0'+r.tobytes() for r in m),9))+chunk(b'IEND',b''))
u=x*25+.15*grain(4);v=y*39+.13*grain(4)
write('RibKnit',.34*grain(.68)+.17*grain(2)+.6*np.cos(u*2)+np.sin(v+2.65*abs(np.cos(u*.0+u)))+.27*np.sin(u*6+2*np.sin(v)))
write('Twill',np.cos(x*58)*np.sin(y*58)+.7*np.cos(x*58+y*29)+.42*grain(.65)+.22*grain(2.4))
write('Suede',grain(1.2)+.67*grain(.52)+.48*grain(3)+.22*grain(7))
write('Hide',.5*grain(.8)+.6*grain(2)-1.2*np.abs(grain(4))+.34*grain(9))
