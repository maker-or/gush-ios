"""Regenerate the 60 fps animatic from the shared textured mascot rig."""
import math
from pathlib import Path
import xml.etree.ElementTree as ET

folder = Path(__file__).resolve().parent
root = ET.parse(folder.parent / 'Mascot/scene.rml').getroot()
board = root.find('Artboard')
board.attrib.update(name='Arrival', height='1280')
for element in list(board)[1:]:
    board.remove(element)
animation = ET.Element('LinearAnimation', name='Arrival', duration="90", id='0:20')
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
        if frame == 112:
            key.set('interpolationType','hold')
            continue
        add(key,'CubicEaseInterpolator',x1=.36,y1=0,x2=.24,y2=1)

def size(obj,*poses):
    for axis in ('scaleX','scaleY'):
        keys(obj,axis,*poses)

add(root,'ImageAsset',file='Paw.png',name='Paw',id='0:61')
add(add(board,'Fill'),'SolidColor',colorValue='FFFFFBF3')
add(root,'FontAsset',file='BagelFatOne-Regular.ttf',name='Bagel Fat One',id='0:30')
intro=animation
cream='FFEAC8'
stage=node(board,'Workshop',360,640)
# Reveal the live workshop through the spinner, without translating the scene.
shape(stage,'Backdrop',cream,0,0,724,1284,0)
mask=node(board,'Aperture',360,640,'Shape')
add(mask,'Ellipse',width=1500,height=1500)
add(stage,'ClippingShape',sourceId=mask.get('id'),name='Circular reveal')
size(mask,(0,0),(36,0),(46,.042),(87,1))
spinner=node(board,'Loading',360,640)
for i in range(12):
    a=i*math.pi/6
    d=5+i
    dot=shape(spinner,'Ink','FF663F',35*math.cos(a),35*math.sin(a),d,d)
    size(dot,(0,1),(46,1),(66,0))
keys(spinner,'rotation',*((i,i*.13) for i in range(0,37,6)),(46,5.4),(87,6.3))
size(spinner,(0,1),(36,1),(46,1.13),(87,21.66))
label=node(stage,'Caption',0,324)
caption=add(label,'Text',sizingValue='autoWidth',originX=.5,originY=.5,name='Status')
style=add(caption,'TextStylePaint',fontSize=46,fontAssetId='0:30',familyName='Bagel Fat One',styleName='Regular',id='0:31')
add(add(style,'Fill'),'SolidColor',colorValue='FF482D2C')
add(caption,'TextValueRun',styleId='0:31',text='Preparing your sticker...')
# The arrival plays once. All moving parts return to their start pose each cycle.
animation=ET.Element('LinearAnimation',name='Stamp',id='0:21',duration='135',loopValue='loop')
tracks={}
cat=node(stage,'Artist',0,0)
node(cat,'Portrait',0,0,'Image',assetId='0:60',scaleX=.77,scaleY=.77)
keys(cat,'y',(0,0),(25,-12),(39,21),(53,0),(75,-5),(102,7),(135,0))
keys(cat,'rotation',(0,0),(24,-.05),(42,.04),(65,0),(88,.09),(118,0),(135,0))
for x in [-24,-9]:
    eye=node(cat,'Eye',x,-232)
    shape(eye,'Ink','17151A',0,0,13,14)
    shape(eye,'Glint','FFFFFF',2,2,4,4)
    keys(eye,'scaleY',(0,1),(34,1),(38,.06),(44,1),(135,1))
shape(stage,'Apron',cream,0,278,700,234,0)
shape(stage,'Bench shadow','F2CE9E',0,181,624,56)
shape(stage,'Edge','C25530',0,138,632,126,48)
shape(stage,'Table','FF9851',0,106,632,142,48)
shape(stage,'Inlay','FFB675',0,110,588,4,2)
# A fan of fresh paper.
for i in range(3):
    shape(stage,'Stock','E6CFB7',-204+i*6,112-i*8,119,77,12,rotation=-.18+i*.06)
    shape(stage,'Sheet','FFFCF4',-204+i*6,107-i*8,119,77,12,rotation=-.18+i*.06)
paper=node(stage,'Paper',0,108)
keys(paper,'x',(0,0),(69,0),(101,222),(112,244),(113,-198),(135,0))
keys(paper,'rotation',(0,0),(68,0),(104,.22),(113,-.18),(135,0))
size(paper,(0,1),(90,1),(112,0),(113,0),(128,1),(135,1))
shape(paper,'Shadow','CD6439',0,7,176,116,21)
shape(paper,'Card','FFFEF8',0,0,176,116,21)
heart=node(paper,'Print',scaleX=0,scaleY=0)
for side in (-1,1):
    shape(heart,'Heart','FF4C61',side*12,0,40,67,20,rotation=side*.7854)
size(heart,(0,0),(38,0),(43,1.15),(54,1),(112,1),(113,0),(135,0))
press=node(stage,'Stamp',0,0)
keys(press,'y',(0,-15),(25,-85),(32,-73),(39,97),(44,97),(57,-34),(73,-15),(135,-15))
keys(press,'rotation',(0,0),(25,-.09),(39,0),(55,.06),(73,0),(135,0))
node(press,'Paw',96,-74,'Image',assetId='0:61',scaleX=.19,scaleY=.085,rotation=-1.46)
shape(press,'Rubber','432B37',0,0,132,21,8)
shape(press,'Wood','DE4926',0,-18,146,31,10)
shape(press,'Handle','FF643A',0,-53,55,65,18)
shape(press,'Grip','FF7040',0,-85,94,55)
shape(press,'Reflection','FFA55C',-17,-96,29,9,5,rotation=-.19)
for i in range(8):
    side=(-1,1)[i%2]
    bit=node(stage,'Spark',side*85,79,scaleX=0,scaleY=0)
    for r in [0,1.57]:
        shape(bit,'Ray',['FF533A','FFFDF8','FFBC13','FFFCF2'][i%4],0,0,9,35,4,rotation=r)
    size(bit,(0,0),(39,0),(48,1),(67,0),(135,0))
    keys(bit,'x',(0,side*82),(39,side*82),(67,side*(129+42*(i//2))))
    keys(bit,'y',(0,80),(39,80),(67,-160+60*(i//2)))
    keys(bit,'rotation',(0,0),(39,0),(67,side*1.4))
stage.remove(label)
stage.append(label)
# Rive paints the first sibling on top.
for group in list(board.iter("Node")):
    group[:] = list(reversed(group))
board[2:] = reversed(board[2:])
machine = add(board,'StateMachine',name='Loading',id='0:7')
layer = add(machine,'StateMachineLayer',name='Performance')
add(layer,'AnyState')
add(layer,'ExitState')
add(add(layer,'EntryState'),'StateTransition',stateToId='0:12')
arrival=add(layer,'AnimationState',animationId='0:20',id='0:12')
work=add(machine,'StateMachineLayer',name='Workshop loop')
add(work,'AnyState')
add(work,'ExitState')
add(add(work,'EntryState'),'StateTransition',stateToId='0:13')
add(work,'AnimationState',animationId='0:21',id='0:13')
board.append(intro)
board.append(animation)
ET.indent(root)
ET.ElementTree(root).write(folder/'scene.rml',encoding='unicode')
