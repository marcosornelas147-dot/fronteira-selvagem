extends SceneTree
# Teste com uma janela de jogo, eventos multitoque e redesenho entre ações.
var g
var failures=0
func _initialize(): call_deferred("run")
func check(ok,msg):
	if not ok: failures+=1
	print("OK " if ok else "FALHA ",msg)
func tap(x,y,idx=0,pressed=true):
	var e=InputEventScreenTouch.new()
	e.position=Vector2(x,y)
	e.index=idx
	e.pressed=pressed
	root.push_input(e,true)
func drag(x,y,dx,dy,idx):
	var e=InputEventScreenDrag.new()
	e.position=Vector2(x,y)
	e.relative=Vector2(dx,dy)
	e.index=idx
	root.push_input(e,true)
func press(x,y):
	tap(x,y)
	await RenderingServer.frame_post_draw
	tap(x,y,0,false)
	await RenderingServer.frame_post_draw
func run():
	g=preload("res://Vale.tscn").instantiate()
	g.mobile=true
	g.saving="user://integracao-temporaria.json"
	if FileAccess.file_exists(g.saving): DirAccess.remove_absolute(ProjectSettings.globalize_path(g.saving))
	root.add_child(g)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var x=g.hud.size.x
	var y=g.hud.size.y
	print("VIEW ",x," × ",y)
	var pos=g.hero.position
	tap(120,y-100,0)
	drag(120,y-222,0,-122,0)
	tap(x*.6,260,1)
	drag(x*.6+40,256,40,-4,1)
	for i in 3: await RenderingServer.frame_post_draw
	tap(120,y-222,0,false)
	tap(x*.6+40,256,1,false)
	check(g.hero.position.distance_to(pos)>.25 and absf(g.yaw)>.08,"câmera e deslocamento simultâneos")
	await press(x-206,y-226)
	check(g.gun==1,"trocar arma")
	await press(x-110,y-133)
	check(g.bullets[1]<8,"disparar com botão")
	await press(x-227,y-101)
	check(g.loading>0,"iniciar recarga")
	await press(x-47,53)
	check(g.menu=="pausa","abrir pausa")
	await press(x*.5,y*.5-7)
	check(g.menu=="gráficos","abrir gráficos")
	var q=g.quality
	await press(x*.5,y*.5-126)
	check(g.quality!=q,"alterar predefinição")
	await press(x*.5,y*.5+217)
	check(g.menu=="pausa","voltar")
	await press(x*.5,y*.5+108)
	check(g.menu=="" and FileAccess.file_exists(g.saving),"salvar por toque")
	await press(101,210)
	check(g.menu=="mapa","abrir mapa")
	await press(x*.5-340,y*.5-60)
	check(g.waypoint!=null and g.menu=="","marcar destino")
	g.wind.stop()
	for player in g.audio: player.stop()
	g.silent=true
	for i in 3: await RenderingServer.frame_post_draw
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.saving))
	print("FALHAS ",failures)
	quit(failures)
