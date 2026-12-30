extends Control
var g
var regions=[]
var rye=preload("res://art/Rye.ttf")
var font=preload("res://art/Oswald.ttf")
const IVORY=Color("fff1ce")
const GOLD=Color("f5bd60")
const INK=Color("201912")
const SHADE=Color("17130ee0")
const RED=Color("cc4331")
const PAPER=Color("dfc692")
var cx
var cy
var map_origin=Vector2.ZERO
func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func label(p,s,px=21,col=IVORY,align=0,f=null,shade=true):
	if not f: f=font
	s=str(s)
	var offset=f.get_string_size(s,0,-1,px).x*align*.5
	p.x-=offset
	if shade: draw_string_outline(f,p+Vector2(0,1),s,0,-1,px,4,Color("170e09ad"))
	draw_string(f,p,s,0,-1,px,col)

func line(p,q,color,width=1.):
	draw_line(p,q,color,width,true)

func poly(pts,c):
	draw_colored_polygon(PackedVector2Array(pts),c)

func ring(p,r,c,width=2):
	draw_arc(p,r,0,TAU,72,c,width,true)

func diamond(p,r,c):
	poly([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p+Vector2(-r,0)],c)

func plate(rect,col=SHADE):
	var p=rect.position
	var w=rect.size.x
	var h=rect.size.y
	poly([p+Vector2(7,0),p+Vector2(w-3,1),p+Vector2(w,5),p+Vector2(w-5,h-4),p+Vector2(w-1,h-1),p+Vector2(6,h),p+Vector2(0,h-5),p+Vector2(3,h*.52),p+Vector2(0,2)],col)

func click(p):
	for data in regions:
		if data[0].has_point(p):
			var key=data[1]
			if key is int: g.choose(key)
			elif key=="fire": g.pressing=true
			elif key=="pin":
				var a=(p-map_origin)/1.53
				g.waypoint=Vector3(a.x,0,a.y)
				g.show_menu("")
			else: g.action(key)
			return true
	return g.menu!=""

func button(p,r,key,text="",big=false):
	draw_circle(p,r,Color("1c160ecc") if big else Color("241e18aa"))
	ring(p,r-3,GOLD if big else Color("ffefd5ae"),2)
	ring(p,r,Color("30241cd0"),1)
	if key=="fire" or key=="aim":
		ring(p,17,IVORY,2)
		for i in 4:
			var v=Vector2.RIGHT.rotated(i*PI*.5)
			line(p+v*11,p+v*24,IVORY,2)
		draw_circle(p,4 if big else 2,GOLD)
	elif key=="pause":
		for i in [-1,1]: line(p+Vector2(5*i,-10),p+Vector2(5*i,10),IVORY,4)
	else: label(p+Vector2(0,6),text,18,IVORY,1)
	regions.append([Rect2(p-Vector2(r,r),Vector2(2*r,2*r)),key])

func compass():
	var d=g.point()-g.hero.position
	var ang=wrapf(atan2(d.x,-d.z)+g.yaw,-PI,PI)
	var center=Vector2(cx,39)
	plate(Rect2(cx-184,15,368,51),Color("211b1494"))
	line(center+Vector2(-169,14),center+Vector2(169,14),Color("eddcb99a"))
	for j in 32:
		var x=wrapf(j*TAU/32+g.yaw,-PI,PI)*94.
		if abs(x)>155: continue
		if j%4==0: label(center+Vector2(x,6),["N","NE","L","SE","S","SO","O","NO"][j/4],16,GOLD if j==0 else IVORY,1,rye)
		else: line(center+Vector2(x,-4),center+Vector2(x,3),IVORY)
	poly([center+Vector2(-5,-23),center+Vector2(5,-23),center+Vector2(0,-15)],GOLD)
	diamond(center+Vector2(clampf(ang*94,-168,168),14),8,INK)
	diamond(center+Vector2(clampf(ang*94,-168,168),14),5,GOLD)
	if g.wanted>0:
		plate(Rect2(cx-147,75,294,55),Color("7a2019e8"))
		label(Vector2(cx,100),"PROCURADO",22,IVORY,1,rye)
		label(Vector2(cx,122),"RECOMPENSA   $ "+str(g.bounty)+"     •     "+str(ceili(g.wanted))+" s",16,GOLD,1)
	elif g.riding>=0:
		var i=g.riding
		plate(Rect2(cx-128,75,256,42))
		label(Vector2(cx,98),g.HORSES[i].to_upper()+"    ·    "+str(roundi(g.stamina[i]))+"%",17,IVORY,1)
		line(Vector2(cx-108,108),Vector2(cx-108+216*g.stamina[i]/100.,108),GOLD,3)

