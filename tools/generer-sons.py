#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Eric STOCLET (Stoelabs) <https://stoelabs.fr>
# SPDX-License-Identifier: GPL-3.0-or-later
# Génère le thème sonore Orbite Pulsar par synthèse FM (aucun échantillon externe).
# Usage : python3 generer-sons.py   (crée ./OrbitePulsar ; nécessite numpy)
# Les sons publiés ont ensuite été normalisés avec normaliser-sons.py.
import numpy as np
def space(data,d):
 source=np.array(data,dtype=float).reshape(-1,2)
 tail=1.65 if d>1 else min(1.05,1.65*d)
 n=len(source)+int(R*tail)
 y=np.zeros((n,2))
 t=np.arange(n)/R
 for c in range(2):
  dry=np.pad(source[:,c],(0,n-len(source)))
  wet=np.zeros(n)
  for j,rate in enumerate([.39,.61]):
   delay=.014+.009*j+.0016*np.sin(2*np.pi*rate*t+2.6*c+1.4*j)
   wet+=np.interp(t-delay,t,dry,left=0)*.095
  rng=np.random.default_rng(42+c)
  h=rng.normal(size=n)*np.exp(-6*t/tail)*np.clip((t-.019)*110,0,1)
  h=np.convolve(h,[.1,.23,.34,.23,.1],mode='same')
  h/=np.linalg.norm(h)
  k=1<<(2*n).bit_length()
  verb=np.fft.irfft(np.fft.rfft(dry,k)*np.fft.rfft(h,k),k)[:n]
  y[:,c]=dry+wet+verb*(.235 if d>1 else .095 if d<.2 else .16)
 y*=np.max(np.abs(source))/np.max(np.abs(y))
 return array.array('h',y.round().astype(np.int16).tobytes())
from pathlib import Path
import math as m, wave,array,random
p=Path('OrbitePulsar/stereo')
p.mkdir(parents=True,exist_ok=True)
(p.parent/'index.theme').write_text("""[Sound Theme]
Name=Orbite Pulsar
Comment=Synthèse FM et télémétrie spatiale
Inherits=freedesktop
Directories=stereo
Example=theme-demo

[stereo]
OutputProfile=stereo
""")
R=32000
def save(name,data):
 with wave.open(str(p/(name+'.wav')),'wb') as w:
  w.setparams((2,2,R,0,'NONE',''))
  w.writeframes(data.tobytes())
def synth(name,notes,d=.42,gap=.083,level=.22,bend=.05):
 sin,exp=np.sin,np.exp
 tau=2*np.pi
 big=d>1
 alarm=any(s in name for s in ('warning','error','caution','fail','low'))
 down=notes[-1]<notes[0] or alarm
 link=name.startswith(('device','power','service','network'))
 dur=3.1 if big else d+gap*(len(notes)-1)
 t=np.arange(int(R*dur))/R
 y=np.zeros((len(t),2))
 def layer(x,pan=0):
  y[:,0]+=x*np.sqrt(1-pan)
  y[:,1]+=x*np.sqrt(1+pan)
 def phase(f):return tau/R*np.cumsum(f)
 u=t/dur
 v=1-u if down else u
 arc=sin(np.pi*u)**1.5
 if big:
  for i,f in enumerate([73.42,110,146.83,220,293.66,440,554.36]):
   a=phase(f*(1-.42*exp(-9*v)+.004*sin(12*t+i)))
   layer(arc*(sin(a+1.6*sin(.501*a)*exp(-4*v))+.42*sin(a*1.006))/(1+i*.36),.65*sin(i*4))
  layer(.48*arc*sin(phase(90*2**(4*v)))*(1+.6*sin(phase(4+32*v))),.8*sin(t*3))
  gap=.193
 elif link or name=='trash-empty':
  layer(.68*arc*sin(phase(145*2**(2.65*v))+.8*sin(64*t)),v-.5)
  layer(.52*arc*sin(phase(68+110*v)))
 elif alarm:
  layer(.66*arc*np.tanh(2*sin(phase(114+17*sin(37*t))))*(.7+.3*sin(57*t)))
 for j,n in enumerate(notes):
  z=np.maximum(t-j*gap-(.62 if big else 0),0)
  f=293.665*2**(n/12)
  a=phase(f*(1+(.74 if down else -.47)*exp(-z/(.08 if link else .023))))
  env=(1-exp(-z/.003))*exp(-z*5/d)
  mod=(2.7 if alarm else 1.65)*exp(-z*22)
  layer(env*(sin(a+mod*sin(a*1.414))+.36*sin(.5*a+.6*sin(2.01*a))+.14*sin(2.005*a)),.46*sin(4*j))
 if d>.2 and not alarm:
  for k in range(5 if big else 3):
   z=np.maximum(t-(.49*dur+k*.026),0)
   layer(.22*sin(tau*(1174+147*((3*k+len(name))%5))*z)*sin(np.pi*np.minimum(1,z/.021))**2,(-1)**k*.65)
 y*=np.minimum(1,(dur-t)/.018)[:,None]
 out=array.array('h',np.round(y*32767*level/np.max(abs(y))).astype(np.int16).tobytes())
 save(name,space(out,d))
