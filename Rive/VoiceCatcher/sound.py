import math,wave,array
rate=44100
out=[0.]*(rate*9//2)
def note(t,f,end,d,v):
 for i in range(int(rate*d)):
  u=i/rate
  a=2*math.pi*(f*u+(end-f)*u*u/(2*d))
  out[int(t*rate)+i]+=v*min(1,u/.008)*(1-u/d)**3*(math.sin(a)+.16*math.sin(2*a))
note(.02,290,920,.56,.22)
for t,f in [(.59,740),(.73,988),(1.17,230),(1.52,490),(1.88,210),(2.08,400),(2.37,520)]:
 note(t,f,f*1.55,.18,.2)
for i,f in enumerate([523.25,659.25,784,1046.5,1318.51,1568]):
 note(2.65+i*.044,f,f,1.12,.14)
note(2.65,260,60,.25,.27)
note(3.44,784,784,.41,.1)
note(3.63,1046,1046,.46,.11)
note(4.15,660,1310,.23,.17)
with wave.open('build/voice.wav','wb') as w:
 w.setparams((1,2,rate,0,'NONE','NONE'))
 w.writeframes(array.array('h',[int(30000*x) for x in out]).tobytes())
