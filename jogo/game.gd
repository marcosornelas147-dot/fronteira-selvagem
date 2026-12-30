extends Node3D
const W=preload("res://vale.gd")
const Story=preload("res://roteiro.gd")
const GUNS=["Revólver Brasa","Rifle Andor","Escopeta Breu","Arco de ipê","Faca Lume"]
const MAG=[6,8,2,1,1]
const HP=[42,95,108,72,61]
const DIST=[55,106,23,49,2.46]
const HORSES=["Faísca","Névoa","Carvão","Carroça de carga"]
const PEOPLE=["Lia • Tipógrafa","Téo • Ferreiro","Dora • Cozinheira","Ivo • Capataz","Luís • Carteiro","Rui • Bancário","Rosa • Vaqueira","Lino • Alfaiate","Ari • Armeiro","Vítor • Xerife"]
const TALK=["Bentes cerca até o que corre debaixo da terra.","Deixe a lâmina aqui e eu tiro os dentes dela.","Tem sopa para quem trouxer carne.","Não se compra tempo neste lugar.","A mala veio mais leve do que saiu.","Dívida não morre com o devedor.","Rédea curta, mão leve.","Essa sua camisa já viu dias melhores.","Nunca guarde pólvora perto do lampião.","Guarde a arma. Estou de olho."]
const SETTINGS=["Baixo","Médio","Alto","Ultra"]
const CLIMAS=["Céu limpo","Chuva","Névoa","Tempestade","Neve"]
var w=W.new()
var cam=Camera3D.new()
var hud
var hero
var guns=[]
var rides=[]
var people=[]
var beasts=[]
var cops=[]
var guard
var escort
var fx=[]
var audio=[]
var wind
var mobile=OS.has_feature("mobile")
var test=""
var frame=0
var start_time=Time.get_ticks_msec()
var t=0.
var yaw=0.
var pitch=-.083
var walking=0.
var step_time=0.
var stick=Vector2(0,0)
var left=-1
var right=-1
var touch_origin=Vector2(0,0)
var pressing=false
var aiming=false
var run=true
var assist=true
var menu=""
var selection=0
var hp=100.
var cash=32
var honor=0
var wanted=0.
var bounty=0
var gun=0
var bullets=[6,8,2,1,1]
var reserve=[42,30,18,19,0]
var delay=0.
var loading=0.
var recoil=0.
var hit=0.
var pain=0.
var riding=-1
var stamina=[100.,100.,100.,100.]
var bond=[0.,0.,0.,0.]
var owned=[true,false,false,false]
var saddles=[0,0,0]
var quest=0
var phase=0
var endgame=-1
var tracking=0
var sides=[false,false]
var meat=0
var fish=0
var herb=0
var items=[]
var camp=0
var hour=15.1
var weather=0
var next_weather=95.
var quality=1 if mobile else 2
var scale_index=2 if mobile else 4
var shadows=true
var effects=true
var view=2
var grass=1
var autosave=0.
var notice=""
var timer=0.
var npc=-1
var shop=-1
var dialog=""
var duel=0.
var hand=0
var aim_target=null
var saving="user://vale_01.json"
var qa
var waypoint=null
var silent=false
var cine=0.

