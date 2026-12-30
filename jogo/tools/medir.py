"""Mede um processo isolado do jogo em Linux, com renderização ligada."""
import subprocess,resource,os,time,sys
a=time.perf_counter()
p=subprocess.Popen(["stdbuf","-oL",os.getenv('JOGO','godot'),'--audio-driver','Dummy','--disable-vsync','--','medir'],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
for s in p.stdout:
 print(s.strip(),flush=True)
 if "PRIMEIRO_QUADRO_MS" in s: print('INICIO_EXTERNO_MS',round((time.perf_counter()-a)*1000),flush=True)
p.wait()
print("RSS_MAX_KiB",resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss)
sys.exit(p.returncode)
