"""Regenerate the 60 fps animatic from the shared textured mascot rig."""
import math
from pathlib import Path
import xml.etree.ElementTree as ET

folder = Path(__file__).resolve().parent
root = ET.parse(folder.parent / 'Mascot/scene.rml').getroot()
board = root.find('Artboard')
board.attrib.update(name='Shutter', height='1280')
rig = list(board)[1:8]
for element in list(board)[1:]:
    board.remove(element)
animation = ET.Element('LinearAnimation', name='Shutter', duration="240", id='0:20')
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

add(root,'ImageAsset',file='Paw.png',name='Paw',id='0:61')
add(add(board,'Fill'),'SolidColor',colorValue='FFFFFBF3')
tick=node(board,'Done',360,620)
shape(tick,'Button','48C979',0,0,116,116)
shape(tick,'Short','FFFFFF',-14,6,34,10,5,rotation=.78)
shape(tick,'Long','FFFFFF',10,-2,55,10,5,rotation=-.83)
size(tick,(0,1),(6,.84),(10,1.04),(17,0))

# Only the upper face clears the bottom edge.
cat=node(board,'Peek',274,1300)
node(cat,'Original',0,404,'Image',assetId='0:60')
keys(cat,'y',(0,1300),(30,1300),(44,1200),(50,1212),(66,1020),(74,1032),
     (110,1032),(120,1090),(148,922),(165,942),(181,1050),(202,1330))
keys(cat,'rotation',(0,0),(68,0),(86,-.06),(102,.065),(118,0),(150,-.1),(174,-.08),(198,.07))
keys(cat,'x',(0,274),(74,274),(92,256),(108,274),(148,238),(170,240),(202,302))
for x in [-31,-12]:
    eye=node(cat,'Eye',x,103)
    shape(eye,'Ink','19161A',0,0,17,18)
    shape(eye,'White','FFF9EA',0,0,14,15)
    pupil=node(eye,'Gaze',0,0)
    shape(pupil,'Pupil','151219',0,0,9,10)
    shape(pupil,'Light','FFFFFF',1,-2,3,3)
    keys(pupil,'x',(0,0),(74,0),(78,-2),(91,-2),(95,2.4),(160,2.4))
    keys(pupil,'y',(0,0),(74,0),(78,-2),(91,-2),(95,-3),(170,-3),(192,1))
    keys(eye,'scaleY',(0,1),(107,1),(110,.08),(113,1))

# The spinning dots gather into a loop and zip up to the rail.
blind=node(board,'Blind',360,0)
keys(blind,'y',(0,0),(157,0),(167,23),(172,9),(197,1180),(206,1310),(213,1262),(222,1300))
shape(blind,'Fabric','FF7056',0,-738,744,1460,0)
for i in range(12):
    shape(blind,'Fold','F6634D',0,-82-i*110,730,4,0)
shape(blind,'Rail','D94B39',0,-10,740,21,9)
shape(blind,'Hem','FFAC78',0,-22,740,9,4)
cord=node(blind,'Loop mount',130,0)
shape(cord,'Cord','D94B39',0,58,10,133,5)
size(cord,(0,0),(128,0),(145,1))
ring=node(blind,'Spinner',0,620)
keys(ring,'x',(0,0),(106,0),(145,130))
keys(ring,'y',(0,620),(106,620),(145,155))
size(ring,(0,0),(12,0),(21,1.1),(28,1),(145,1),(153,.88),(158,1))
keys(ring,'rotation',*((f,f*.103) for f in range(0,145,12)))
for i in range(14):
    a=i*math.tau/14
    d=5+i*.85
    dot=shape(ring,'Dot','FF6548',36*math.cos(a),36*math.sin(a),d,d)
    size(dot,(0,1),(110,1),(145,19/d))
# Grip tracks the rail exactly after contact.
hand=node(blind,'Grip',130,1320)
node(hand,'Raised paw',0,1086,'Image',assetId='0:61')
keys(hand,'x',(0,210),(116,210),(137,164),(149,130))
keys(hand,'y',(0,1320),(114,1320),(129,820),(149,143),(153,155),(158,147))
keys(hand,'scaleX',(0,.36),(144,.35),(155,.41),(172,.39),(197,.36))
keys(hand,'scaleY',(0,.33),(129,.34),(149,.58),(167,.57),(197,.31))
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