func _ready():
	for arg in OS.get_cmdline_user_args():
		if arg in ["qa","filme","foto","medir","toque"]: test=arg
	if test!="":
		saving="user://bancada_"+test+".json"
		if FileAccess.file_exists(saving): DirAccess.remove_absolute(ProjectSettings.globalize_path(saving))
	if test=="toque": mobile=true
	w.world(self)
	hero=w.human(self,Vector3(0,0,23),0)
	var grip=w.group(hero.get_node("Corpo/Braco1/Pulso"),Vector3(0,-.292,-.037),"Mao")
	for i in 5: guns.append(w.weapon(grip,i))
	for i in 3:
		var h=w.horse(self,[Vector3(3.34,0,17.9),Vector3(-3.34,0,2),Vector3(3.41,0,-17)][i],i)
		h.rotation.y=[-1.28,1.71,.68][i]
		rides.append(h)
	rides.append(w.wagon(self,Vector3(-2.83,0,10.86)))
	for i in 10:
		var p=[Vector3(-2,0,16),Vector3(-4,0,-12),Vector3(4,0,3),Vector3(-3,0,-5),Vector3(4,0,11),Vector3(-4,0,7),Vector3(4,0,21),Vector3(-4,0,-1),Vector3(3,0,8),Vector3(3,0,-12)][i]
		people.append(actor(w.human(self,p,i+1),i,"civil"))
	for i in 6:
		var p=[Vector2(-3,-44),Vector2(4,-56),Vector2(8,-66),Vector2(-33,-59),Vector2(39,-41),Vector2(7,55)][i]
		beasts.append(actor(w.horse(self,w.ground(p.x,p.y),4,true),i,"cervo"))
	for i in 3: cops.append(actor(w.human(self,Vector3.ZERO,9),i,"lei"))
	guard=actor(w.human(self,Vector3.ZERO,5),0,"guarda")
	escort=w.human(self,Vector3.ZERO,2)
	escort.hide()
	for a in cops+[guard]:
		w.weapon(a.body.get_node("Corpo/Braco1/Pulso"),0).position=Vector3(0,-.31,-.03)
		a.body.hide()
	for i in 11:
		var p=w.ground(randf_range(-8,8),-40-i*3)
		var plant=w.group(self,p)
		for j in 7:
			var u=Vector3(cos(j*2.4)*.22,.65+sin(j)*.14,sin(j*2.4)*.22)
			w.rod(plant,Vector3.ZERO,u,.014,"6e8846")
			w.ball(plant,u,Vector3(.093,.137,.087),"fac545")
		w.bake(plant)
		items.append(plant)
	for i in 8:
		var f=w.ball(self,Vector3.ZERO,Vector3(.12,.12,.12),"ffc953","luz")
		f.hide()
		fx.append([f,0.])
		var player=AudioStreamPlayer.new()
		add_child(player)
		audio.append(player)
	wind=AudioStreamPlayer.new()
	add_child(wind)
	wind.stream=preload("res://art/vento.wav")
	wind.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	wind.stream.loop_end=int(wind.stream.get_length()*wind.stream.mix_rate)
	if DisplayServer.get_name()!="headless": wind.play()
	add_child(cam)
	cam.near=.077
	cam.fov=58
	hud=preload("res://painel.gd").new()
	hud.g=self
	add_child(hud)
	read_save()
	stage()
	set_quality()
	simulate(0.)
	if test!="":
		qa=preload("res://ensaio.gd").new()
		qa.g=self
	print("CENA_PRONTA_MS ",Time.get_ticks_msec()-start_time)
	await RenderingServer.frame_post_draw
	print("PRIMEIRO_QUADRO_MS ",Time.get_ticks_msec()-start_time," GODOT_MEM_BYTES ",OS.get_static_memory_usage())

func actor(body,i,kind):
	return {"body":body,"idx":i,"kind":kind,"base":body.position,"hp":80 if kind!="cervo" else 52,"time":0.,"cool":1.5,"panic":0.,"dir":Vector3.ZERO}

func act():
	return Story.ATOS[mini(quest,19)]

func stage():
	guard.body.hide()
	escort.hide()
	duel=0.
	if quest>=20: return
	if act()[5] in ["combate","duelo"] and phase==0:
		guard.hp=78
		guard.cool=1.74
		var p=act()[1]
		guard.body.position=w.ground(p.x,p.z)
		guard.base=guard.body.position
		guard.body.show()
	if act()[5]=="escolta":
		escort.position=Vector3(-4,0,-24)
		escort.show()

func point():
	if waypoint!=null: return waypoint
	if tracking==1 and not sides[0]:
		if meat>0: return w.CAMP
		var near=nearest(beasts)
		return near.body.position if near else w.CAMP
	if tracking==2 and not sides[1]: return w.locais[5] if riding==3 else rides[3].position
	if quest>=20 or (quest==0 and phase): return w.CAMP
	if guard.body.visible: return guard.body.position
	if act()[5]=="carroca" and riding!=3: return rides[3].position
	if act()[5]=="caca" and not meat:
		var animal=nearest(beasts)
		if animal: return animal.body.position
	return act()[1]

func title():
	if tracking==1: return "Carne para o rancho"
	if tracking==2: return "Frete sem dono"
	return act()[0] if quest<20 else "Fim de jornada"

func objective():
	if waypoint!=null: return "Siga o marco no mapa"
	if tracking==1: return "Entregue a carne na fogueira" if meat else "Cace um cervo na mata"
	if tracking==2: return "Leve a carroça ao estábulo" if riding==3 else "Tome a carroça da rua principal"
	if quest==0 and phase: return "Leve o livro à fogueira e decida seu destino"
	if quest>=20: return "Explore o Vale da Cinza"
	return act()[2]

func nearest(list):
	var best=null
	var d=100000.
	for a in list:
		if a.hp<=0 or not a.body.visible: continue
		var l=dist(a.body)
		if l<d:
			d=l
			best=a
	return best

func say(msg,duration=3.2):
	notice=msg
	timer=duration
	if test!="": print("EVENTO ",snapped(t,.01)," ",msg)

func sound(id,volume=-4.):
	if silent: return
	var a=audio[hand%audio.size()]
	hand+=1
	a.stream=load("res://art/"+id+".wav")
	a.pitch_scale=randf_range(.93,1.07)
	a.volume_db=volume
	a.play()

func dist(o):
	return flat(hero.position-o.position).length()

func flat(v):
	return Vector3(v.x,0,v.z)

func close(p,r=3.):
	return flat(hero.position-p).length()<r

func show_menu(name):
	menu=name
	cine=0.
	selection=0
	pressing=false
	left=-1
	right=-1
	stick=Vector2.ZERO
	aiming=false
	if hud: hud.queue_redraw()

