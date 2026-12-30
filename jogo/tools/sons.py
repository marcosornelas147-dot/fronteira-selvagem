"""Efeitos sem amostras externas."""
import numpy as np, wave
from scipy.signal import butter,sosfilt
rng=np.random.default_rng(713)
sr=24000
def clip(name,dur,pulses,vol=.84):
 t=np.arange(int(dur*sr))/sr
 y=0*t
 for offset,f,decay,amp in pulses:
  x=sosfilt(butter(2,f,fs=sr,output='sos'),rng.normal(size=len(t)))
  x/=np.std(x)
  y+=amp*x*np.exp(-np.abs(t-offset)*decay)*(t>offset)
 if name=='vento':
  y*=np.sin(np.pi*t/dur)**2
 with wave.open('art/'+name+'.wav','w') as w:
  w.setnchannels(1);w.setsampwidth(2);w.setframerate(sr)
  w.writeframes((np.tanh(y)*vol*32767).astype('<i2').tobytes())
for i in range(3):
 clip('tiro'+str(i),1.35,[(0,9300,60,2),(.003,1250-i*240,24-4*i,2.3),(.015,203-i*38,9,1.21),(.164,1654,18,.45),(.31,715,8,.27),(.54,503,6,.13)])
clip('vento',9,[(0,285,.045,.135),(1,888,.56,.092),(4,1138,.491,.062)],.28)
clip('passo',.28,[(0,286,31,.37),(.023,3705,20,.168)],.44)
clip('casco',.32,[(0,584,67,.86),(.074,258,31,.727),(.081,1081,42,.225)],.66)
clip('ferro',.68,[(0,8371,58,.631),(.167,2987,33,.656),(.432,3808,46,.722)],.53)
clip('arco',.63,[(0,2711,27,.39),(.02,900,9,.85)],.54)
