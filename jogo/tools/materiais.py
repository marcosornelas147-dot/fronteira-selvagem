"""Gera materiais periódicos, mapas de relevo e máscaras botânicas originais."""
import numpy as np,random as r,math
from scipy.ndimage import map_coordinates, gaussian_filter
from PIL import Image,ImageDraw,ImageFont
r.seed(47)
rng=np.random.default_rng(47)
def setup(n):
 global N,X,Y
 N=n
 Y,X=np.mgrid[:N,:N].astype('f')/N
def noise(x,y=None,warp=0):
 y=y or x
 return map_coordinates(rng.standard_normal((y,x),dtype='f'),[(Y+warp)*y,X*x],order=1,mode='grid-wrap')
def fb(k=1):
 return sum(noise(k*i)*a for i,a in [(4,1),(8,.8),(16,.58),(32,.43),(64,.34),(128,.26),(256,.18)])
def grain():
 return rng.standard_normal((N,N),dtype='f')
def emit(name,v,c,amp=1,normal=0):
 a=np.clip(v[...,None]*np.array([1,.94,.82])*amp+np.array(c),0,255).astype('uint8')
 Image.fromarray(a).save('art/'+name+'.jpg',quality=93)
 if normal:
  dx,dy=np.gradient(gaussian_filter(v,.75)); a=np.stack([-dy*normal,-dx*normal,dx*0+1],2)
  a/=np.linalg.norm(a,axis=2,keepdims=True)
  Image.fromarray(np.clip((a+1)*127,0,255).astype('uint8')).save('art/'+name+'_n.png')
setup(1024)
warp=.017*noise(5,4)+.004*noise(11)
v=noise(7,150,warp)*14+noise(32,400,warp)*12+6*grain()+fb()*9
v-=40*np.maximum(0,np.cos((Y+warp*.05)*math.tau*8)-.9)*12
v+=np.floor(Y*8)%3*6
emit('tabua',v,(173,137,104),normal=.05)
v=fb()*10+fb(2)*4+grain()*13+noise(16,90,warp)*10+np.round(fb())*3
emit('pedra',v,(199,154,121),normal=.042)
v=fb()*11+noise(500)*19+grain()*12-33*(noise(195)>1.4)
emit('terra',v,(197,156,112),normal=.065)
emit('nuvens',fb()*48,(127,127,127))
setup(2048)
v=grain()*8+fb()*9+noise(800)*9+np.sin((X+Y)*math.tau*425)*5+np.cos((X-Y)*math.tau*339)*5
emit('sarja',v,(202,193,177),normal=.048)
v=fb()*9+noise(700)*18+noise(250)*11+grain()*6
emit('couro',v,(168,117,80),normal=.065)
v=fb()*7+noise(115,985,.03*noise(6))*13+noise(14,199)*6+grain()*5
emit('pelo',v,(193,166,142))
# Bunchgrass, leafy mesquite and dry brush on crossed planes
for i in range(3):
 im=Image.new('RGBA',(512,512)); d=ImageDraw.Draw(im)
 if i==0:
  for j in range(210):
   x=r.gauss(256,48); vx=r.uniform(-1,1); h=r.uniform(140,500)*(1-.5*abs(vx))
   p=[(x+t*t*vx*220,518-t*h) for t in np.linspace(0,1,6)]
   a=r.uniform(.53,1.2); c=tuple(int(y*a) for y in (191,158,88))
   d.polygon(p+[(x+7,y) for x,y in p[-2::-1]],fill=c)
   if j%6==0:d.line(p[-2:],(225,192,110),5)
 else:
  def twig(x,y,angle,length,level):
   ex=x+math.sin(angle)*length; ey=y-math.cos(angle)*length
   d.line((x,y,ex,ey),(68,51,32),max(2,level**2))
   if level>0:
    for v in [-1,0,1]:
     twig(ex,ey,angle+v*r.uniform(.27,.98)+r.uniform(-.17,.17),length*.71,level-1)
   else:
    for j in range(24):
     xx=r.gauss(ex,17); yy=r.gauss(ey,14); b=r.uniform(.57,1.18)*(1.14-yy/1150)
     c=tuple(int(s*b) for s in ( (119,135,68) if i==1 else (156,159,106)))
     d.ellipse((xx,yy,xx+r.uniform(5,19),yy+r.uniform(5,14)),fill=c)
  for a in [-.96,-.45,.1,.56,.98]:twig(256,513,a,151,4)
 im.save('art/'+['capim','folha','salvia'][i]+'.png')
im=Image.new('RGB',(512,512),'#241b16'); d=ImageDraw.Draw(im)
for radius in (224,210):d.ellipse((256-radius,256-radius,256+radius,256+radius),outline='#eec486',width=6)
for i in range(18):
 a=i*math.pi/17;d.line((256+149*math.cos(a),247-149*math.sin(a),256+187*math.cos(a),247-187*math.sin(a)),fill='#dd9746',width=7)
d.ellipse((127,115,385,373),fill='#cf6129')
d.polygon([(60,261),(116,239),(157,216),(180,158),(263,155),(285,231),(326,248),(347,206),(389,214),(408,252),(460,260),(397,380),(250,429),(102,356)],fill='#241b16')
d.text((256,331),'FS',fill='#fce4b4',anchor='mm',font=ImageFont.truetype('art/Rye.ttf',140))
im.save('art/icon.png')