func options():
	match menu:
		"pausa": return ["Continuar","Mapa e missões","Gráficos","Mira assistida     "+("Sim" if assist else "Não"),"Salvar agora","Carregar partida","Controles"]
		"gráficos": return ["Qualidade     "+SETTINGS[quality],"Resolução     %d%%"%[50,60,75,88,100][scale_index],"Sombras     "+("Sim" if shadows else "Não"),"Visão     %d m"%[125,180,255,340][view],"Vegetação     "+SETTINGS[grass],"Efeitos     "+("Sim" if effects else "Não"),"Voltar"]
		"mapa": return ["Campanha    "+str(mini(quest+1,20))+" / 20",("✓  " if sides[0] else "")+"Carne para o rancho",("✓  " if sides[1] else "")+"Frete sem dono","Voltar"]
		"história": return ["Seguir viagem"]
		"escolha": return ["Entregar ao povo     + honra","Vender a Bentes     + $ 75"]
		"acampamento": return ["Dormir até o amanhecer","Melhorar abrigo     $ 15","Preparar tônico     2 ervas","Assar comida     1 peixe ou carne","Voltar"]
		"loja": return [oferta()+"     $ "+str(price()),"Sair"]
		"estábulo": return ["Comprar Névoa    $ 20","Comprar Carvão    $ 28","Trocar manta da última montaria","Voltar"]
		"final": return ["Continuar explorando"]
	return ["Voltar"]

func oferta():
	return ["Pernoite","Sacar dividendos","Trocar camisa","Afiar e reabastecer","Comprar mantimentos","","Comprar munição","Quitar recompensa","Pagar fiança","Tomar caldo"][shop]

func price():
	return (0 if shop==1 else (bounty if shop in [7,8] else maxi(2,8-int(honor/10.))))

var shirt=0
var last_horse=0
var last_bank=-1.
func choose(i):
	if i<0 or i>=options().size(): return
	match menu:
		"pausa":
			match i:
				0: show_menu("")
				1: show_menu("mapa")
				2: show_menu("gráficos")
				3: assist=not assist
				4:
					save()
					show_menu("")
				5:
					read_save(true)
					stage()
					show_menu("")
				6: show_menu("controles")
		"gráficos":
			match i:
				0:
					quality=(quality+1)%4
					shadows=quality>0
					grass=quality
					view=quality
					effects=quality>0
					scale_index=quality+1
				1: scale_index=(scale_index+1)%5
				2: shadows=not shadows
				3: view=(view+1)%4
				4: grass=(grass+1)%4
				5: effects=not effects
				6: show_menu("pausa")
			set_quality()
		"mapa":
			if i<3:
				waypoint=null
				tracking=0 if i and sides[i-1] else i
				show_menu("")
			else: show_menu("pausa")
		"escolha":
			show_menu("")
			honor+=15 if i==0 else -12
			if i: cash+=75
			if quest==19: endgame=0 if i else (2 if honor>=18 else 1)
			finish()
		"acampamento":
			show_menu("")
			if i==0: rest()
			if i==1:
				if cash>=15 and camp<3:
					cash-=15
					camp+=1
					decorate()
					say("Abrigo melhorado • nível "+str(camp))
				else: say("Faltam moedas ou abrigo já completo.")
			if i==2:
				if herb>=2:
					herb-=2
					hp=100
					say("Tônico • saúde restaurada")
				else: say("Colha duas ervas amarelas na mata.")
			if i==3:
				if fish+meat>0:
					if fish: fish-=1
					else: meat-=1
					hp=minf(100,hp+45)
					say("Refeição quente • +45 de vida")
				else: say("Cace ou pesque primeiro.")
		"estábulo":
			show_menu("")
			if i<2:
				if not owned[i+1] and cash>=[20,28][i]:
					cash-=[20,28][i]
					owned[i+1]=true
					say("Compra registrada • "+HORSES[i+1])
				else: say("Compra indisponível")
			if i==2:
				saddles[last_horse]=(int(saddles[last_horse])+1)%3
				decorate()
				say("Manta trocada • "+HORSES[last_horse])
		"loja":
			show_menu("")
			if i==1: return
			if cash<price():
				say("Dinheiro insuficiente")
				return
			cash-=price()
			match shop:
				0: rest()
				1:
					if last_bank<0 or abs(last_bank-hour)>5:
						cash+=4
						last_bank=hour
						say("Dividendos • + $ 4")
					else: say("Volte mais tarde")
				2:
					shirt=(shirt+1)%3
					decorate()
				3,6: reserve=[60,42,24,20,0]
				4,9: hp=100
				7,8: pardon()
		_: show_menu("")

func decorate():
	var a=w.mat("486279","sarja")
	a.albedo_color=Color(["486279","8f4238","547864"][shirt])
	for i in 3:
		var b=rides[i].get_node("Dorso")
		if not b.has_node("Manta"):
			w.ball(b,Vector3(0,.24,.077),Vector3(.87,.32,1.05),"853e29","sarja").name="Manta"
		b.get_node("Manta").material_override=w.mat(["853e29","256870","dab353"][int(saddles[i])],"sarja")
	for i in camp:
		if not has_node("Caixa"+str(i)):
			w.box(self,w.ground(8,-47)+Vector3(0,.32+i*.61,0),Vector3(1,.61,.77),"ac764b","tabua").name="Caixa"+str(i)
	for i in range(camp,3):
		if has_node("Caixa"+str(i)): get_node("Caixa"+str(i)).free()

