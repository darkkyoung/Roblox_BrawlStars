"""Extract the RBXL, verify exact source + payload, and run both visual paths with the Phase 2 client suite."""
import base64,sys,subprocess
from tempfile import TemporaryDirectory
from pathlib import Path
P=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(P))
import build as cfg
def read(f):return f.read_text(encoding='utf-8')
B=cfg.BASE;T=P/'tests'
with TemporaryDirectory(dir=P)as d:
    t=Path(d)
    subprocess.run(['rbxmk','run','--include-root','../..','tests/inspect.lua',t.name],cwd=P,check=True)
    data=read(t/'data.txt')
    assert base64.b64decode(data,validate=True)==(cfg.ART/'windy.bin').read_bytes()
    code=[read(B.parent/'tests/host.luau'),read(B/'Setup.server.luau'),read(T/'host3.luau')]
    code.append('local bytes=new("Folder","WindyData",client)')
    segs=[data[i:i+120000] for i in range(0,len(data),120000)]
    code.append(f'new("StringValue","Count",bytes).Value="{len(segs)}"')
    for j,v in enumerate(segs,1):code.append(f'new("StringValue","{j}",bytes).Value="{v}"')
    for f in sorted(t.glob('*.luau')):
        if f.stem=='Play':continue
        source=read(f)
        assert source==(cfg.tracks()if f.stem=='Tracks'else read(cfg.source(f.name)))
        code.extend([f'loaders[new("ModuleScript","{f.stem}",client)]=function(script)',source,'end'])
    assert read(t/'Play.luau')==read(cfg.source('Play.client.luau'))
    code.extend([read(B/'tests/prepare.luau'),read(t/'Play.luau'),read(B/'tests/session.luau'),read(T/'check.luau')])
    (t/'run.luau').write_text('\n'.join(code))
    for mode in ['desktop','touch']:
        for path in ['mesh','parts']:
            result=subprocess.check_output(['luau',str(t/'run.luau'),'-a',mode,path],text=True)
            print('\n'.join(l for l in result.splitlines()if not l.startswith('POSE ')))
            if len(sys.argv)>1 and path=='mesh' and mode=='desktop':
                Path(sys.argv[1]).write_text('\n'.join(l for l in result.splitlines()if l.startswith('POSE ')))