func world_map(p,big=false):
	var zoom=1.53 if big else 2.03
	var radius=240 if big else 73
	var player=Vector2(g.hero.position.x,g.hero.position.z)
	var o=p if big else p-player*zoom
	if big:
		draw_rect(Rect2(p-Vector2(242,242),Vector2(484,484)),PAPER)
		draw_rect(Rect2(p-Vector2(238,238),Vector2(476,476)),Color("775e41"),false,2)
	else:
		draw_circle(p,81,INK)
		draw_circle(p,76,PAPER)
		ring(p,78,GOLD,1)
	for i in range(-radius+4,radius-3,7):
		var l=radius-4 if big else sqrt(radius*radius-i*i)-1
		var z=(p.y+i-o.y)/zoom
		var y=p.y+i
		line(Vector2(p.x-l,y),Vector2(p.x+l,y),Color("60432117"))
		if abs(z+95)<6: line(Vector2(p.x-l,y),Vector2(p.x+l,y+1),Color("467c82"),8)
		if abs(o.x-p.x)<l-4:
			line(Vector2(o.x,y-3.5),Vector2(o.x,y+3.6),Color("a48153"),6)
			line(Vector2(o.x,y-3.5),Vector2(o.x,y+3.6),Color("fae6b4"),3)
	for b in g.w.cabanas:
		var x=o+b.get_center()*zoom
		if big or x.distance_to(p)<59:
			draw_rect(Rect2(x-b.size*zoom*.42,b.size*zoom*.84),Color("85613e"))
	if big:
		for entry in [[-74,-98,"Rio das Telhas"],[-63,-61,"Mina Seca"],[57,-44,"Acampamento"],[55,5,"Pó de Cobre"],[-84,65,"Ermo do Sal"],[74,102,"Serra Rubra"]]:
			label(o+Vector2(entry[0],entry[1])*zoom,entry[2],15,INK,1,rye,false)
		label(p+Vector2(-217,-203),"N",21,INK,1,rye,false)
	for h in g.rides:
		var x=o+Vector2(h.position.x,h.position.z)*zoom
		if big or x.distance_to(p)<70:
			draw_circle(x,4,INK)
			draw_circle(x,2,IVORY)
	for a in g.cops+[g.guard]:
		if not a.body.visible: continue
		var x=o+Vector2(a.body.position.x,a.body.position.z)*zoom
		if big or x.distance_to(p)<70: draw_circle(x,4,RED)
	var target=o+Vector2(g.point().x,g.point().z)*zoom
	var here=o+player*zoom
	for j in int(here.distance_to(target)/9):
		var v=here+here.direction_to(target)*9*j
		if big or v.distance_to(p)<71: draw_circle(v,1.4,Color("8c311d"))
	if not big: target=p+(target-p).limit_length(67)
	diamond(target,8,INK)
	diamond(target,5,Color("f59629"))
	var dir=Vector2(0,-1).rotated(-g.yaw)
	var lft=dir.orthogonal()
	poly([here+dir*12,here-dir*8+lft*8,here-dir*4,here-dir*8-lft*8],INK)
	poly([here+dir*7,here-dir*4+lft*4,here-dir*2,here-dir*4-lft*4],IVORY)
	if not big:
		ring(p,74,INK,2)
		label(p+Vector2(0,-77),"N",15,IVORY,1,rye)
		regions.append([Rect2(p-Vector2(80,80),Vector2(160,160)),"map"])

