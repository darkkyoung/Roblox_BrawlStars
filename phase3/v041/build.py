"""Package the verified Phase 2 arena/simulation and the Phase 3 appearance."""
import base64, importlib.util, json, shutil, subprocess
from pathlib import Path
from tempfile import TemporaryDirectory
P=Path(__file__).resolve().parent
BASE=P.parent.parent/'phase2'
ART=P/'art'
OUT=P.parent.parent/'builds'/'ParcelRush-Phase3-Windy-v0.4.1.rbxl'
spec=importlib.util.spec_from_file_location('course_builder',BASE/'build.py')
p2=importlib.util.module_from_spec(spec);spec.loader.exec_module(p2)
def source(name):
    f=P/'src'/name
    return f if f.exists() else BASE/'src'/name
def literal(v):
    if isinstance(v,list):return '{'+','.join(map(literal,v))+'}'
    if isinstance(v,dict):return '{'+','.join('['+literal(k)+']='+literal(a)for k,a in v.items())+'}'
    return json.dumps(v,ensure_ascii=False)
def tracks():
    data={k:json.loads((ART/n).read_text()) for k,n in [('bones','skeleton.json'),('clips','Clips.json')]}
    return 'return '+literal(data)+'\n'
def chunks():
    encoded=base64.b64encode((ART/'windy.bin').read_bytes()).decode()
    return [encoded[i:i+120000]for i in range(0,len(encoded),120000)]
def build():
    project=json.loads((BASE/'default.project.json').read_text())
    project['name']='Parcel Rush - Phase 3 Windy'
    OUT.parent.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=P)as tmp:
        path=Path(tmp)
        (path/'TestCourse.rbxmx').write_bytes(p2.course())
        tree=project['tree']
        tree['ServerScriptService']['Setup']['$path']=str(BASE/'Setup.server.luau')
        scripts=tree['StarterPlayer']['StarterPlayerScripts']
        del scripts['Phase2']
        scripts['Phase3']={'$path':'game'}
        dest=path/'game';dest.mkdir()
        for src in (BASE/'src',P/'src'):
            for module in src.glob('*.luau'):shutil.copyfile(module,dest/module.name)
        (dest/'Tracks.luau').write_text(tracks())
        data=dest/'WindyData';data.mkdir();parts=chunks()
        (data/'Count.txt').write_text(str(len(parts)))
        for i,v in enumerate(parts,1):(data/f'{i}.txt').write_text(v)
        config=path/'default.project.json';config.write_text(json.dumps(project))
        subprocess.run(['rojo','build',str(config),'-o',str(OUT)],check=True)
if __name__=='__main__':build()
