extends "res://oficina.gd"
var root
var sky_mat
var water
var sun
var env
var lamp
var fire
var moinho
var sectors={}
var sector_pool=[]
var modelos=[]
var flora=[]
var last_cell=Vector2i(999,999)
var qualidade=1
var nomes=["HOTEL  ASTRO","BANCO","BOTAS  &  FIOS","FERRARIA","ARMAZÉM","ESTÁBULO","ARMAS","CORREIO","XERIFE","CANTINA"]
var locais=[]
var cabanas=[]
const CAMP=Vector3(10,0,-46)
const RIO=Vector3(1,0,-87)
const MINA=Vector3(-62,0,-55)

func y_at(x,z):
	var d=smoothstep(30,74,max(abs(x)*1.71,abs(z)))
	var h=(sin(x*.094)*1.44+sin(z*.143)*.99+sin(x*.201+z*.071)*.5+cos(z*.053)*.76)*d
	return lerp(h,-2.1,1.-smoothstep(6.,14.,abs(z+95))) if abs(z+95)<14 else h

func ground(x,z):
	return Vector3(x,y_at(x,z),z)

func world(g):
	root=g
	seed(7131)
	var bg=WorldEnvironment.new()
	env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	sky_mat=ShaderMaterial.new()
	sky_mat.shader=preload("res://ceu.gdshader")
	sky_mat.set_shader_parameter("ruido",preload("res://art/nuvens.jpg"))
	env.sky.sky_material=sky_mat
	env.sky.radiance_size=Sky.RADIANCE_SIZE_32
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b4c4da")
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled=true
	env.fog_density=.0043
	env.fog_sky_affect=0
	env.fog_light_color=Color("f9cfab")
	env.adjustment_enabled=true
	env.adjustment_contrast=1.07
	env.adjustment_saturation=1.01
	bg.environment=env
	root.add_child(bg)
	sun=DirectionalLight3D.new()
	root.add_child(sun)
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance=48
	sun.shadow_bias=.05
	sun.shadow_normal_bias=1.3
	sun.shadow_opacity=.85
	var groundmesh=PlaneMesh.new()
	groundmesh.size=Vector2(510,510)
	groundmesh.subdivide_width=254
	groundmesh.subdivide_depth=254
	var ar=groundmesh.get_mesh_arrays()
	var vv=ar[Mesh.ARRAY_VERTEX]
	var nn=ar[Mesh.ARRAY_NORMAL]
	for i in vv.size():
		var x=vv[i].x
		var z=vv[i].z
		vv[i].y=y_at(x,z)
		nn[i]=Vector3(y_at(x-.5,z)-y_at(x+.5,z),1,y_at(x,z-.5)-y_at(x,z+.5)).normalized()
	ar[Mesh.ARRAY_VERTEX]=vv
	ar[Mesh.ARRAY_NORMAL]=nn
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,ar)
	var soil=put(root,O,mesh,null)
	var sm=ShaderMaterial.new()
	sm.shader=preload("res://solo.gdshader")
	sm.set_shader_parameter("terra",preload("res://art/terra.jpg"))
	sm.set_shader_parameter("relevo",preload("res://art/terra_n.png"))
	sm.set_shader_parameter("ruido",preload("res://art/nuvens.jpg"))
	soil.material_override=sm
	soil.cast_shadow=0
	var rio=PlaneMesh.new()
	rio.size=Vector2(500,23)
	water=ShaderMaterial.new()
	water.shader=preload("res://agua.gdshader")
	water.set_shader_parameter("ruido",preload("res://art/nuvens.jpg"))
	rio.material=water
	put(root,Vector3(0,-.94,-95),rio,null)
	for j in 67:
		var a=j*TAU/67
		var dist=randf_range(185,250)
		var h=randf_range(22,71)
		var w=randf_range(19,48)
		if j<3: h=[62.,42.,54.][j]
		var b=loft(root,Vector3(sin(a)*dist,-8,-cos(a)*dist),[[0,1.52,1.4],[.24,1.11,1.04],[.43,.88,.82],[.459,.743,.74],[.51,.754,.75],[.53,.666,.67],[.836,.64,.655],[.86,.59,.587],[.932,.56,.584],[.97,.541,.579],[1.,.479,.501],[1.01,.001,.001]],["b77354","cf9071","cd7650","a9664d"][j%4],"pedra",32,"rocha")
		b.scale=Vector3(w,h,w)
		b.cast_shadow=0
	for i in 10:
		var side=1 if i>=5 else -1
		var z=20-(i%5)*11
		locais.append(Vector3(5.5*side,0,z))
		house(Vector3(11.3*side,0,z),-side,i)
	extras()
	bosque()
	stream(Vector3(0,0,22))

