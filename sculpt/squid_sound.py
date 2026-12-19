"""Suction gait and attack. 100% synthesized, no recordings."""
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
import wave
rng=np.random.default_rng(6178)
rate=22050
def voice(name,duration):
 t=np.arange(int(duration*rate))/rate
 sin=np.sin
 def band(lo,hi):
  u=sosfilt(butter(3,[lo,hi],fs=rate,output='sos',btype='band'),rng.standard_normal(len(t)))
  return u/np.std(u)
 def ring(freq):return sin(2*np.pi*np.cumsum(freq)/rate)
 def env(l,d):return np.exp(-((t-l)/d)**2)
 cry=name=='snap'
 f=env(.23,.15)
 n=band(300,1600)
 u=band(130,330)
 if cry:
  s=env(.29,.21)
  p=210+520*s+13*sin(149*t)+3*n
  y=s*(.15*ring(p)+.25*ring(p*.493)+.15*ring(108+42*s)+.08*band(1700,2500))
  y+=.14*env(.09,.09)*u+.13*env(.52,.19)*n+.05*band(55,132)
  y+=.15*env(.56,.08)*ring(110+240*env(.44,.14))
  seq=[.05,.074,.14,.49,.52,.55,.57,.66]
 else:
  y=f*(.078*n+.129*u)+.22*env(.34,.13)*ring(66+25*env(.31,.065))
  y+=.08*env(.39,.09)*band(48,100)
  seq=[.095,.16,.19,.205,.255,.287,.3,.324,.356,.395,.45,.51]
 for x in seq:
  dt=t-x
  h=rng.uniform(128,576)
  y+=rng.uniform(.16,.42)*np.where(dt>=0,np.exp(-np.maximum(dt,0)*87),0)*(ring(h*(1+1.5*env(x+.027,.013)))+.54*n)
 y=np.tanh(y*1.9)*np.minimum(1,t*45)*np.minimum(1,(duration-t)*18)
 with wave.open(str(Path(__file__).resolve().parent.parent/(name+'.wav')),'wb') as wav:
  wav.setparams((1,2,rate,len(t),'NONE','NONE'))
  wav.writeframes((y*29500).astype('<i2').tobytes())
 print(name,'peak',abs(y).max(),'rms',np.mean(y*y)**.5)
voice('rattle',.58)
voice('snap',.81)
