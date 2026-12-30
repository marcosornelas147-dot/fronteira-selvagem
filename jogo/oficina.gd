extends RefCounted
# Todas as peças são modeladas em metros, com frente em -Z.
const O = Vector3.ZERO
const FERRO = "393432"
const LATAO = "e3ae62"
const PRETO = "291e19"
var mats = {}
var forms = {}
var rye = preload("res://art/Rye.ttf")
func mat(col, tipo=""):
	var key = str(col)+tipo
	if mats.has(key): return mats[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = Color(col)
	m.roughness = .88
	if tipo in ["tabua","pedra","sarja","couro","pelo","terra"]:
		m.albedo_texture = load("res://art/"+tipo+".jpg")
		if tipo != "pelo":
			m.normal_enabled = true
			m.normal_texture = load("res://art/"+tipo+"_n.png")
			m.normal_scale = .69
		if tipo == "couro": m.roughness = .53
	elif tipo in ["capim","folha","salvia"]:
		m.albedo_texture = load("res://art/"+tipo+".png")
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = .44
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	elif tipo == "metal":
		m.metallic = .67
		m.roughness = .33
	elif tipo == "luz":
		m.emission_enabled = true
		m.emission = Color(col)
		m.emission_energy_multiplier = 1.75
	mats[key] = m
	return m

func group(par,p=O,n=""):
	var a=Node3D.new()
	par.add_child(a)
	a.position=p
	if n: a.name=n
	return a

func put(par,p,mesh,c,t=""):
	var a=MeshInstance3D.new()
	a.mesh=mesh
	if c: a.material_override=mat(c,t)
	par.add_child(a)
	a.position=p
	return a

func box(par,p,size,c,t="",rot=O):
	if not forms.has("b"): forms.b=BoxMesh.new()
	var a=put(par,p,forms.b,c,t)
	a.scale=size
	a.rotation=rot
	return a

func ball(par,p,size,c,t="",rot=O):
	if not forms.has("s"):
		var f=SphereMesh.new()
		f.radial_segments=14
		f.rings=8
		forms.s=f
	var a=put(par,p,forms.s,c,t)
	a.scale=size
	a.rotation=rot
	return a

func rod(par,p,q,r,c,t="",r2=-1.0,seg=10):
	var k=str(r2/r if r2>=0 else 1.0,"-",seg)
	if not forms.has(k):
		var f=CylinderMesh.new()
		f.height=1.0
		f.bottom_radius=1.0
		f.top_radius=r2/r if r2>=0 else 1.0
		f.radial_segments=seg
		f.rings=1
		forms[k]=f
	var a=put(par,(p+q)*.5,forms[k],c,t)
	a.quaternion=Quaternion(Vector3.UP,(q-p).normalized())
	a.scale=Vector3(r,p.distance_to(q),r)
	return a

# Perfis elípticos para anatomia, botas, chapéus e formações de arenito.
func loft(par,p,rows,c,t="",n=22,kind=""):
	var s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in rows.size():
		var row=rows[j]
		for i in n+1:
			var a=TAU*i/n
			var u=cos(a)
			var w=sin(a)
			var y=float(row[0])
			var r=1.0
			if kind=="aba": y+=.045*u*u-.018*w+.008*sin(4*a)
			if kind=="rocha":
				r+=.11*sin(a*5)+.079*cos(a*11)+.035*cos(a*19+y*2)
				y+=.028*sin(a*7)
			if kind=="dobra": r+=.032*sin(7*a+j*1.4)+.012*sin(4*a-j)
			s.set_uv(Vector2(float(i)/n,float(j)/(rows.size()-1))* (Vector2(6,3) if kind=="rocha" else Vector2.ONE))
			s.add_vertex(Vector3(u*row[1]*r+(row[4] if row.size()>4 else 0),y,w*row[2]*r+(row[3] if row.size()>3 else 0)))
			if i>0 and j>0:
				var b=j*(n+1)+i
				for k in [b-n-2,b-n-1,b,b-n-2,b,b-1]: s.add_index(k)
	s.generate_normals()
	s.generate_tangents()
	return put(par,p,s.commit(),c,t)

func signboard(par,p,message,w,h,color="fff0c2"):
	var a=Label3D.new()
	a.font=rye
	a.text=message
	a.font_size=76
	a.modulate=Color(color)
	a.outline_size=5
	a.shaded=true
	a.pixel_size=min(h/100.0,w/rye.get_string_size(message,0,-1,76).x)
	par.add_child(a)
	a.position=p
	return a

# Agrupa partes rígidas de um mesmo material em uma superfície.
func bake(par):
	var batches={}
	for a in par.get_children():
		if not a is MeshInstance3D or not a.material_override: continue
		var m=a.material_override
		if not batches.has(m):
			batches[m]=SurfaceTool.new()
			batches[m].begin(Mesh.PRIMITIVE_TRIANGLES)
		batches[m].append_from(a.mesh,0,a.transform)
		a.free()
	for m in batches:
		batches[m].set_material(m)
		put(par,O,batches[m].commit(),null)

func sombra(par,w,d):
	if not mats.has("sombra"):
		var m=StandardMaterial3D.new()
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		var g=GradientTexture2D.new()
		g.fill=GradientTexture2D.FILL_RADIAL
		g.fill_from=Vector2(.5,.5)
		g.fill_to=Vector2(.5,1)
		g.gradient=Gradient.new()
		g.gradient.colors=PackedColorArray([Color(.074,.036,.02,.77),Color(.09,.048,.03,0)])
		m.albedo_texture=g
		mats.sombra=m
	var mesh=PlaneMesh.new()
	mesh.size=Vector2(w,d)
	mesh.material=mats.sombra
	var a=put(par,Vector3(0,.025,0),mesh,null)
	a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return a

func human(par,p,idx):
	var a=group(par,p)
	var trunk=group(a,Vector3(0,.92,0),"Corpo")
	var skin=["bd7750","9f5f3e","cb9168","935433","d79d74"][idx%5]
	var shirt=["486279","ad7557","d4b680","867161","92614b","5e7676","77504c"][idx%7]
	var vest=["503b34","724932","464c4a","755238","665445","422c22"][idx%6]
	var pants=["414149","675448","3f4855"][idx%3]
	var hat=["654633","482e20","c19a6a","342d29","aa754a"][idx%5]
	var scarf=["b82516","d8a351","3e5355","894130"][idx%4]
	var head=group(trunk,Vector3(0,.615,0),"Cabeca")
	loft(trunk,O,[[-.085,.175,.122],[.02,.184,.138],[.115,.177,.125],[.235,.204,.14],[.369,.226,.15,-.012],[.455,.231,.123],[.492,.16,.107],[.514,.094,.09]],vest,"sarja",28,"dobra")
	for side in [-1,1]:
		rod(trunk,Vector3(.017*side,.07,-.13),Vector3(.025*side,.435,-.152),.012,PRETO)
		for j in 5: ball(trunk,Vector3(.038*side,.39-.064*j,-.151+.006*j),Vector3(.018,.018,.012),LATAO,"metal")
		box(trunk,Vector3(.115*side,.193,-.119),Vector3(.104,.016,.018),hat,"couro",Vector3(0,-side*.43,0))
	# Cartucheira em diagonal, cinto, presilha e coldre
	loft(trunk,O,[[-.014,.198,.149],[.052,.198,.149]],"6b4533","couro")
	box(trunk,Vector3(0,.025,-.153),Vector3(.092,.06,.018),LATAO,"metal")
	box(trunk,Vector3(.148,.015,.129),Vector3(.12,.094,.064),hat,"couro",Vector3(0,.6,0))
	for back in [1,-1]:
		rod(trunk,Vector3(-.139,.029,back*.097),Vector3(.15,.489,back*.095),.037,"79432b","couro")
		for j in 11:
			var x=-.137+.026*j
			var b=Vector3(x,.086+.038*j,back*(.161-x*x*2.25))
			rod(trunk,b-Vector3(.027,-.018,0),b+Vector3(.027,-.018,0),.0115,LATAO,"metal",.010)
			rod(trunk,b-Vector3(.014,-.009,0),b+Vector3(.014,-.009,0),.013,"774730","couro")
	rod(trunk,Vector3(.2,-.135,.02),Vector3(.2,.016,0),.042,"693c27","couro",.073)
	rod(trunk,Vector3(.2,.008,0),Vector3(.19,.107,.054),.027,PRETO,"tabua")
	rod(trunk,Vector3(0,.475,0),Vector3(0,.63,0),.079,skin)
	loft(trunk,O,[[.445,.124,.115],[.465,.165,.125],[.486,.133,.117],[.51,.14,.119],[.53,.107,.096]],scarf,"sarja",23,"dobra")
	# pontas do lenço
	for i in [-1,1]:
		rod(trunk,Vector3(i*.012,.487,.122),Vector3(i*.078,.327,.169),.045,scarf,"sarja",.005)
	loft(head,O,[[-.08,.05,.057,-.035],[-.044,.089,.093,-.019],[.009,.098,.111,-.005],[.069,.107,.118],[.124,.105,.113],[.185,.075,.08],[.202,.01,.01]],skin)
	ball(head,Vector3(0,.085,.057),Vector3(.224,.255,.16),PRETO,"pelo")
	ball(head,Vector3(0,-.036,-.049),Vector3(.188,.132,.156),"422e22","pelo")
	ball(head,Vector3(0,.024,-.117),Vector3(.036,.073,.051),skin)
	for i in [-1,1]:
		ball(head,Vector3(i*.103,.014,.006),Vector3(.036,.067,.049),skin)
		ball(head,Vector3(i*.042,.044,-.106),Vector3(.032,.012,.014),PRETO)
		rod(head,Vector3(i*.016,.063,-.115),Vector3(i*.071,.072,-.092),.009,PRETO)
		for j in 6: ball(head,Vector3(i*(.094-j*.012),.012,.04+j*.014),Vector3(.034,.118+.02*sin(j),.041),PRETO,"pelo")
	loft(head,Vector3(0,.096,0),[[0,.118,.144],[-.017,.24,.255],[-.012,.253,.262],[.001,.254,.262],[.006,.239,.251],[.015,.126,.139]],hat,"couro",44,"aba")
	loft(head,Vector3(0,.1,0),[[0,.135,.151],[.054,.13,.147],[.125,.112,.127],[.145,.104,.114],[.15,.082,.093],[.125,.048,.066],[.124,.001,.001]],hat,"couro",34)
	loft(head,Vector3(0,.1,0),[[.016,.139,.156],[.047,.135,.152]],PRETO,"couro")
	for j in 14: ball(head,Vector3(.136*sin(j*.449),.031,.155*cos(j*.449)),Vector3(.015,.015,.015),LATAO,"metal")
	for i in [-1,1]:
		var leg=group(a,Vector3(.103*i,.92,0),"Perna"+str(i))
		loft(leg,O,[[-.445,.077,.084],[-.403,.089,.09],[-.36,.083,.09],[-.217,.094,.102],[-.094,.106,.124],[.014,.091,.11]],pants,"sarja",18,"dobra")
		var calf=group(leg,Vector3(0,-.419,0),"Canela")
		loft(calf,O,[[-.26,.072,.083],[-.178,.089,.094],[-.096,.081,.092],[-.036,.09,.099],[.014,.081,.093]],pants,"sarja",16,"dobra")
		loft(calf,O,[[-.457,.071,.085],[-.373,.066,.075],[-.32,.073,.08],[-.18,.086,.091],[-.159,.094,.099],[-.136,.092,.099]],PRETO,"couro",18)
		ball(calf,Vector3(0,-.431,-.067),Vector3(.151,.126,.307),"513123","couro")
		box(calf,Vector3(0,-.482,.015),Vector3(.122,.038,.125),PRETO)
		rod(calf,Vector3(0,-.385,.055),Vector3(0,-.402,.115),.012,LATAO,"metal")
		var arm=group(trunk,Vector3(i*.215,.43,0),"Braco"+str(i))
		loft(arm,O,[[-.315,.066,.068],[-.256,.077,.078],[-.217,.071,.076],[-.15,.08,.085],[-.034,.09,.092],[.015,.081,.081],[.048,.057,.061],[.068,.005,.006]],shirt,"sarja",18,"dobra")
		var fore=group(arm,Vector3(0,-.284,0),"Pulso")
		loft(fore,O,[[-.258,.052,.052],[-.189,.063,.064],[-.144,.06,.066],[-.114,.067,.068],[-.07,.074,.074],[.015,.065,.076]],shirt,"sarja",16,"dobra")
		rod(fore,Vector3(0,-.247,0),Vector3(0,-.156,0),.053,"603e29","couro",.067)
		ball(fore,Vector3(0,-.291,0),Vector3(.107,.157,.114),"764b33","couro")
		for part in [leg,calf,arm,fore]: bake(part)
	bake(trunk)
	bake(head)
	sombra(a,1.15,.83).name="Contato"
	return a

func horse(par,p,idx,wild=false):
	var a=group(par,p)
	var coat=["b45d32","eee3cd","523e38","d99c61","bf8556"][idx]
	var main=group(a,Vector3(0,1.15,0),"Dorso")
	# linha dorsal em Z
	loft(main,O,[[-.89,.04,.07,.018],[-.78,.245,.285,.008],[-.56,.344,.392,.047],[-.32,.363,.387,.006],[-.05,.387,.367,-.028],[.28,.368,.344,-.002],[.56,.355,.385,.033],[.72,.296,.328,.052],[.825,.161,.221,.05],[.88,.01,.01,.036]],coat,"pelo",30).rotation.x=PI*.5
	var neck=group(main,Vector3(0,.09,-.56),"Pescoco")
	loft(neck,O,[[-.23,.196,.213],[.03,.251,.351,-.035],[.241,.187,.305,-.103],[.445,.146,.249,-.19],[.63,.121,.18,-.263],[.729,.077,.119,-.307]],coat,"pelo")
	if not wild:
		for j in 25:
			ball(neck,Vector3(-.069,.13+j*.023,.194-j*.014),Vector3(.145,.33,.074),PRETO,"pelo",Vector3(.33,0,-.42))
	var h=group(neck,Vector3(0,.634,-.369))
	h.rotation.x=.69
	ball(h,Vector3(0,.006,-.036),Vector3(.295,.381,.34),coat,"pelo")
	loft(h,O,[[-.456,.078,.071,-.157],[-.419,.117,.132,-.147],[-.319,.116,.136,-.132],[-.213,.096,.121,-.098],[-.104,.122,.162,-.062],[.089,.111,.146,-.054]],coat,"pelo")
	ball(h,Vector3(0,-.405,-.166),Vector3(.237,.121,.232),"5a4540","pelo")
	ball(h,Vector3(0,-.129,-.211),Vector3(.048,.37,.032),"fff6d5","pelo",Vector3(.22,0,0))
	for i in [-1,1]:
		ball(h,Vector3(i*.123,.003,-.128),Vector3(.046,.049,.065),"1b1312","metal")
		ball(h,Vector3(i*.074,-.37,-.269),Vector3(.044,.049,.032),PRETO)
		ball(h,Vector3(i*.082,.203,.086),Vector3(.076,.229,.089),coat,"pelo",Vector3(-.43,0,-i*.31))
		if wild:
			var t=Vector3(.1*i,.13,.047)
			for j in 4:
				var q=t+Vector3(i*.072,.092,.062)
				rod(h,t,q,.025,"eee1b4","pelo",.018)
				rod(h,q,q+Vector3(-.009*i,.107,-.021),.016,"eee1b4","pelo",.001)
				t=q
		else:
			rod(h,Vector3(i*.142,.1,.096),Vector3(i*.127,-.347,-.143),.018,PRETO,"couro")
			rod(h,Vector3(i*.129,-.328,-.139),Vector3(i*.266,.164,.885),.009,PRETO)
			ball(h,Vector3(i*.132,-.322,-.14),Vector3(.044,.051,.054),LATAO,"metal")
	if not wild:
		loft(h,O,[[-.362,.125,.147,-.146],[-.331,.125,.147,-.143]],PRETO,"couro")
		ball(main,Vector3(0,.242,.077),Vector3(.855,.312,1.03),"873f28","sarja")
		ball(main,Vector3(0,.335,.029),Vector3(.688,.23,.703),"57301c","couro")
		rod(main,Vector3(-.362,.429,.39),Vector3(.362,.429,.39),.118,"867a65","sarja")
		for i in [-1,1]:
			rod(main,Vector3(i*.246,.428,.39),Vector3(i*.278,.428,.39),.124,PRETO,"couro")
			box(main,Vector3(i*.344,.123,.354),Vector3(.137,.285,.292),"7c5335","couro")
			rod(main,Vector3(i*.316,.278,-.132),Vector3(i*.414,-.339,-.102),.027,PRETO,"couro")
			rod(main,Vector3(i*.402,-.339,-.051),Vector3(i*.402,-.339,-.198),.019,LATAO,"metal")
	var tail=group(main,Vector3(0,.23,.793),"Cauda")
	loft(tail,O,[[-.24 if wild else -1.07,.036,.03,.29],[-.193 if wild else -.765,.094,.099,.259],[-.151 if wild else -.349,.079,.09,.148],[0,.077,.096,0]],"fff6d5" if wild else PRETO,"pelo",14,"dobra")
	for i in [-1,1]:
		for f in [-1,1]:
			var b=group(main,Vector3(i*.205,.042,f*.543),"Pata"+str(i)+str(f))
			loft(b,O,[[-.62,.062,.071,.09*f],[-.493,.074,.104,.069*f],[-.303,.119,.159,-.016*f],[-.153,.145,.22],[.008,.149,.222],[.185,.116,.168],[.239,.03,.04]],coat,"pelo",16)
			var k=group(b,Vector3(0,-.574,.09*f),"Joelho")
			ball(k,O,Vector3(.13,.162,.149),coat,"pelo")
			rod(k,O,Vector3(0,-.39,-.049*f),.055,coat,"pelo",.038)
			rod(k,Vector3(0,-.387,-.049*f),Vector3(0,-.539,-.102*f),.044,"f8e4c1","pelo",.054)
			ball(k,Vector3(0,-.406,-.055*f),Vector3(.107,.134,.116),"f8e4c1","pelo")
			rod(k,Vector3(0,-.611,-.102*f-.02),Vector3(0,-.505,-.102*f),.082,FERRO,"",.055)
			bake(b)
			bake(k)
	for part in [h,neck,main,tail]: bake(part)
	sombra(a,1.73,3.44)
	if wild: a.scale=Vector3(.55,.635,.62)
	return a

func wagon(par,p):
	var a=group(par,p)
	var wood="906043"
	box(a,Vector3(0,.766,0),Vector3(1.57,.176,2.94),wood,"tabua")
	box(a,Vector3(0,1,-.951),Vector3(1.51,.22,.422),PRETO,"couro")
	for i in [-1,1]:
		for j in 3:
			box(a,Vector3(i*.75,.895+j*.152,0),Vector3(.085,.145,2.93),wood,"tabua")
			box(a,Vector3(0,.895+j*.152,1.43*i),Vector3(1.51,.145,.092),wood,"tabua")
		rod(a,Vector3(i*.635,.68,0),Vector3(i*.46,.907,-3.65),.06,wood,"tabua")
		for f in [-1,1]:
			box(a,Vector3(i*.813,1.012,f*.97),Vector3(.05,.655,.094),FERRO,"metal")
			var w=group(a,Vector3(.899*i,.606,.981*f),"Roda"+str(i)+str(f))
			rod(w,Vector3(-.183,0,0),Vector3(.183,0,0),.113,FERRO,"metal")
			for j in 24:
				var u=Vector3(0,sin(j*PI/12),cos(j*PI/12))
				var v=Vector3(0,sin((j+1)*PI/12),cos((j+1)*PI/12))
				rod(w,u*.564,v*.564,.051,wood,"tabua")
				rod(w,u*.61,v*.61,.023,FERRO,"metal")
				if j%2==0: rod(w,O,u*.56,.025,wood,"tabua")
			bake(w)
	bake(a)
	sombra(a,2.9,4.5)
	horse(a,Vector3(0,0,-2.86),3).name="Tiro"
	return a

func weapon(par,index):
	var a=group(par)
	if index<3:
		var l=[.251,.86,.741][index]
		rod(a,Vector3(0,-.077,.049),Vector3(0,.043,0),.031,"84472a","tabua")
		rod(a,Vector3(0,.044,.036),Vector3(0,.044,-l),.017,FERRO,"metal")
		rod(a,Vector3(0,.047,.011),Vector3(0,.047,-.102),.041,"a88e63","metal")
		if index>0:
			box(a,Vector3(0,.004,.145),Vector3(.065,.092,.314),"884322","tabua",Vector3(.146,0,0))
			rod(a,Vector3(0,.018,-.116),Vector3(0,.018,-.562),.026,"884322","tabua")
		if index==2: rod(a,Vector3(.036,.044,.036),Vector3(.036,.044,-l),.019,FERRO,"metal")
	elif index==3:
		for i in [-1,1]:
			rod(a,O,Vector3(0,.34*i,.04),.021,"a06e41","tabua")
			rod(a,Vector3(0,.34*i,.04),Vector3(0,.66*i,.213),.017,"a06e41","tabua",.007)
			rod(a,Vector3(0,.66*i,.213),Vector3(0,0,.335),.003,"ecd8af")
		rod(a,Vector3(0,0,.33),Vector3(0,0,-.382),.007,"ae8054")
	else:
		rod(a,Vector3(0,0,.066),Vector3(0,0,-.071),.025,"693627","couro")
		rod(a,Vector3(0,0,-.061),Vector3(0,0,-.341),.028,"eee6d1","metal",.002)
	bake(a)
	return a
