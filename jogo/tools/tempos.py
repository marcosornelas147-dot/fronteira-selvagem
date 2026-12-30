"""Resumo dos tempos de apresentação do SurfaceFlinger em nanossegundos."""
import sys
from statistics import median
def intervals(path):
 rows=open(path).read().splitlines()
 timestamps=[int(s.split()[1]) for s in rows[1:] if len(s.split())==3]
 ts=[x for x in timestamps if 0<x<2**63-1]
 # O maior intervalo corresponde ao tempo entre o splash e a primeira cena.
 delta=[b-a for a,b in zip(ts,ts[1:])]
 if delta and max(delta)>60*10**9:
  ts=ts[1+delta.index(max(delta)):]
  delta=[b-a for a,b in zip(ts,ts[1:])]
 if len(delta)<3: raise ValueError("Amostra insuficiente")
 assert min(delta)>0
 seconds=(ts[-1]-ts[0])*1e-9
 print('Quadros apresentados:',len(ts))
 print('Intervalo em s:',round(seconds,3))
 print('FPS:',round(len(delta)/seconds,4))
 print('Mediana em ms:',round(median(delta)*1e-6,3))
 print('Primeiro e último carimbos:',ts[0],ts[-1])
if __name__=='__main__': intervals(sys.argv[1])
