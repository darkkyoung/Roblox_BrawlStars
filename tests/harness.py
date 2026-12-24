"""Assemble the real game modules in an isolated Luau CLI harness.
Only Roblox host objects are replaced. No changes to module logic or event flow.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess,sys,os
root=Path(__file__).resolve().parents[1]
def run(scenario,*args):
    sources=[(root/'tests/host.luau').read_text(encoding='utf-8')]
    apps=[]
    for f in sorted((root/'src').rglob('*.luau')):
        name=f.name.split('.')[0]
        folder={'client':'client','server':'server','shared':'kit'}[f.parent.name]
        code=f.read_text(encoding='utf-8')
        if name in ('Play','Service'):
            watch='\nreturn function() return screen,act,phase,match,hud,view,state end' if name=='Play' else '\nreturn function() return where,rooms end'
            apps.append((name,f'local function boot{name}()\nlocal script={folder}.{name}\n{code}{watch}\nend'))
            sources.append(f'new("Script","{name}",{folder})')
        else:
            sources.append(f'loaders[new("ModuleScript","{name}",{folder})]=function(script)\n{code}\nend')
    sources.extend(v for _,v in sorted(apps))
    sources.append((root/'tests'/scenario).read_text(encoding='utf-8'))
    with TemporaryDirectory() as t:
        f=Path(t)/'runner.luau'
        f.write_text('\n'.join(sources), encoding='utf-8')
        if os.environ.get("DUMP"): Path(os.environ["DUMP"]).write_text(f.read_text(encoding='utf-8'), encoding='utf-8')
        subprocess.run(['luau',str(f),'-a',*args],cwd=root,check=True)
if __name__=='__main__':
    if sys.argv[1:]==['rooms']: run('rooms.luau')
    else: run('session.luau',*sys.argv[1:])