func rest():
	hour=6.8
	hp=100
	for i in 4: stamina[i]=100.
	reserve[0]+=camp*3
	say("Amanheceu no vale")

func set_quality():
	get_viewport().scaling_3d_scale=[.50,.60,.75,.88,1.][scale_index]
	w.sun.shadow_enabled=shadows
	w.sun.directional_shadow_max_distance=[22,34,49,65][quality]
	cam.far=[125,180,255,340][view]
	if w.qualidade!=grass:
		w.qualidade=grass
		for node in w.sectors.values(): node.queue_free()
		w.sectors.clear()
		w.last_cell=Vector2i(999,999)
		w.stream(hero.position)
	Engine.max_fps=30 if quality<2 else 60

func finish():
	if act()[5] in ["caca","escolta"]: honor=mini(100,honor+5)
	cash+=18
	quest+=1
	phase=0
	tracking=0
	stage()
	say("Missão concluída   •   + $ 18")
	if quest==20: show_menu("final")
	else: show_menu("história")
	save(false)

func crime(level):
	honor=maxi(-100,honor-level*3)
	bounty+=level*6
	wanted=minf(60,maxf(wanted,18+level*6.))
	for j in mini(3,1+int(bounty/18.)):
		var a=cops[j]
		if a.body.visible: continue
		var q=hero.position+Vector3((1 if j%2 else -1)*2,0,-11-j*3).rotated(Vector3.UP,yaw)
		if not passable(q): q=hero.position+Vector3(0,0,9)
		a.body.position=w.ground(q.x,q.z)
		a.hp=80
		a.cool=1.88
		a.body.show()
	say("Procurado • recompensa de $ "+str(bounty))

func pardon():
	for a in cops: a.body.hide()
	wanted=0.
	bounty=0

func mount(i):
	var prev=riding
	if riding>=0:
		riding=-1
		var p=hero.position+Vector3.RIGHT.rotated(Vector3.UP,hero.rotation.y)*1.36
		if passable(p): hero.position=w.ground(p.x,p.z)
		say("A pé")
		return
	riding=i
	if i<3: last_horse=i
	hero.position=rides[i].position
	hero.rotation.y=rides[i].rotation.y
	if not owned[i]: crime(2)
	else: say(HORSES[i]+"   •   vínculo "+str(1+int(bond[i]/25)))

func context():
	if riding>=0: return ["Descer","down",0]
	var best=2.55
	var info=[]
	for i in 4:
		if dist(rides[i])<best:
			best=dist(rides[i])
			info=[("Montar " if owned[i] else "Roubar ")+HORSES[i],"ride",i]
	if info: return info
	if close(w.CAMP,3.15): return ["Acampamento","camp",0]
	if abs(hero.position.z+95)<11.8: return ["Pescar no rio","fish",0]
	for plant in items:
		if plant.visible and dist(plant)<2: return ["Colher erva","plant",plant]
	for i in 10:
		if close(w.locais[i],1.81): return [w.nomes[i].capitalize(),"shop",i]
	var a=nearest(people)
	if a and dist(a.body)<2.5: return [PEOPLE[a.idx],"npc",a.idx]
	return []

func interact():
	var c=context()
	if not c: return
	match c[1]:
		"ride","down": mount(c[2])
		"camp": show_menu("acampamento")
		"fish":
			fish+=1
			say("Pescou um dourado • "+str(fish))
		"plant":
			herb+=1
			c[2].hide()
			say("Erva-do-sol • "+str(herb))
		"shop":
			shop=c[2]
			show_menu("estábulo" if shop==5 else "loja")
		"npc":
			npc=c[2]
			dialog=("Nem pense em me ameaçar. " if honor<0 else ("É bom te ver de novo. " if honor>=10 else ""))+TALK[npc]
			show_menu("conversa")

func progress():
	if waypoint!=null and close(waypoint): waypoint=null
	if not sides[0] and meat>0 and close(w.CAMP):
		meat-=1
		sides[0]=true
		cash+=14
		honor+=6
		tracking=0
		say("Carne para o rancho   •   + $ 14")
		save(false)
	if not sides[1] and riding==3 and close(w.locais[5],4.5):
		sides[1]=true
		cash+=22
		honor+=7
		tracking=0
		pardon()
		owned[3]=true
		say("Frete sem dono   •   + $ 22")
		save(false)
	if quest>=20: return
	if quest==0 and phase:
		if close(w.CAMP): show_menu("escolha")
		return
	if not close(act()[1],3.85): return
	match act()[5]:
		"visita": finish()
		"cavalo":
			if riding in [0,1,2]: finish()
		"carroca":
			if riding==3: finish()
		"honra":
			if honor>=0: finish()
			elif cash>=12:
				cash-=12
				finish()
			else: say("Ganhe honra ou junte $ 12 para a testemunha")
		"caca":
			if meat>0:
				meat-=1
				finish()
		"roubo":
			crime(3)
			cash+=37
			finish()
		"fuga":
			if wanted<=0: finish()
		"escolta":
			if dist(escort)<6: finish()
		"escolha": show_menu("escolha")

