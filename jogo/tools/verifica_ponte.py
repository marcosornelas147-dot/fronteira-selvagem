from pathlib import Path
from struct import unpack
import numpy as np
folder=Path('UnityURP/Assets/Resources')
f=(folder/'vale.bytes').open('rb')
def num(): return unpack('<i',f.read(4))[0]
def label(): return f.read(num()).decode()
n=num()
mesh=0
names={}
winding=[]
materials=set()
tri=0
for i in range(n):
 p=num()
 assert -1<=p<i
 name=label()
 active=f.read(1)
 names[name]=i
 tr=unpack('<10f',f.read(40))
 assert np.isfinite(tr).all()
 msg=label()
 k=num()
 if k<0: continue
 if k==mesh:
  mesh+=1
  nv=num()
  v=np.frombuffer(f.read(nv*32),dtype='<f4').reshape((-1,8))
  ni=num()
  ix=np.frombuffer(f.read(ni*4),dtype='<i4').reshape((-1,3))
  assert np.isfinite(v).all() and ni%3==0 and ix.min()>=0 and ix.max()<nv
  tri+=ni//3
  a,b,c=v[ix.T,:3]
  winding.append((np.cross(b-a,c-a)*v[ix[:,0],3:6]).sum())
 else: assert k<mesh
 tex,col=label(),label()
 assert not tex or list(folder.glob(tex+'.*')),tex
 materials.add((tex,col))
assert not f.read(1)
for stem,count in [('Arma',5),('Montaria',4),('Morador',10),('Cervo',6),('Lei',3)]:
 for i in range(count): assert stem+str(i) in names
for key in ['Nilo','Vigia','Dorso','Corpo','Tiro']: assert key in names
print(n,'nós,',mesh,'malhas,',tri,'triângulos nas malhas únicas,',len(materials),'materiais.')
print('Orientação das faces, sinal positivo',sum(float(x)>0 for x in winding),'negativo',sum(float(x)<0 for x in winding))
