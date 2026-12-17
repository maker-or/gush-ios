"""Regenerate the 60 fps animatic from the shared textured mascot rig."""
import math
from pathlib import Path
import xml.etree.ElementTree as ET

folder = Path(__file__).resolve().parent
root = ET.parse(folder.parent / 'Mascot/scene.rml').getroot()
board = root.find('Artboard')
board.attrib.update(name='Voice Catcher', height='1280')
rig = list(board)[1:8]
for element in list(board)[1:]:
    board.remove(element)
animation = ET.Element('LinearAnimation', name='Voice Catcher', duration='270', id='0:20')
tracks = {}
counter = 100

def add(parent, tag, **props):
    return ET.SubElement(parent, tag, {k:str(v) for k,v in props.items()})

def node(parent, name, x=0, y=0, tag='Node', **props):
    global counter
    counter += 1
    return add(parent, tag, name=name, x=x, y=y, id=f'0:{counter}', **props)

def shape(parent, name, color, x, y, w, h, radius=None, **props):
    obj = node(parent,name,x,y,'Shape',**props)
    if radius is None:
        add(obj,'Ellipse',width=w,height=h)
    else:
        add(obj,'Rectangle',width=w,height=h,cornerRadiusTL=radius)
    add(add(obj,'Fill'),'SolidColor',colorValue='FF'+color)
    return obj

def keys(obj, prop, *poses):
    ident = obj.get('id')
    if ident not in tracks:
        tracks[ident] = add(animation,'KeyedObject',objectId=ident)
    track = add(tracks[ident],'KeyedProperty',property=prop)
    for frame,value in poses:
        key = add(track,'KeyFrameDouble',frame=frame,value=round(value,4),interpolationType='cubic')
        add(key,'CubicEaseInterpolator',x1=.36,y1=0,x2=.24,y2=1)

def size(obj,*poses):
    for axis in ('scaleX','scaleY'):
        keys(obj,axis,*poses)

colors = ['FF654A','FFB920','56C794','7071EF','FE709B','44B8EA']
add(add(board,'Fill'),'SolidColor',colorValue='FFFFF7E9')
# The last word collapses into a single beat.
for i in range(-8,9):
    bar = shape(board,'Wave '+str(i),colors[i%6],360+29*i,566,17,50+110*abs(math.cos(i*1.18)),8)
    keys(bar,'x',(0,360+29*i),(24,360))
    size(bar,(0,1),(8,.72+abs(i%3)*.22),(25,0))

# Keep the skin and its bind transforms together in local coordinates.
actor = node(board,'Catcher',360,1280)
local = node(actor,'Pivot',-350,-840)
local.extend(rig)
keys(actor,'y',(0,2100),(27,2100),(39,1990),(55,1810),(66,1816),(74,2070),
     (92,1100),(99,1080),(115,1250),(124,1210),(145,1210),(153,1235),
     (159,1235),(172,1405),(187,1370),(207,1170),(220,1200),(235,1160),(249,1220),(270,2120))
keys(actor,'x',(0,360),(53,360),(65,310),(90,380),(118,360),(159,360),(178,420),(209,336),(240,360))
keys(actor,'scaleY',(0,1),(73,.91),(87,1.09),(99,.96),(110,1),(115,.87),(126,1),(153,.95),(159,.95),(170,.85),(207,1.03),(220,.98),(236,1),(270,1))
keys(rig[2],'rotation',(0,0),(48,0),(63,-.12),(81,.07),(99,0),(128,.06),(143,-.09),(153,0),(159,0),(170,.12),(202,-.09),(224,.06),(239,0))
keys(rig[2],'y',(0,360),(94,360),(103,379),(117,360),(132,383),(151,349),(159,349),(169,380),(189,360),(222,379),(234,360))
keys(rig[3],'rotation',(0,0),(91,-.18),(113,.19),(140,-.17),(165,.22),(191,-.19),(220,.16),(243,-.21),(260,0))
for i,ear in enumerate(rig[4:6]):
    keys(ear,'rotation',(0,0),(37+i*3,0),(42+i*3,.32),(48+i*3,0),(90,-.25),(105,0),(154,.34),(159,.34),(172,-.35),(198,0),(218,.23),(230,0))

# Voice orb, highlights and two beats before the six-frame hold.
orb = node(board,'Voice')
keys(orb,'x',(0,360),(42,360),(55,252),(72,401),(94,360),(270,360))
keys(orb,'y',(0,566),(30,566),(52,496),(76,528),(95,644),(115,825),(126,765),(153,789),(159,789),(165,730))
size(orb,(0,0),(13,0),(26,1.16),(34,1),(89,1),(99,.76),(113,1),(128,1.32),(135,1),(147,1.68),(153,1.4),(159,1.4),(164,3),(169,0))
for r,c in [(88,'FFE3AF'),(73,'FFC95C'),(61,'FF7748'),(49,'FF9944')]:
    shape(orb,'Glow',c,0,0,r*2,r*2)
shape(orb,'Reflection','FFF7CC',-17,-24,31,17,rotation=-.55)
shape(orb,'Spark','FFFFFF',-33,-4,8,8)
# Paper shower behind the keepsake.
for i in range(32):
    angle = i*2.4
    dx = math.cos(angle)*(250+i%5*43)
    dy = math.sin(angle)*(390+i%4*55)
    bit = shape(board,'Paper '+str(i),colors[i%6],360,780,12+i%4*3,32,5)
    size(bit,(0,0),(159,0),(168,1),(212+i%7,1),(251+i%15,0))
    keys(bit,'x',(159,360),(185,360+dx),(270,360+dx*1.14))
    keys(bit,'y',(159,780),(183,500+dy),(270,1150+dy))
    keys(bit,'rotation',(159,angle),(270,angle+8))
sticker = node(board,'Sticker',360,740)
size(sticker,(0,0),(160,0),(179,1.15),(190,.94),(198,1),(227,.93),(241,1.04),(254,1),(270,1))
keys(sticker,'rotation',(160,-.55),(180,.13),(196,-.08),(221,.09),(245,-.08),(270,0))
keys(sticker,'y',(160,780),(181,570),(196,618),(216,300),(238,267),(270,612))
for color,w,offset in [('EEDDCB',238,12),('FFFFFF',234,0),('FF536A',194,0)]:
    for s in [-1,1]:
        shape(sticker,'Heart',color,s*62,offset,w,w+134,w/2,rotation=s*.7854)
shape(sticker,'Shine','FFADB1',-102,-94,70,29,rotation=-.62)
shape(sticker,'Glint','FFFFFF',-139,-55,15,15)
# Rive paints the first sibling on top.
for group in list(board.iter("Node")):
    group[:] = list(reversed(group))
board[2:] = reversed(board[2:])
machine = add(board,'StateMachine',name='Reward',id='0:7')
layer = add(machine,'StateMachineLayer',name='Performance')
add(layer,'AnyState')
add(layer,'ExitState')
add(add(layer,'EntryState'),'StateTransition',stateToId='0:12')
add(layer,'AnimationState',animationId='0:20',id='0:12')
board.append(animation)
ET.indent(root)
ET.ElementTree(root).write(folder/'scene.rml',encoding='unicode')