func light(hour,rain,t):
	var a=(hour-6)*PI/12.
	var day=smoothstep(-.19,.21,sin(a))
	var dir=Vector3(cos(a)*.83,sin(a),.43).normalized()
	sky_mat.set_shader_parameter("sol",dir)
	sky_mat.set_shader_parameter("dia",day)
	water.set_shader_parameter("dia",day)
	sky_mat.set_shader_parameter("chuva",rain)
	env.ambient_light_energy=.24+day*.45
	env.fog_light_color=Color("354569").lerp(Color("f4ceb5").lerp(Color("97a9ad"),rain),day)
	env.fog_density=.0038+rain*.021
	sun.look_at(-Vector3(dir.x,max(.08,abs(dir.y)),dir.z))
	sun.light_color=Color("8eb7ed").lerp(Color("ffb676").lerp(Color("fff0d6"),maxf(0,dir.y)),day)
	sun.light_energy=(.19+.756*day)*(1.-.62*rain)
	lamp.light_energy=3.1+.41*sin(t*16)
	fire.scale.y=1+sin(t*11)*.17
	moinho.rotation.z=t*.33

func barrel(par,p):
	var c="a97950"
	loft(par,p,[[0,.295,.295],[.18,.322,.322],[.48,.359,.359],[.74,.326,.326],[.94,.295,.295],[.943,.001,.001]],c,"tabua",16)
	for i in [.091,.27,.682,.859]:
		rod(par,p+Vector3(0,i,0),p+Vector3(0,i+.042,0),.326 if i<.12 or i>.8 else .351,FERRO,"metal",-1,16)

func house(p,side,id):
	var a=group(root,p)
	a.rotation.y=side*PI/2
	cabanas.append(Rect2(p.x-4.1,p.z-4.52,8.2,9.04))
	var c=["c28d64","d3b796","75998e","a97854","b65e43","b06348","83979a","b99875","b4ad92","a35234"][id]
	var d="664636"
	var trim=["e2bd8d","e5c792","daae7b","7c533a"][id%4]
	var h=6.55 if id in [0,1,6,9] else 3.7
	box(a,Vector3(0,h/2,0),Vector3(8.72,h,7.87),d,"tabua")
	for j in int((h+.8)/.26):
		box(a,Vector3(0,.15+j*.26,3.956),Vector3(8.77,.249,.119),c,"tabua")
	for i in [-1,1]:
		box(a,Vector3(i*2.27,h+.187,0),Vector3(4.97,.136,8.5),d,"tabua",Vector3(0,0,-.166*i))
		box(a,Vector3(4.34*i,(h+.86)*.5,4.057),Vector3(.155,h+.86,.18),trim,"tabua")
		for j in 5: box(a,Vector3(i*4.398,h*.49,j*1.87-3.7),Vector3(.136,h,.162),d,"tabua")
	for k in range(2 if h>5 else 1):
		var y=k*3.
		box(a,Vector3(0,y+.27,4.77),Vector3(9.13,.251,2.15),d,"tabua")
		box(a,Vector3(0,y+3.12,4.88),Vector3(9.25,.167,2.46),d,"tabua",Vector3(.105,0,0))
		for i in [-4.22,-1.22,1.22,4.22]:
			box(a,Vector3(i,1.71+y,5.61),Vector3(.157,2.91,.157),trim,"tabua")
			for j in [-1,1]: rod(a,Vector3(i,2.43+y,5.61),Vector3(i+.55*j,3+y,5.61),.062,d,"tabua")
		for i in [-1,0,1]:
			var x=i*2.624
			var l=1.541 if i!=0 else 2.28
			box(a,Vector3(x,2.62+y-l*.5,4.076),Vector3(1.682,l,.128),trim,"tabua")
			box(a,Vector3(x,2.62+y-l*.5,4.16),Vector3(1.469,l-.122,.072),("2c3637" if i else d),"tabua" if not i else "")
			for j in [-.349,.349]: box(a,Vector3(x+j,2.62+y-l*.5,4.212),Vector3(.044,l,.054),trim,"tabua")
			box(a,Vector3(x,2.62+y-l*.5,4.217),Vector3(1.57,.043,.071),trim,"tabua")
			box(a,Vector3(x,2.62+y-l,4.183),Vector3(1.83,.089,.27),d,"tabua")
		if k>0:
			for j in 36: box(a,Vector3(-4.12+.237*j,3.773,5.651),Vector3(.052,.828,.052),trim,"tabua")
			box(a,Vector3(0,4.206,5.651),Vector3(8.7,.095,.143),d,"tabua")
	box(a,Vector3(0,.089,6.041),Vector3(3.54,.212,.483),d,"tabua")
	box(a,Vector3(0,h+.148,4.23),Vector3(8.18,1.116,.231),"432c20","tabua")
	for i in [-1,1]:
		box(a,Vector3(0,h+.148+i*.551,4.387),Vector3(8.24,.061,.053),trim,"tabua")
		box(a,Vector3(i*4.09,h+.148,4.387),Vector3(.065,1.104,.053),trim,"tabua")
	signboard(a,Vector3(0,h+.16,4.38),nomes[id],7.91,1.076)
	box(a,Vector3(0,h+.88,4.08),Vector3(9.26,.193,.57),trim,"tabua")
	box(a,Vector3(-2.86,h+.32,-1.67),Vector3(.71,2.48,.71),d,"pedra")
	barrel(a,Vector3(3.58,.41,4.92))
	if id%2==0: barrel(a,Vector3(2.823,.41,4.91))
	for j in 2:
		box(a,Vector3(-3.227-j*.139,.714+j*.635,4.96),Vector3(.844,.61,.692),trim,"tabua",Vector3(0,j*.417,0))
	rod(a,Vector3(1.23,2.726,5.625),Vector3(1.231,2.724,6.224),.031,FERRO)
	rod(a,Vector3(1.232,2.25,6.144),Vector3(1.232,2.675,6.144),.132,FERRO,"metal")
	rod(a,Vector3(1.232,2.316,6.144),Vector3(1.232,2.552,6.144),.139,"ffbd65","luz")
	bake(a)
	sombra(a,12,14)