spec={
'desktop-login':([-12,0,7,14,16,19],1.85,.158,.24,-.12),
'desktop-logout':([19,14,7,0,-12],1.48,.15,.21,.12),
'device-added':([4,12],.36,.08,.19,-.16),'device-removed':([12,4],.36,.08,.19,.16),
'power-plug':([-5,2,7],.45,.065,.22,-.28),'power-unplug':([7,2,-5],.45,.065,.22,.28),
'battery-low':([7,1],.6,.24,.29),'battery-caution':([8,2,8,2],.54,.18,.33),'battery-full':([7,14,19],.54),
'audio-volume-change':([12],.095,0,.105,.36),'bell':([14],.29,0,.16),
'trash-empty':([19,14,7,4,0,-12],.24,.037,.19,.55),
'dialog-information':([7,14],.46),'dialog-warning':([9,3],.48,.14,.26),'dialog-question':([2,9,14],.42,.105,.2,-.18),
'dialog-error':([0,-6],.44,.125,.27),'dialog-error-serious':([0,-6,-12],.54,.14,.29),'dialog-error-critical':([3,-3,3,-9],.56,.155,.33),
'message-new-instant':([12,19],.31,.059,.17),'message-new-email':([7,16,14],.51),
'outcome-success':([0,7,12],.49),'alarm-clock-elapsed':([12,16,19]*3,.46,.19,.31),
'phone-incoming-call':([0,7,14,19,16,14]*2,.74,.19,.27)}
names={f.stem for folder in ('ocean','oxygen','freedesktop') for f in Path('/usr/share/sounds',folder,'stereo').glob('*') if f.suffix in ('.oga','.ogg','.wav') and not f.stem.startswith(('audio-channel','audio-test','theme-demo'))}
demo=array.array('h')
for i,name in enumerate(sorted(names)):
 small=name.startswith(('window-','button','completion'))
 down=any(a in name for a in 'lost error fail problem loser close minimized logout out busy'.split())
 n=[0,2,4,7,9,12,14][i%7]
 synth(name,*spec.get(name,([n,n+(-5 if down else 7)],.16 if small else .39,.044 if small else .094,.12 if small else .2,.17 if down else -.09)))
for name in 'desktop-login audio-volume-change device-added device-removed message-new-instant message-new-email trash-empty dialog-warning dialog-error-critical power-plug desktop-logout'.split():
 with wave.open(str(p/(name+'.wav'))) as w: demo.frombytes(w.readframes(w.getnframes()))
 demo.extend([0]*int(.34*R*2))
save('theme-demo',demo)
print(len(names),len(demo)/R/2)
