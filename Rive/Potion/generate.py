"""Build the potion master directly from the two supplied sprite atlases."""
import math
import xml.etree.ElementTree as ET

root=ET.Element('Rive',version='1',kind='fragment')
board=ET.SubElement(root,'Artboard',width='1000',height='1240',name='Potion',id='0:2',styleId='0:5',defaultStateMachineId='0:7')
ET.SubElement(board,'LayoutComponentStyle',id='0:5')
animation=ET.Element('LinearAnimation',name='Stir',duration='360',loopValue='loop',id='0:20')
tracks = {}
counter = 100

def add(parent, tag, **props):
    return ET.SubElement(parent, tag, {k:str(v) for k,v in props.items()})

def node(parent, name, x=0, y=0, tag='Node', **props):
    global counter
    counter += 1
    return add(parent, tag, name=name, x=x, y=y, id=f'0:{counter}', **props)

for i,name in enumerate(['Body','Lab']):
    add(root,'ImageAsset',name=name,file=name+'.png',id=f'0:{60+i}')

def sprite(parent,name,rect,x,y,s=1,angle=0,lab=False,pivot=None):
    # UV coordinates select each piece without resampling the original paint.
    l,t,r,b=rect
    cx,cy=pivot or ((l+r)/2,(t+b)/2)
    obj=node(parent,name,x,y,'Image',assetId='0:61' if lab else '0:60',scaleX=s,scaleY=s,rotation=angle)
    mesh=add(obj,'Mesh',triangleIndexBytes='AAECAAID')
    for u,v in [(l,t),(r,t),(r,b),(l,b)]:
        add(mesh,'ContourMeshVertex',x=u-cx,y=v-cy,u=u/2000,v=v/2000)
    return obj

def track(obj,prop,poses):
    ident=obj.get('id')
    if ident not in tracks:
        tracks[ident]=add(animation,'KeyedObject',objectId=ident)
    tr=add(tracks[ident],'KeyedProperty',property=prop)
    for f,value in poses:
        add(tr,'KeyFrameDouble',frame=f,value=round(value,5),interpolationType='linear')

def wave(obj,prop,base,amp,cycles=3,phase=0):
    track(obj,prop,[(f,base+amp*math.sin(f*math.tau*cycles/360+phase)) for f in range(0,361,6)])

def prop(name,rect,x,y,s):
    return sprite(board,name,rect,x,y,s,lab=True)

tail=sprite(board,'Tail',(740,633,1173,996),673,795,.76,-.32,pivot=(799,695))
wave(tail,'rotation',-.32,.18,2)
sprite(board,'Left foot',(1278,720,1504,1007),411,977,.72)
sprite(board,'Right foot',(1610,715,1841,1007),586,977,.72)
body=sprite(board,'Apron',(76,510,630,1130),480,731,.91)
wave(body,'y',731,5,3,1)
head=node(board,'Concentration',500,402)
wave(head,'rotation',0,.038)
wave(head,'x',500,12,3,-.5)
wave(head,'y',402,6,3,1)
sprite(head,'Face',(58,158,718,484),0,0,.96,pivot=(388,296))
hat=node(head,'Floppy brim',-8,-170)
wave(hat,'rotation',0,.032,3,-1)
sprite(hat,'Hat',(726,88,1308,430),0,-65,.95)
sprite(hat,'Ear L',(1438,243,1531,332),-124,-4,.89)
sprite(hat,'Ear R',(1692,239,1784,321),104,-41,.89)
sprite(board,'Right shoulder',(587,1210,903,1527),673,590,.71,.49)
sprite(board,'Right elbow',(1590,1204,1806,1507),703,661,.68,1.28)
sprite(board,'Resting paw',(1607,1688,1830,1850),633,712,.7,-.54)
sprite(board,'Left shoulder',(130,1210,445,1529),315,590,.72,-.43)
prop('Workbench',(86,161,772,597),500,1000,1.09)
prop('Flask',(467,1093,676,1496),278,811,.33)
prop('Rose',(131,1151,385,1493),217,840,.34)
prop('Mint',(761,1190,970,1490),321,855,.28)
prop('Amber',(1048,1147,1297,1493),784,834,.36)
prop('Mortar',(1020,704,1351,1040),700,865,.32)
prop('Iron',(828,154,1365,588),500,790,.65)
liquid=prop('Brew',(103,770,685,975),500,687,.39)
wave(liquid,'scaleY',.214,.012,6)
wave(liquid,'x',500,2,3)
for i in range(3):
    drop=prop('Foam',(627,1607,667,1646),550+i*13,687,.25)
    wave(drop,'y',687,4,6,i*2)
    for axis in ('scaleX','scaleY'):
        wave(drop,axis,.25,.15,6,i*2)
# The grip and spoon share a pivot. The forearm reaches from a fixed elbow.
arm=sprite(board,'Stirring forearm',(1139,1227,1350,1528),272,644,.68,-2,pivot=(1268,1307))
grip=node(board,'Grip',409,590)
wave(grip,'x',409,41)
wave(grip,'y',590,10,3,math.pi/2)
wave(grip,'rotation',0,.105,3,.35)
for axis in ['rotation','scaleY']:
    poses=[]
    for f in range(0,361,6):
        a=f*math.tau/120
        dx,dy=137+41*math.sin(a),-54+10*math.cos(a)
        poses.append((f,math.atan2(dy,dx)-1.99 if axis=='rotation' else math.hypot(dx,dy)/181))
    track(arm,axis,poses)
spoon=sprite(grip,'Spoon',(735,655,963,1092),0,0,.64,0,True,(886,806))
spoon.set('scaleX','-.64')
sprite(grip,'Gripping paw',(1120,1684,1334,1870),-29,3,.66,.22)
# Reuse the actual lower pot so the submerged spoon disappears at the lip.
sprite(board,'Front lip',(828,260,1365,588),500,790,.65,lab=True,pivot=(1096.5,371))
for i in range(6):
    bubble=prop('Bubble '+str(i),(128,1611,286,1767),500,675,.2)
    start=i*60
    end=start+58
    x=[538,477,559,506,450,529][i]
    track(bubble,'x',[(start,x),(start+28,x-11),(end,x+8)])
    track(bubble,'y',[(start,685),(end,545-13*(i%3))])
    for axis in ('scaleX','scaleY'):
        track(bubble,axis,[(0,0)]*(start!=0)+[(start,0),(start+12,.13),(end-4,.22+.05*(i%3)),(end,0),(360,0)])
for group in board.iter('Node'):
    group[:]=reversed(group)
board[1:]=reversed(board[1:])
machine=add(board,'StateMachine',name='Brewing',id='0:7')
layer=add(machine,'StateMachineLayer',name='Performance')
add(layer,'AnyState')
add(layer,'ExitState')
add(add(layer,'EntryState'),'StateTransition',stateToId='0:12')
add(layer,'AnimationState',animationId='0:20',id='0:12')
board.append(animation)
import sys
if '--preview' in sys.argv:
    fill=ET.Element('Fill',name='Preview background')
    add(fill,'SolidColor',colorValue='FFFFF7E9')
    board.insert(1,fill)
ET.indent(root)
ET.ElementTree(root).write('scene.rml',encoding='unicode')