func animate_body(b,cycle,amount,ride=-1,aim=false):
	var torso=b.get_node("Corpo")
	torso.position.y=.92+.039*abs(sin(cycle))*amount
	torso.rotation.z=.021*sin(cycle)*amount
	torso.rotation.x=-.09*amount
	torso.rotation.y=sin(cycle)*.091*amount
	torso.get_node("Cabeca").rotation.y=sin(t*.82)*.102 if not aim else 0.
	for j in [-1,1]:
		var leg=b.get_node("Perna"+str(j))
		var arm=torso.get_node("Braco"+str(j))
		leg.rotation.z=j*(.65 if ride in [0,1,2] else .062)
		leg.rotation.x=(1.18 if ride==3 else .89) if ride>=0 else j*.76*sin(cycle)*amount
		leg.get_node("Canela").rotation.x=(-1.05 if ride==3 else -.77) if ride>=0 else -maxf(0.,-j*cos(cycle))*.94*amount
		arm.rotation.z=j*.116
		arm.rotation.x=.57 if ride>=0 else -j*.582*sin(cycle)*amount
		arm.get_node("Pulso").rotation.x=.74 if ride>=0 else .19+.411*amount
		if aim and (j==1 or (b==hero and gun in [1,2,3])):
			arm.rotation.x=1.385+(pitch+recoil if b==hero else 0.)
			arm.get_node("Pulso").rotation.x=.18
			arm.rotation.z=-.26*j if j<0 else .02

func animate_ride(b,cycle,amount):
	var body=b.get_node("Dorso")
	body.position.y=1.15+abs(cos(cycle))*.076*amount
	body.get_node("Pescoco").rotation.x=(.055*sin(t*1.52+b.position.x)+.082*sin(cycle)*amount)
	body.get_node("Cauda").rotation.z=.164*sin(t*3.15)
	for i in [-1,1]:
		for j in [-1,1]:
			var l=body.get_node("Pata"+str(i)+str(j))
			var phase2=cycle+i*1.67+j*1.35
			l.rotation.x=.521*sin(phase2)*amount
			l.get_node("Joelho").rotation.x=j*maxf(0,-cos(phase2))*.736*amount

func passable(p,r=.31):
	if maxf(abs(p.x),abs(p.z))>157: return false
	for b in w.cabanas:
		if b.grow(r).has_point(Vector2(p.x,p.z)): return false
	if p.z< -54 and p.z> -61 and abs(p.x+62)<5: return false
	return true

func move_body(body,v,r=.31):
	var p=body.position
	if passable(p+Vector3(v.x,0,0),r): p.x+=v.x
	if passable(p+Vector3(0,0,v.z),r): p.z+=v.z
	p.y=maxf(w.y_at(p.x,p.z),-1.58)
	body.position=p

func reload_gun():
	if loading>0 or gun==4 or reserve[gun]<=0 or bullets[gun]>=MAG[gun]: return
	loading=[1.25,1.48,1.62,.61,0.][gun]
	sound("ferro")

func change_weapon():
	gun=(gun+1)%5
	loading=0.
	sound("ferro",-10)
	say(GUNS[gun],1.48)

func line_clear(a,b):
	for r in w.cabanas:
		if AABB(Vector3(r.position.x,-1,r.position.y),Vector3(r.size.x,9,r.size.y)).intersects_segment(a+Vector3.UP,b+Vector3.UP)!=null: return false
	return true

func find_target():
	var best=null
	var score=99999.
	var ray=-cam.global_basis.z
	for a in [guard]+cops+beasts+people:
		if a.hp<=0 or not a.body.visible: continue
		if a==guard and act()[5]=="duelo" and duel>=0: continue
		var v=a.body.position+Vector3(0,.81 if a.kind=="cervo" else 1.15,0)-cam.position
		var z=v.dot(ray)
		var d=dist(a.body)
		if z<0 or d>DIST[gun]: continue
		var e=(v-ray*z).length()
		if gun==4:
			if e>1.52: continue
		elif e>(.56+.022*z if gun==2 else .56)+(z*(.138 if a.kind!="civil" else .035) if assist else .0): continue
		if e+z*.01>=score: continue
		var valid=true
		for b in w.cabanas:
			if AABB(Vector3(b.position.x,-1,b.position.y),Vector3(b.size.x,9,b.size.y)).intersects_segment(cam.position,a.body.position+Vector3.UP)!=null: valid=false
		if valid:
			score=e+z*.01
			best=a
	return best