func play():
	var width=size.x
	var h=size.y
	var mid=size*.5
	compass()
	var d=roundi(g.flat(g.point()-g.hero.position).length())
	var sub=g.objective()+"   ·   "+str(d)+" m"
	var len=maxf(291,font.get_string_size(sub,0,-1,17).x+46)
	plate(Rect2(24,25,len,80))
	diamond(Vector2(47,51),12,GOLD)
	diamond(Vector2(47,51),6,INK)
	label(Vector2(69,59),g.title(),20,GOLD,0,rye)
	label(Vector2(41,88),sub,17)
	var rec=Rect2(width-227,24,153,59)
	plate(rec)
	label(Vector2(width-150,49),"%02d:%02d"%[int(g.hour),int(g.hour*60)%60],21,IVORY,1,rye)
	label(Vector2(width-150,72),g.CLIMAS[g.weather].to_upper(),14,GOLD,1)
	button(Vector2(width-47,53),25,"pause")
	var x=117
	var y=h-117
	if g.mobile:
		y=210
		x=101
	world_map(Vector2(x,y))
	var a=Vector2(x+94,y+34)
	if g.mobile: a=Vector2(30,324)
	plate(Rect2(a-Vector2(12,20),Vector2(161,49)))
	draw_circle(a+Vector2(3,-4),5,RED)
	draw_circle(a+Vector2(11,-4),5,RED)
	poly([a+Vector2(-2,-3),a+Vector2(16,-3),a+Vector2(7,8)],RED)
	line(a+Vector2(25,0),a+Vector2(133,0),Color("76604a"),7)
	line(a+Vector2(25,0),a+Vector2(25+1.08*g.hp,0),RED,7)
	label(a+Vector2(0,21),"$ "+str(g.cash)+"     •     HONRA  %+d"%g.honor,14)
	var ammo=Vector2(width-30,h-41 if not g.mobile else 158)
	plate(Rect2(ammo-Vector2(229,62),Vector2(230,79)))
	label(ammo-Vector2(13,32),g.GUNS[g.gun].to_upper(),18,GOLD,2)
	if g.gun<4:
		for i in g.MAG[g.gun]:
			var v=ammo+Vector2(-209+11*i,-12)
			var c=GOLD if i<g.bullets[g.gun] else Color("615344")
			line(v,v+Vector2(0,14),c,6)
			draw_circle(v,3,c)
		label(ammo+Vector2(-12,2),"Recarga…" if g.loading>0 else "%02d / %02d"%[g.bullets[g.gun],g.reserve[g.gun]],24,IVORY,2,rye)
	else: label(ammo+Vector2(-12,1),"CORPO A CORPO",17,IVORY,2)
	if g.mobile:
		var v=g.touch_origin if g.left>=0 else Vector2(148,h-122)
		draw_circle(v,73,Color("201c1855"))
		ring(v,72,Color("fff5da8a"))
		draw_circle(v+g.stick*47,29,Color("fff1d89a"))
		button(Vector2(width-110,h-133),55,"fire","",true)
		button(Vector2(width-84,h-261),37,"aim")
		button(Vector2(width-206,h-226),40,"gun","Arma")
		button(Vector2(width-227,h-101),39,"reload","Recar.")
		button(Vector2(280,h-105),36,"run","Passo" if g.run else "Correr")
	var c=g.context()
	if c:
		var str1=("E    " if not g.mobile else "")+c[0]
		var length=font.get_string_size(str1,0,-1,23).x+65
		var rect=Rect2(cx-length*.5,h-102,length,59)
		plate(rect)
		label(Vector2(cx,h-65),str1,23,GOLD,1)
		regions.append([rect,"use"])
	if g.timer>0:
		var wid=font.get_string_size(g.notice,0,-1,20).x+56
		plate(Rect2(cx-wid*.5,h-164,wid,47))
		label(Vector2(cx,h-133),g.notice,20,IVORY,1)
	var col=RED if g.aim_target and g.aim_target.kind!="civil" else IVORY
	if g.aiming or g.delay>0 or g.aim_target:
		for i in 4:
			var v=Vector2.RIGHT.rotated(i*PI*.5+(.78 if g.hit else 0.))
			line(mid+v*5,mid+v*14,INK,4)
			line(mid+v*5,mid+v*14,col,2)
	draw_circle(mid,3,INK)
	draw_circle(mid,1.8,IVORY)
	if g.pain>0: draw_rect(Rect2(Vector2.ZERO,size),Color(.52,.03,.01,g.pain*.49))
	if g.effects and g.weather in [1,3,4]:
		for i in 115:
			var k=Vector2(fposmod(i*218.356-g.t*74,width),fposmod(i*473.78+g.t*(64 if g.weather==4 else 722),h))
			if g.weather==4: draw_circle(k,2.,Color("ffffffa9"))
			else: line(k,k+Vector2(-3,20),Color("c3dce78a"))
		if g.weather==3 and fmod(g.t,6)<.127: draw_rect(Rect2(Vector2.ZERO,size),Color("e9f8ff5b"))

