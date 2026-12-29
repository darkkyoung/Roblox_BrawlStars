"""Inspect Rojo binary chunks, verify embedded script bytes and static geometry counts."""
from collections import Counter
import ctypes as C
from ctypes.util import find_library
from pathlib import Path
import struct
base = Path(__file__).resolve().parents[1]
data=(base.parent/'builds/ParcelRush-CrystalYard-v0.8.2.rbxl').read_bytes()
assert data[:14]==b'<roblox!\x89\xff\r\n\x1a\n'
def u(buf,pos):
    return struct.unpack_from('<I',buf,pos)[0]
def string(buf,pos):
    end=pos+4+u(buf,pos)
    return buf[pos+4:end],end
idx=32
classes={}
names=[]
sources=[]
lz=C.CDLL(find_library('lz4'))
while idx<len(data):
    tag,c,n,res=struct.unpack_from('<4sIII',data,idx)
    idx+=16
    buf=data[idx:idx+(c or n)]
    idx+=len(buf)
    if c:
        out=C.create_string_buffer(n)
        assert lz.LZ4_decompress_safe(buf,out,c,n)==n
        buf=out.raw
    if tag==b'INST':
        name,p=string(buf,4)
        classes[u(buf,0)]=(name.decode(),u(buf,p+1))
    if tag==b'PROP':
        kind,count=classes[u(buf,0)]
        name,p=string(buf,4)
        p+=1
        if name in (b'Name',b'Source'):
            for _ in range(count):
                v,p=string(buf,p)
                (names if name==b'Name' else sources).append(v)
        if kind in ('Part','WedgePart') and name in (b'Anchored',b'CanCollide'):
            assert buf[p:]==bytes([int(name==b'Anchored')])*count
assert tag==b'END\x00' and idx==len(data) and len(classes)==u(data,16)
assert sum(n for _,n in classes.values())==u(data,20)
assert sum(n for k,n in classes.values() if k in ('Part','WedgePart'))==2216+1398
expected=[(base/'Setup.server.luau').read_bytes()]
for path in (base/'src').rglob('*.luau'):
    expected.extend([path.read_bytes()]*(1 if path.parent.name=='Art' or path.stem in ('Surface.client','Play.client','Proxy','SquadView','Panel') else 2))
assert Counter(sources)==Counter(expected)
for name in ['CrystalYard','TestCourse','Mine','Link']+[f'G{i:02d}' for i in range(1,13)]+[f'Pad{i}' for i in range(1,7)]:
    assert name.encode() in names,name
print('Verified RBXL',len(data),'bytes,',len(sources),'matching scripts,',u(data,20),'instances')