func fire():
	if delay>0 or loading>0 or duel>0: return
	if bullets[gun]<=0:
		reload_gun()
		if loading<=0: say("Sem munição")
		return
	if gun!=4: bullets[gun]-=1
	sound("tiro"+str(gun) if gun<3 else "arco")
	recoil=[.055,.078,.12,.024,.01][gun]
	delay=[.301,.56,.82,.72,.451][gun]
	var victim=find_target()
	if victim:
		victim.hp-=HP[gun]
		hit=.22
		if victim.kind=="civil": crime(3)
		if victim.kind=="lei": crime(2)
		if victim.hp<=0:
			victim.body.hide()
			victim.time=48.
			if victim==guard:
				if quest==0:
					phase=1
					say("Livro recuperado • vá à fogueira")
				else: finish()
			elif victim.kind=="cervo":
				meat+=1
				say("Caça obtida • +1 carne")
	if effects and gun<3:
		for f in fx:
			if f[1]>0: continue
			f[0].position=hero.position+Vector3(.26,1.32+(1.41 if riding>=0 else 0.),-.871).rotated(Vector3.UP,yaw)
			f[0].show()
			f[1]=.092
			break
	for a in people:
		if dist(a.body)<20: a.panic=4.8
	for a in beasts:
		if dist(a.body)<39: a.panic=7.

func ai(dt):
	var night=hour>20 or hour<6
	for a in people+beasts+cops+[guard]:
		var b=a.body
		if a.hp<=0 and a.kind in ["civil","cervo"]:
			a.time-=dt
			if a.time<=0:
				a.hp=52 if a.kind=="cervo" else 80
				b.position=a.base
				b.show()
			continue
		if not b.visible: continue
		var d=dist(b)
		var delta=flat(hero.position-b.position)
		var move=Vector3.ZERO
		var hostile=a.kind in ["lei","guarda"]
		if hostile:
			if a==guard and act()[5]=="duelo" and duel==0 and d<14:
				duel=2.42
				say("Duelo   •   aguarde o sinal",2.3)
			if d< (76 if a.kind=="lei" else 19):
				if d>5.4 and a!=guard: move=delta.normalized()*4.96
				if d>.1: b.rotation.y=atan2(-delta.x,-delta.z)
				a.cool-=dt
				if d<14 and a.cool<=0 and duel<=0 and line_clear(b.position,hero.position):
					a.cool=2.12
					hp-=10 if a.kind=="lei" else 13
					pain=.4
					sound("tiro0",-9)
			elif a.kind=="lei": b.hide()
		else:
			a.panic=maxf(0,a.panic-dt)
			if a.kind=="cervo" and d<7: a.panic=3.4
			if a.panic>0:
				move=-delta.normalized()*(5.4 if a.kind=="cervo" else 3.44)
			else:
				var target=a.base+Vector3(.77*sin(t*.21+a.idx),0,2.1*sin(t*.23+a.idx*2.1))
				if night and a.kind=="civil": target=w.locais[a.idx]
				if flat(target-b.position).length()>.41: move=flat(target-b.position).normalized()*.88
			if move.length()>.1: b.rotation.y=lerp_angle(b.rotation.y,atan2(-move.x,-move.z),dt*5.)
		if d>76 and not hostile: continue
		move_body(b,move*dt)
		if d>47 and frame%4: continue
		var speed=clampf(move.length(),0,1)
		if a.kind=="cervo": animate_ride(b,t*(9. if a.panic else 4.)+a.idx,speed)
		else: animate_body(b,t*(10. if a.panic else 6.4)+a.idx,speed,-1,hostile and d<19)
	if escort.visible:
		var v=flat(hero.position-escort.position)
		escort.rotation.y=atan2(-v.x,-v.z)
		if v.length()>2:
			var step=v.normalized()
			if not passable(escort.position+step*.56): step=Vector3(-signf(escort.position.x),0,0)
			move_body(escort,step*dt*4.4)
		animate_body(escort,t*8,1 if v.length()>2 else 0)
	if wanted>0:
		var law=nearest(cops)
		wanted=maxf(0.,wanted-dt*(3. if not law or dist(law.body)>22 else 1.))
		if wanted<=0:
			for a in cops: a.body.hide()
			say("Você despistou a lei.")
	if hp<=0:
		hp=100
		cash=maxi(0,cash-8)
		pardon()
		riding=-1
		hero.position=w.ground(w.CAMP.x,w.CAMP.z+3.65)
		say("Resgatado no acampamento   •   − $ 8")

func camera_step(dt):
	var aim=aiming or delay>0 or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	var focus=hero.position+Vector3(0,1.43 if riding<0 else 2.87,0)
	var basis=Basis.from_euler(Vector3(pitch+recoil,yaw,0))
	var length=1.72 if aim else ([3.06,4.76,6.33][0 if riding<0 else (2 if riding==3 else 1)])
	var offset=basis*Vector3(.62 if aim else .69,.34 if riding>=0 else .042,length)
	var pos=focus+offset
	for j in 14:
		var step=focus+offset*(j+1)/14.
		if not passable(step,.1):
			pos=focus+offset*maxf(.11,j/14.)
			break
	cam.position=pos
	cam.position.y=maxf(cam.position.y,w.y_at(pos.x,pos.z)+.44)
	cam.basis=basis
	cam.fov=lerpf(cam.fov,43 if aiming else 58,minf(1,dt*10))
	aim_target=find_target()

