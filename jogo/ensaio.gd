extends RefCounted
# Controlador de bancada. Nunca é ativado pela interface do jogador.
var g
var failures=0
var count=0
var start
var loads=[]
var last=0
func shot(name):
	g.get_viewport().get_texture().get_image().save_png("/workspace/Entrega/"+name+".png")
func check(cond,n):
	count+=1
	if not cond: failures+=1
	print("OK " if cond else "FALHA ",n)

func silence_before_exit():
	g.silent=true
	g.wind.stop()
	for clip in g.audio: clip.stop()

func tick(dt):
	var f=g.frame
	if g.test=="qa" and f==3: test()
	if g.test=="foto" or g.test=="toque":
		if f==5: shot("01-cidade" if g.test=="foto" else "05-toque")
		if f==6: g.show_menu("gráficos")
		if f==8:
			shot("04-graficos")
			g.show_menu("")
			g.hero.position=Vector3(0,0,-38)
			g.riding=0
			g.yaw=-.27
			g.pitch=-.17
		if f==12:
			shot("02-cavalo")
			g.riding=-1
			g.hero.position=Vector3(9,0,-42)
			g.hour=18.4
			g.yaw=-.35
			g.pitch=-.14
		if f==16:
			shot("03-acampamento")
			g.show_menu("mapa")
		if f==19:
			shot("06-mapa")
			g.show_menu("escolha")
		if f==21: silence_before_exit()
		if f==24:
			shot("07-escolha")
			g.get_tree().quit()
	if g.test=="medir":
		if f==6:
			start=Time.get_ticks_usec()
			last=start
		if f==69: g.get_tree().quit()
		if f>6 and f<=66:
			var now=Time.get_ticks_usec()
			loads.append((now-last)*.001)
			last=now
			g.stick=Vector2(0,-1)
			if f==66:
				loads.sort()
				print("METRICAS ",JSON.stringify({"frames":60,"fps":60000000./(now-start),"mediana_ms":loads[30],"p95_ms":loads[56],"ram_godot":OS.get_static_memory_usage(),"draws":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"triangulos":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)}))
				silence_before_exit()
	if g.test=="filme": record_run(f)

func wait_sim(n):
	for j in n: g.simulate(.05)
func test():
	g.silent=true
	var base=g.hero.position
	var npc=g.people[1].body.position
	var animal=g.beasts[0].body.position
	var hour=g.hour
	g.stick=Vector2(0,-1)
	wait_sim(10)
	g.stick=Vector2(0,0)
	check(g.hero.position.z<base.z-2,"deslocamento")
	check(npc!=g.people[1].body.position and g.people.size()==10,"rotina de dez moradores")
	wait_sim(14)
	check(animal!=g.beasts[0].body.position,"cervos em movimento")
	check(g.hour>hour,"relógio")
	var old=g.cam.position
	g.look(Vector2(117,36))
	wait_sim(1)
	check(g.cam.position.distance_to(old)>1,"câmera orbital")
	g.yaw=0
	g.pitch=-.083
	g.hero.position=g.rides[0].position+Vector3(.8,0,0)
	g.action("use")
	g.stick=Vector2(0,-1)
	wait_sim(9)
	g.stick=Vector2(0,0)
	check(g.riding==0 and g.stamina[0]<100 and g.bond[0]>0 and g.rides[0].position.z<15,"montar, galopar e criar vínculo")
	g.action("use")
	check(g.riding==-1,"desmontar")
	g.hero.position=g.rides[1].position
	g.action("use")
	check(g.riding==1 and g.wanted>0 and g.cops[0].body.visible,"furto de cavalo")
	var before=g.dist(g.cops[0].body)
	wait_sim(16)
	check(g.dist(g.cops[0].body)<before,"perseguição ativa")
	g.action("use")
	g.hero.position=g.rides[3].position
	g.action("use")
	check(g.riding==3 and g.bounty>=24,"roubo de carroça")
	g.stick=Vector2(.6,.8)
	wait_sim(19)
	g.stick=Vector2(0,0)
	g.hero.position=g.w.locais[5]
	wait_sim(1)
	check(g.sides[1] and g.wanted==0,"secundária Frete sem dono")
	g.action("use")
	g.hero.position=Vector3(0,0,-22)
	g.yaw=0
	g.pitch=-.04
	wait_sim(2)
	g.action("fire")
	check(g.bullets[0]==5 and g.guard.hp==36,"mira, dano e munição")
	g.action("reload")
	wait_sim(29)
	check(g.bullets[0]==6 and g.reserve[0]==41,"recarga")
	g.action("gun")
	g.action("fire")
	check(g.phase==1 and not g.guard.body.visible,"rifle, combate e livro")
	g.yaw=1.57
	for i in [2,3,4]:
		wait_sim(18)
		g.action("gun")
		g.action("fire")
		check(g.gun==i and g.delay>0,"ataque "+g.GUNS[i])
	g.hero.position=g.w.CAMP
	wait_sim(1)
	check(g.menu=="escolha","escolha narrativa")
	g.choose(0)
	check(g.quest==1 and g.honor>0,"principal O livro das águas")
	g.choose(0)
	g.gun=1
	g.delay=0.
	g.hero.position=Vector3(-3,0,-35)
	g.beasts[0].body.position=Vector3(-3,0,-47)
	g.yaw=0
	g.pitch=-.059
	wait_sim(1)
	g.action("fire")
	check(g.meat==1,"caça")
	g.hero.position=g.w.CAMP
	wait_sim(1)
	check(g.sides[0] and g.meat==0,"secundária Carne para o rancho")
	g.action("use")
	check(g.menu=="acampamento","menu do acampamento")
	g.choose(1)
	check(g.camp==1,"melhoria do abrigo")
	g.action("pause")
	g.choose(2)
	g.choose(0)
	check(g.menu=="gráficos" and g.quality==3,"menu gráfico")
	g.action("pause")
	g.action("map")
	g.choose(0)
	check(g.menu=="" and g.tracking==0,"mapa e rastreamento")
	g.action("save")
	var money=g.cash
	g.cash=0
	g.quest=0
	g.hero.position=Vector3.ZERO
	g.action("pause")
	g.choose(5)
	check(g.cash==money and g.quest==1 and g.close(g.w.CAMP),"salvar e carregar")
	g.autosave=25.
	wait_sim(1)
	check(g.autosave==0,"salvamento automático")
	g.hour=23.99
	g.next_weather=0
	wait_sim(11)
	check(g.hour<1 and g.weather==1,"meia-noite e chuva")
	g.hero.position=Vector3(2,0,-87)
	g.action("use")
	check(g.fish==1,"pesca")
	var touch=InputEventScreenTouch.new()
	touch.index=1
	touch.position=Vector2(210,520)
	touch.pressed=true
	g._input(touch)
	var drag=InputEventScreenDrag.new()
	drag.index=1
	drag.position=Vector2(210,406)
	g._input(drag)
	check(g.stick.y<-.9,"evento de toque e arraste")
	touch.pressed=false
	g._input(touch)
	var joy=InputEventJoypadButton.new()
	joy.pressed=true
	joy.button_index=JOY_BUTTON_Y
	g._input(joy)
	check(g.gun==2,"evento do botão Y")
	campaign()
	print("TOTAL ",count," FALHAS ",failures)
	g.get_tree().quit(failures)


