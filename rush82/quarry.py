"""Build the static Crystal Yard from the same rectangles used by the simulation."""
import math
import random
import subprocess
from xml.etree import ElementTree as ET

def quarry(root, item, prop):
    rand = random.Random(1285)
    pick, uniform = rand.choice, rand.uniform
    doc = ET.Element('roblox',version='4')
    main,_ = item(doc,'Model','CrystalYard','YARD')
    groups = {}
    serial = 0
    def box(group,color,x,y,z,w,h,d,yaw=0,tilt=0,roll=0,mat=272,kind='Part',shape=1):
        nonlocal serial
        serial += 1
        x,z,w,d = (v*.75 for v in (x,z,w,d))
        scale = 2/3 if group.startswith("W") else .75
        y,h = y*scale,h*scale
        if group not in groups:
            groups[group],_ = item(main,'Model',group,'M'+group)
        _,p = item(groups[group],kind,'Block','B'+str(serial))
        for name in ['Anchored','CanCollide','CanTouch','CanQuery','CastShadow']:
            prop(p,'bool',name,str(name=='Anchored' or (name=='CastShadow' and group!='Floor' and mat!=288)).lower())
        if kind=='Part': prop(p,'token','shape',shape)
        for name,value in [('Material',mat),('TopSurface',0),('BottomSurface',0)]:
            prop(p,'token',name,value)
        prop(p,'Color3uint8','Color3uint8',int('FF'+color,16))
        size=prop(p,'Vector3','size')
        pose=prop(p,'CoordinateFrame','CFrame')
        assert min(w,h,d)>0
        for label,a,b in zip('XYZ',(w,h,d),(x,y,z)):
            ET.SubElement(size,label).text=str(a)
            ET.SubElement(pose,label).text=str(b)
        c,s=math.cos(yaw),math.sin(yaw)
        t,u=math.cos(tilt),math.sin(tilt)
        v,b=math.cos(roll),math.sin(roll)
        for j,val in enumerate((c*v+s*u*b,-c*b+s*u*v,s*t,t*b,t*v,-u,-s*v+c*u*b,s*b+c*u*v,c*t)):
            ET.SubElement(pose,f'R{j//3}{j%3}').text=str(val)
    box('Floor','9A6D59',0,-3,0,720,4,720)
    box('Floor','BA8056',0,-.65,0,168,1,200)
    for i in range(-9,10):
        for j in range(-11,12):
            box('Floor',pick(['E0A776','DFA475','E2AA7C','E4AC7E','E3AB7D']),8*i,-.16,8*j,7.92,.32,7.92)
    for line in subprocess.check_output(['luau','yard.luau'],cwd=root,text=True).splitlines():
        g,k,*nums=line.split()
        x,z,*dims=(float(v)/.75 for v in nums)
        if k=='pad':
            blue=z<0
            box(g,'4D384B',x,.02,z,7.7,.04,7.7)
            box(g,'72DFFF' if blue else 'FF7777',x,.05,z,7.15,.04,7.15,mat=288)
            box(g,'3892FC' if blue else 'F34354',x,.076,z,6.45,.022,6.45)
            continue
        w,d,h=dims
        if k=='grass':
            box(g,'377C45',x,.025,z,w,.05,d)
            # Low, rounded clumps under a pair of contrasting broad leaves.
            for i in range(int(w/4)):
                for j in range(int(d/4)):
                    a,b=x-w/2+2+i*4,z-d/2+2+j*4
                    height=uniform(4.2,5.0)
                    box(g,pick(['3B7C49','4D9A55','65AF5F']),a,1.65,b,4.65,4.65,4.65,shape=0)
                    theta=uniform(-math.pi,math.pi)
                    for sign in [-1,1]:
                        box(g,pick(['65AF5F','8BC569','ADD378']),a+sign*.8*math.sin(theta),height-.9,b+sign*.8*math.cos(theta),
                            2.4,1.95,2.35,theta+(math.pi if sign==1 else 0),uniform(-.25,.12),uniform(-.28,.28),kind='WedgePart')
            continue
        if k=='crate':
            for off in [-5,5]:
                box(g,'EFC478',x+off,9.05,z,.62,.14,d-.2)
        box(g,'40374B',x,3.95,z,w-.12,7.9,d-.12)
        for i in range(int(w/8)):
            for j in range(int(d/8)):
                a,b=x-w/2+4+8*i,z-d/2+4+8*j
                for level in range(2):
                    box(g,['768199','8993A8'][level],a,2.16+3.82*level,b,7.97,3.72,7.97)
                box(g,pick(['9397AA','9EA6B8','9EA6B8']),a,8.46,b,7.89,1.08,7.89)
                if k=='edge' and (i+j)%4==0:
                    box(g,'8993A8',a,5,b,8.15,10,8.15)
                    box(g,'9EA6B8',a,10.38,b,8.45,.8,8.45)
    def crystal(g,x,y,z,r):
        for n,(ox,oz,scale) in enumerate([(0,0,1),(-2,1,.55),(2,-.5,.65)]):
            box(g,['C554FF','9C42F6','E088FF'][n],x+ox*r,y+2.8*scale*r,z+oz*r,
                2.8*scale*r,4*scale*r,2.8*scale*r,.35,.72,.75,288)
    for j in range(12):
        a=j*math.pi/6
        for radius,y,col,h in [(4.1,.21,'574365',.42),(3.6,.58,'887592',.35),(3.2,.81,'EEA0FF',.16)]:
            box('Mine',col,math.sin(a)*radius,y,math.cos(a)*radius,radius*.53,h,1.32,a,mat=288 if y>.8 else 272)
    crystal('Mine',0,0,0,.94)
    for s in (-1,1):
        # Beyond the playable rim, tiered sandstone, ore, rail carts and hoists.
        for i in range(-8,9):
            for layer in range(3):
                for side in [True,False]:
                    a=(105+layer*16+uniform(-4,4))*s
                    x,z=(a,i*17) if side else (i*17,a+16*s)
                    h=uniform(6,16)+layer*6
                    box('Quarry',pick(['8D625B','AB7966','956F6B','C08B70','AC7F75']),x,h*.42-2,z,
                        uniform(16,28),h,uniform(17,26),uniform(-.65,.65),uniform(-.15,.15),uniform(-.14,.14))
        for j in range(-10,11):
            box('Rails','70402C',s*91,-.7,j*8,10,.55,1.5)
        for dx in [-3,3]:
            box('Rails','49404A',s*91+dx,-.15,0,.72,.7,165)
        for z in [-48,42]:
            x=s*91
            box('Cart','553B39',x,2,z,8,3.7,11)
            for side in [-1,1]:
                box('Cart','BD7345',x+side*4,3,z,.7,4,12)
                box('Cart','D79755',x,3,z+side*5.5,8,4,.7)
                box('Cart','FFC077',x+side*4,5,z,.9,.4,12)
            crystal('Cart',x,3,z,1.3)
        x,z=96*s,-66*s
        for off in [-5,5]:
            box('Hoist','86452C',x,10,z+off,2,22,2)
            box('Hoist','E1A05D',x,20,z+off,14,1.8,2)
        box('Hoist','BF7742',x,21,z,2,2,13)
        box('Hoist','372D3C',x-5*s,14,z,.4,13,.4)
        box('Hoist','E89438',x-5*s,8,z,3,3,3,mat=288)
        for j in [-80,0,80]:
            crystal('Ore',107*s,12,j,2.2)
    print('Yard static parts',serial)
    return ET.tostring(doc,encoding='utf-8')