func simulate(dt):
	t+=dt
	hour=fmod(hour+dt*.027,24.)
	timer-=dt
	autosave+=dt
	next_weather-=dt
	if next_weather<=0:
		weather=(weather+1)%5
		next_weather=47. if weather else 139.
		say(CLIMAS[weather])
	w.light(hour,[0.,.63,.91,1.,.41][weather],t)
	w.stream(hero.position)
	if duel>0:
		duel-=dt
		if duel<=0:
			duel=-1
			say("SAQUE!",1.)
			guard.cool=1.
	hit=maxf(0,hit-dt)
	pain=maxf(0,pain-dt)
	recoil=move_toward(recoil,0,dt*.45)
	delay=maxf(0,delay-dt)
	if loading>0:
		loading-=dt
		if loading<=0:
			var n=mini(MAG[gun]-bullets[gun],reserve[gun])
			bullets[gun]+=n
			reserve[gun]-=n
	for f in fx:
		if f[1]>0:
			f[1]-=dt
			if f[1]<=0: f[0].hide()
	var pad=Vector2(Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y))
	if pad.length()>.17: look(pad*dt*713.)
	yaw+=(int(Input.is_key_pressed(KEY_LEFT))-int(Input.is_key_pressed(KEY_RIGHT)))*dt*1.94
	pitch=clampf(pitch+(int(Input.is_key_pressed(KEY_UP))-int(Input.is_key_pressed(KEY_DOWN)))*dt*1.27,-.89,.51)
	var dir=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	var joy=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),Input.get_joy_axis(0,JOY_AXIS_LEFT_Y))
	if joy.length()>.16: dir=joy
	if stick.length()>.08: dir=stick
	dir=dir.limit_length()
	var vec=Vector3(dir.x,0,dir.y).rotated(Vector3.UP,yaw)
	var amount=dir.length()
	var speed=5.27 if run else 2.68
	if aiming: speed=2.31
	if riding>=0:
		speed=[12.4,13.75,14.8,8.53][riding]+bond[riding]*.013 if run and stamina[riding]>0 else 5.7
		stamina[riding]=clampf(stamina[riding]+(8.3 if amount<.3 or not run else -3.41)*dt,0,100)
		bond[riding]=minf(99.,bond[riding]+amount*dt*.36)
	var aim=aiming or delay>.0 or pressing or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if amount>.05 or aim:
		var heading=yaw if aim and riding<0 else (atan2(-vec.x,-vec.z) if amount>.05 else hero.rotation.y)
		hero.rotation.y=lerp_angle(hero.rotation.y,heading,minf(1,dt*(5.7 if riding>=0 else 13.)))
	move_body(hero,vec*speed*dt,1.27 if riding==3 else .41)
	walking+=dt*amount*(10.1 if run else 6.7)
	step_time-=dt
	if amount>.2 and step_time<=0:
		step_time=.254 if riding>=0 else .316
		sound("casco" if riding>=0 else "passo",-7)
	for i in 4:
		var b=rides[i]
		if riding==i:
			b.position=hero.position
			b.rotation.y=hero.rotation.y
			if i==3:
				for j in [-1,1]:
					for k in [-1,1]: b.get_node("Roda"+str(j)+str(k)).rotation.x-=dt*amount*speed/.61
		animate_ride(b if i<3 else b.get_node("Tiro"),walking,amount if i==riding else 0.)
	hero.get_node("Contato").visible=riding<0
	var lift=(.309 if riding==3 else .694)+.045*abs(cos(walking))*amount if riding>=0 else 0.
	for n in ["Corpo","Perna1","Perna-1"]: hero.get_node(n).position.y=.92+lift
	animate_body(hero,walking,amount,riding,aim)
	hero.get_node("Corpo").position.y+=lift
	for i in 5:
		guns[i].visible=i==gun
		guns[i].rotation.x=-1.56
	ai(dt)
	camera_step(dt)
	if pressing or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_RIGHT)>.43: fire()
	progress()
	if autosave>=24: save(false)

func _process(dt):
	frame+=1
	if qa: qa.tick(dt)
	if menu=="": simulate(minf(.095,dt))
	elif menu in ["história","escolha","conversa","final"]:
		cine+=minf(.1,dt)
		var subject=people[npc].body if menu=="conversa" else hero
		var focus=subject.position+Vector3.UP*(1.47+(.74 if riding>=0 and subject==hero else 0.))
		var offset=Vector3(.91, .116, -2.47+.28*smoothstep(0,5,cine)).rotated(Vector3.UP,subject.rotation.y+.19*sin(.51*cine))
		if not passable(focus+offset,.02): offset=offset.rotated(Vector3.UP,1.49)
		cam.position=focus+offset
		cam.look_at(focus+Vector3(0,.13,0))
		cam.fov=38
	hud.queue_redraw()