func go(x,z):
	var v=Vector3(x,0,z)-g.flat(g.hero.position)
	var u=v.rotated(Vector3.UP,-g.yaw)
	g.stick=Vector2(u.x,u.z).limit_length()

func record_run(f):
	g.stick=Vector2.ZERO
	if f<15: g.yaw=-.14*float(f)/15.
	elif f<35: go(3.34,17.9)
	elif f==35: g.action("use")
	elif f<53: g.yaw=lerpf(-.14,0.,(f-35.)/18.)
	elif f<102: go(-.6,-19.)
	elif f==102: g.action("use")
	elif f<=112: g.yaw=.073*float(f-102)/10
	elif f==116: g.action("aim")
	elif f==125: g.action("fire")
	elif f==137: g.action("gun")
	elif f==150: g.action("fire")
	elif f==161: g.action("aim")
	elif f==167: g.action("use")
	elif f<167: pass
	elif f<214:
		go(-1.69,-52.)
		g.pitch=lerpf(g.pitch,-.174,.12)
	elif f<253:
		g.yaw=lerpf(.073,PI,smoothstep(214.,253.,float(f)))
	elif f<335:
		go(-2.81,10.71)
	elif f==335: g.action("use")
	elif f==349: g.action("use")
	elif f<349: pass
	elif f<367:
		g.pitch=-.215
	elif f<409: go(-1.34,34.)
	elif f<448:
		g.yaw=lerpf(PI,TAU,smoothstep(409.,448.,float(f)))
	elif f<495:
		go(1.4,18)
	elif f==495: g.action("gun")
	elif f==508: g.action("gun")
	elif f==523: g.action("reload")
	elif f==535: silence_before_exit()
	elif f==538: g.get_tree().quit()
	if f%15==0: print("QUADRO ",f," ",g.hero.position," montaria ",g.riding," fase ",g.phase," procurado ",g.wanted," energia ",g.hp)

func campaign():
	# Teste de integração. Coloca o jogador perto de cada objetivo e
	# valida as transições, sem simular as viagens entre os capítulos.
	g.menu=""
	g.riding=-1
	g.hour=15
	g.wanted=0
	g.weather=0
	for j in range(1,20):
		if g.quest!=j: break
		var act=g.act()
		var p=act[1]
		g.hero.position=g.w.ground(p.x,p.z)
		g.gun=1
		g.loading=0
		g.delay=0
		g.bullets[1]=8
		g.yaw=0
		g.pitch=-.04
		match act[5]:
			"cavalo": g.riding=0
			"caca": g.meat=1
			"carroca": g.riding=3
			"fuga":
				g.wanted=.01
				wait_sim(1)
			"escolta": g.escort.position=p+Vector3(-2,0,0)
			"combate","duelo":
				g.hero.position=g.w.ground(p.x-.61,p.z+9)
				if act[5]=="duelo":
					wait_sim(1)
					g.fire()
					check(g.bullets[1]==8,"bloqueio antes do saque")
					wait_sim(51)
				g.hero.position.y=g.guard.body.position.y
				g.camera_step(.1)
				g.fire()
		if g.quest==j: g.progress()
		if g.menu=="escolha": g.choose(0)
		check(g.quest==j+1,"capítulo %d • "%[j+1]+act[0])
		if g.menu=="história": g.choose(0)
		g.riding=-1
	check(g.endgame==2 and g.menu=="final","final Terra comum")
	for i in [0,1]:
		g.quest=19
		g.honor=-21
		g.show_menu("escolha")
		g.choose(1-i)
		check(g.endgame==i,"final alternativo "+str(i))
