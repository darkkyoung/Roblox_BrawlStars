"""Build an edit-mode preview from the same Luau that draws the client court."""
from pathlib import Path
import subprocess,sys
import os
import json
from tempfile import TemporaryDirectory
from xml.etree import ElementTree as xml
root=Path(__file__).resolve().parents[1]
os.chdir(root)
if __name__=='__main__' and len(sys.argv)>1 and sys.argv[1]=='scene':
    from harness import run
    run('scene.luau',*sys.argv[2:])
    sys.exit(0)
def prop(parent,kind,name,text=None):
    node=xml.SubElement(parent,kind,name=name)
    if text is not None: node.text=str(text)
    return node
def make_preview():
    data=subprocess.check_output([sys.executable,'tests/build.py','scene','clash','preview'],text=True)
    r=xml.Element('roblox',version='4')
    item=xml.SubElement(r,'Item',{'class':'Model','referent':'MODEL'})
    prop(xml.SubElement(item,'Properties'),'string','Name','StudioPreview')
    for i,line in enumerate(data.splitlines()):
        t=line.split()
        if t[0] in ('Camera','FOV'): continue
        shape,color,alpha,neon=t[:4]
        arr=t[4:]
        assert len(arr)==15
        part=xml.SubElement(item,'Item',{'class':'Part','referent':'P'+str(i)})
        p=xml.SubElement(part,'Properties')
        prop(p,'string','Name',shape)
        for key,value in [('Anchored','true'),('CanCollide','false'),('CanTouch','false'),('CanQuery','false')]:
            prop(p,'bool',key,value)
        for key,value in [('shape',{'Ball':0,'Block':1,'Cylinder':2}[shape]),('Material',288 if int(neon) else 272),('TopSurface',0),('BottomSurface',0)]:
            prop(p,'token',key,value)
        prop(p,'Color3uint8','Color3uint8',int('FF'+color,16))
        prop(p,'float','Transparency',alpha)
        size=prop(p,'Vector3','size')
        pose=prop(p,'CoordinateFrame','CFrame')
        for j,k in enumerate('XYZ'):
            xml.SubElement(size,k).text=arr[j]
            xml.SubElement(pose,k).text=arr[3+j]
        for j in range(3):
            for k in range(3):
                xml.SubElement(pose,'R'+str(j)+str(k)).text=arr[6+k*3+j]
    return xml.tostring(r,encoding='utf-8')
with TemporaryDirectory(dir=root) as temp:
    folder=Path(temp)
    (folder/'StudioPreview.rbxmx').write_bytes(make_preview())
    project=json.loads((root/'default.project.json').read_text(encoding='utf-8'))
    def absolute(node):
        if '$path' in node: node['$path']=str(root/node['$path'])
        for sub in node.values():
            if isinstance(sub,dict): absolute(sub)
    absolute(project)
    project['tree']['Workspace']['StudioPreview']={'$path':'StudioPreview.rbxmx'}
    path=folder/'game.project.json'
    path.write_text(json.dumps(project), encoding='utf-8')
    (root/'builds').mkdir(exist_ok=True)
    subprocess.run(['rojo','build',str(path),'-o',str(root/'builds/ParcelRush-v0.1.rbxl')],check=True)