func look(v):
	yaw-=v.x*.0041
	pitch=clampf(pitch-v.y*.0032,-.89,.51)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED and hero: save(false)
	if what==NOTIFICATION_WM_GO_BACK_REQUEST: action("pause")

func action(a):
	if a=="pause":
		if menu in ["escolha","final","história"]: return
		show_menu("pausa" if menu=="" else "")
		return
	if menu!="":
		if a=="up": selection=posmod(selection-1,options().size())
		if a=="down": selection=(selection+1)%options().size()
		if a=="use": choose(selection)
		return
	match a:
		"use": interact()
		"aim": aiming=not aiming
		"run": run=not run
		"gun": change_weapon()
		"fire": fire()
		"reload": reload_gun()
		"map": show_menu("mapa")
		"save": save()

func _input(e):
	if not hud: return
	if e is InputEventKey and e.pressed and not e.echo:
		var actions={KEY_ESCAPE:"pause",KEY_P:"pause",KEY_E:"use",KEY_ENTER:"use",KEY_UP:"up",KEY_DOWN:"down",KEY_M:"map",KEY_Q:"gun",KEY_R:"reload",KEY_SPACE:"fire",KEY_SHIFT:"run",KEY_F5:"save",KEY_F:"aim"}
		if actions.has(e.keycode): action(actions[e.keycode])
	if e is InputEventJoypadButton and e.pressed:
		var buttons={JOY_BUTTON_A:"use",JOY_BUTTON_X:"reload",JOY_BUTTON_Y:"gun",JOY_BUTTON_B:"pause",JOY_BUTTON_START:"pause",JOY_BUTTON_BACK:"map",JOY_BUTTON_LEFT_SHOULDER:"aim",JOY_BUTTON_RIGHT_SHOULDER:"fire",JOY_BUTTON_DPAD_DOWN:"down",JOY_BUTTON_DPAD_UP:"up",JOY_BUTTON_LEFT_STICK:"run"}
		if buttons.has(e.button_index): action(buttons[e.button_index])
	if e is InputEventMouseMotion and menu=="" and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT): look(e.relative)
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if not e.pressed: pressing=false
		elif not hud.click(e.position) and menu=="": pressing=true
	if e is InputEventScreenTouch:
		if not e.pressed:
			if left==e.index:
				left=-1
				stick=Vector2.ZERO
			if right==e.index: right=-1
			pressing=false
		elif not hud.click(e.position) and menu=="":
			if e.position.x<hud.size.x*.4:
				left=e.index
				touch_origin=e.position
			else: right=e.index
	if e is InputEventScreenDrag and menu=="":
		if e.index==left: stick=((e.position-touch_origin)/73.).limit_length()
		if e.index==right: look(e.relative)

const FIELDS=["hp","cash","honor","bounty","wanted","gun","bullets","reserve","stamina","bond","owned","saddles","riding","last_horse","quest","phase","endgame","tracking","sides","meat","fish","herb","camp","hour","weather","quality","scale_index","shadows","effects","view","grass","assist","shirt","last_bank","yaw","pitch","run"]
func save(manual=true):
	var state={"v":1,"pos":[],"colhidas":[]}
	for field in FIELDS: state[field]=get(field)
	for a in [hero]+rides: state.pos.append([a.position.x,a.position.y,a.position.z,a.rotation.y])
	for plant in items: state.colhidas.append(not plant.visible)
	var file=FileAccess.open(saving+".tmp",FileAccess.WRITE)
	if not file:
		say("Falha ao salvar")
		return
	file.store_string(JSON.stringify(state))
	file.close()
	var err=DirAccess.rename_absolute(ProjectSettings.globalize_path(saving+".tmp"),ProjectSettings.globalize_path(saving))
	if err!=OK:
		say("Falha ao salvar")
		return
	autosave=0.
	if manual: say("Partida salva")

func read_save(manual=false):
	if not FileAccess.file_exists(saving):
		if manual: say("Ainda não há uma partida salva")
		return
	var data=JSON.parse_string(FileAccess.get_file_as_string(saving))
	if not data is Dictionary or data.get("v")!=1: return
	for field in FIELDS:
		if not data.has(field): continue
		var val=data[field]
		if typeof(get(field))==TYPE_INT: val=int(val)
		if field in ["reserve","bullets","saddles"]: val=val.map(func(x): return int(x))
		set(field,val)
	var actors=[hero]+rides
	for i in actors.size():
		var p=data.pos[i]
		actors[i].position=Vector3(p[0],p[1],p[2])
		actors[i].rotation.y=p[3]
	for i in items.size(): items[i].visible=not data.colhidas[i]
	loading=0.
	waypoint=null
	for a in cops: a.body.hide()
	if wanted>0:
		cops[0].body.position=hero.position+Vector3(0,0,11)
		cops[0].body.show()
		cops[0].hp=80
	decorate()
	set_quality()
	if manual: say("Partida carregada")

func _exit_tree():
	if is_instance_valid(wind):
		wind.stop()
		wind.stream=null
	for a in audio:
		if is_instance_valid(a):
			a.stop()
			a.stream=null