func extras():
	var props=group(root)
	for z in [-31,-14,3,20,37]:
		var p=Vector3(-4.98,0,z)
		rod(props,p,p+Vector3(0,7.4,0),.132,"705343","tabua",.092)
		for j in [6.52,7.11]:
			box(props,p+Vector3(0,j,0),Vector3(2.25,.095,.112),"68442c","tabua")
			for k in [-.92,.92]:
				var q=p+Vector3(k,j,0)
				rod(props,q,q+Vector3(0,.167,0),.056,FERRO)
				if z<37:
					for m in 8:
						rod(props,q+Vector3(0,.167-.59*sin(m*PI/8),m*17./8),q+Vector3(0,.167-.59*sin((m+1)*PI/8),(m+1)*17./8),.016,PRETO,"",-.1,5)
	for x in [-6,6]:
		for z in [-35,34]:
			for j in 7:
				var p=Vector3(x,0,z+j*2.1)
				rod(props,p,p+Vector3(0,1.293,0),.087,"82573a","tabua")
				if j<6:
					for h in [.52,1.071]: box(props,p+Vector3(0,h,1.05),Vector3(.131,.14,2.19),"caac86","tabua")
	var wind=ground(7,-33)
	for i in [-1,1]:
		for j in [-1,1]:
			rod(props,wind+Vector3(1.31*i,0,1.31*j),wind+Vector3(.325*i,8.5,.325*j),.083,"69432c","tabua")
		for k in 4:
			rod(props,wind+Vector3(1.28*i*(1-k*.19),k*2,1.2-.22*k),wind+Vector3(-1.28*i*(1-(k+1)*.19),k*2+2,1-.22*k),.038,"69432c","tabua")
	moinho=group(root,wind+Vector3(0,8.1,.52))
	for i in 16:
		var b=TAU*i/16
		box(moinho,Vector3(cos(b)*1.724,sin(b)*1.724,0),Vector3(1.453,.379,.061),"ad8971","metal",Vector3(.44,0,b))
		rod(moinho,O,Vector3(cos(b),sin(b),0)*1.45,.028,FERRO)
	bake(moinho)
	var m=ground(MINA.x,MINA.z)
	for j in [-1,1]:
		box(props,m+Vector3(j*1.89,1.8,0),Vector3(.43,4,.77),"74492f","tabua")
		ball(props,m+Vector3(j*4,0,-2),Vector3(6,8,9),"ab785e","pedra")
	box(props,m+Vector3(0,3.94,0),Vector3(4.62,.524,.98),"74492f","tabua")
	box(props,m+Vector3(0,1.49,-.47),Vector3(3.894,4.34,.12),"1d1511")
	signboard(props,m+Vector3(0,3.95,.504),"MINA  SECA",4,.5)
	var p=ground(CAMP.x,CAMP.z)
	for j in [-1,1]:
		box(props,p+Vector3(3+j*.817,.87,-1),Vector3(.08,2.646,3.64),"d6b986","sarja",Vector3(0,0,j*.692))
		rod(props,p+Vector3(3,0,-1+1.8*j),p+Vector3(3,2.23,-1+1.8*j),.05,PRETO)
		rod(props,p+Vector3(-1.34,.195,j*1.572),p+Vector3(1.34,.195,j*1.572),.203,"986142","tabua")
	fire=group(root,p)
	for i in 12:
		var r=Vector3(sin(i*.524),0,cos(i*.524))
		ball(props,p+r*.62,Vector3(.413,.391,.33),"887669","pedra")
		ball(fire,r*.25+Vector3(0,.216,0),Vector3(.22,randf_range(.45,.93),.221),"ff6714" if i%3 else "ffba45","luz",r*.32)
	lamp=OmniLight3D.new()
	root.add_child(lamp)
	lamp.position=p+Vector3(0,.798,0)
	lamp.light_color=Color("ff9231")
	lamp.omni_range=8
	bake(props)