func menu():
	var m=g.menu
	var mid=cx
	if not m in ["história","escolha","conversa","final"]: draw_rect(Rect2(Vector2.ZERO,size),Color("14120ebf"))
	var desc=""
	var title="Fronteira Selvagem"
	var sub="PÓ DE COBRE     •     VALE DA CINZA"
	if m=="mapa":
		mid=cx+277
		map_origin=Vector2(cx-240,cy)
		world_map(map_origin,true)
		regions.append([Rect2(map_origin-Vector2(240,240),Vector2(480,480)),"pin"])
		title="Diário"
		sub="TOQUE NO MAPA PARA MARCAR O DESTINO"
		desc=g.title()+"\n"+g.objective()+"\n"+g.act()[3]+" — "+g.act()[4]
	elif m=="gráficos": title="Gráficos"
	elif m=="loja": title=g.w.nomes[g.shop]
	elif m=="estábulo": title="Estábulo"
	elif m=="controles":
		title="Controles"
		desc="Arraste à esquerda para andar e à direita para olhar. Toque no mapa para escolher a missão.\n\nWASD  •  andar     |     Botão direito  •  olhar\nE  •  interagir     |     Q  •  trocar arma     |     R  •  recarregar\nEspaço  •  disparar     |     F  •  mirar     |     M  •  mapa\n\nControle   A  •  ação     X  •  recarga     Y  •  arma\nLB  •  mira     RT  •  fogo     Start  •  pausa"
	elif m=="escolha":
		title="O custo da água"
		desc="Lia — Com esse livro podemos provar a fraude. Se Bentes comprar seu silêncio, quem vai dar de beber ao vale?"
	elif m=="história":
		title=g.act()[0]
		sub="CAPÍTULO   %02d"%[g.quest+1]
		desc=g.act()[3]+" — "+g.act()[4]+"\n\n"+g.objective()
	elif m=="conversa":
		title=g.PEOPLE[g.npc].split(" • ")[0]
		sub=g.PEOPLE[g.npc].to_upper()
		desc=g.dialog
	elif m=="final":
		title="Epílogo"
		desc=g.Story.FINAIS[g.endgame]
	elif m=="acampamento":
		title="Acampamento"
		sub="ABRIGO  %d     •     ERVAS  %d     •     CARNE  %d     •     PEIXES  %d"%[g.camp,g.herb,g.meat,g.fish]
	var opts=g.options()
	if m in ["história","escolha","conversa","final"]:
		draw_rect(Rect2(0,0,size.x,95),Color("120f0d"))
		draw_rect(Rect2(0,size.y-185,size.x,185),Color("120f0d"))
		label(Vector2(cx,36),sub,17,GOLD,1)
		label(Vector2(cx,76),title,29,IVORY,1,rye)
		draw_multiline_string(font,Vector2(cx-505,size.y-146),desc,HORIZONTAL_ALIGNMENT_CENTER,1010,22,3,IVORY,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)
		for i in opts.size():
			var x=mid+(i-.5*(opts.size()-1))*391
			var r=Rect2(x-185,size.y-76,370,53)
			plate(r,Color("ae4528") if i==g.selection else Color("463827"))
			label(Vector2(x,size.y-41),opts[i],22,IVORY,1)
			regions.append([r,i])
		return
	var panel=Rect2(mid-246,cy-307,492,614)
	plate(panel,Color("201913f3"))
	draw_rect(panel.grow(-10),Color("bb925bd6"),false,1.5)
	label(Vector2(mid,cy-249),title,mini(34,int(704./title.length())),GOLD,1,rye)
	label(Vector2(mid,cy-213),sub,17,IVORY,1)
	line(Vector2(mid-175,cy-190),Vector2(mid+175,cy-190),Color("a27e4f"))
	diamond(Vector2(mid,cy-190),6,GOLD)
	if desc:
		draw_multiline_string(font,Vector2(mid-196,cy-148),desc,HORIZONTAL_ALIGNMENT_CENTER,392,19,12,IVORY,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)
	for i in opts.size():
		var y=cy+255-(opts.size()-i)*58
		var r=Rect2(mid-204,y,408,51)
		var selected=i==g.selection
		plate(r,Color("ae4528") if selected else Color("493929a4"))
		label(Vector2(mid,y+34),opts[i],22,IVORY,1)
		regions.append([r,i])
	label(Vector2(mid,cy+273),"$ "+str(g.cash)+"     •     HONRA  %+d"%g.honor,16,GOLD,1)

func _draw():
	if not g or not g.hero: return
	cx=size.x*.5
	cy=size.y*.5
	regions.clear()
	if g.menu=="": play()
	else: menu()