func bosque():
	for k in ["capim","salvia","folha"]:
		var mesh=QuadMesh.new()
		mesh.material=mat("ffffff",k)
		mesh.center_offset=Vector3(0,.5,0)
		flora.append(mesh)
	var pedra=SphereMesh.new()
	pedra.radial_segments=8
	pedra.rings=4
	pedra.material=mat("ab886b","pedra")
	flora.append(pedra)
	var trunks=group(root)
	var leaves=[]
	for i in 276:
		var x=randf_range(-153,153)
		var z=randf_range(-146,120)
		if i<31:
			x=[-1,1][i%2]*randf_range(7,37)
			z=randf_range(-78,-34)
		if abs(x)<6 or (abs(x)<18 and abs(z)<31) or abs(z+95)<11: continue
		var p=ground(x,z)
		var ht=randf_range(3.8,8.3)
		if x< -24 and z> -58:
			rod(trunks,p,p+Vector3(0,ht*.66,0),.181,"628255","pelo",.103)
			for signum in [-1,1]:
				var u=p+Vector3(0,ht*randf_range(.21,.39),0)
				var v=u+Vector3(signum*.58,.205,0)
				rod(trunks,u,v,.125,"607447","pelo")
				rod(trunks,v,v+Vector3(0,1.04,0),.121,"607447","pelo",.091)
			continue
		rod(trunks,p-Vector3(0,.276,0),p+Vector3(.3,ht*.814,0),ht*.04,"725143","tabua",.083,8)
		for j in 5:
			var t=j*TAU*.2
			var end=p+Vector3(sin(t)*ht*.231,ht*randf_range(.534,.787),cos(t)*ht*.229)
			rod(trunks,p+Vector3(.14,ht*.321,0),end,.121,"66442d","tabua",.05,6)
			for offset in [0,1.57]:
				leaves.append(Transform3D(Basis.from_euler(Vector3(randf_range(-.536,.536),t+offset,0)).scaled_local(Vector3(ht*.694,ht*.54,1)),end-Vector3(0,ht*.163,0)))
	bake(trunks)
	scatter(root,2,leaves)

func scatter(par,k,items):
	if items.is_empty(): return
	var node=MultiMeshInstance3D.new()
	par.add_child(node)
	node.multimesh=MultiMesh.new()
	var mm=node.multimesh
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=flora[k]
	mm.instance_count=items.size()
	for i in items.size(): mm.set_instance_transform(i,items[i])
	if k!=2: node.cast_shadow=0

func stream(p):
	var cell=Vector2i(floor(p.x/32),floor(p.z/32))
	if cell==last_cell: return
	last_cell=cell
	var radius=[1,2,2,3][qualidade]
	for key in sectors.keys():
		if max(abs(key.x-cell.x),abs(key.y-cell.y))>radius:
			sectors[key].queue_free()
			sectors.erase(key)
	for x in range(cell.x-radius,cell.x+radius+1):
		for z in range(cell.y-radius,cell.y+radius+1):
			var key=Vector2i(x,z)
			if sectors.has(key): continue
			var rng=RandomNumberGenerator.new()
			rng.seed=hash(key)
			var sets=[[],[],[],[]]
			for i in [145,246,367,498][qualidade]:
				var xx=32*x+rng.randf_range(0,32)
				var zz=32*z+rng.randf_range(0,32)
				var k=0 if i%5 else 1
				if i%4==1: k=3
				if abs(xx)<4.21 and abs(zz)<42 and (k!=3 or i%3): continue
				if abs(xx)<4.1 and k!=3: continue
				var ht=rng.randf_range(.2,.67) if k==0 else rng.randf_range(.38,1.226)
				if k==3: ht=rng.randf_range(.063,.318)
				if abs(xx)<6: ht*=.53
				var v=ground(xx,zz)-Vector3(0,.031,0)
				var angle=rng.randf()*TAU
				for j in (1 if k==3 else 2):
					var b=Basis(Vector3.UP,angle+PI*.5*j).scaled_local(Vector3(ht*1.13,ht*(.61 if k==3 else 1.),ht))
					sets[k].append(Transform3D(b,v))
			var node=group(root)
			sectors[key]=node
			for k in [0,1,3]: scatter(node,k,sets[k])
