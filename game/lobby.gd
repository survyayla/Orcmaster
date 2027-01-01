extends Control

const CAMP = preload("res://ui/camp.png")
const TITLE = preload("res://ui/cinzel.ttf")
const IVORY = Color("fff0ce")
const GOLD = Color("e7be79")
const EDGE = Color("987348")
const DIM = Color("c1c3c9")
const INK = Color("0b1019ed")
const DARK = Color("050910")
const CHAPTERS = ["Kırık Kapı", "Kül Köprüsü", "Son Ocak", "Cüruf Yolu", "Zincir Avlusu",
	"Körükler", "Demir Geçit", "Kül Sarnıcı", "İç Sur", "Köz Tahtı"]
const MENU = ["Karakter","Envanter","Ekipman","Yetenekler","Kostümler","Demirci","Rünler",
	"Mücevherler","Evcil Hayvanlar","Başarımlar","Mağaza","Sandıklar","Sıralama","Ödüller","Hedefler"]
const MODES = {
	"PvE": ["Macera","Hikâye","Günlük Zindan","Sonsuz Kule"],
	"PvP": ["1v1 Düello","3v3 Arena","Dereceli Savaş","Lonca Savaşı"],
	"Co-op": ["İkili Zindan","Boss Raid","Lonca Baskını","Ortak Görevler"]
}

const Progress=preload("res://bridge/progress.gd")
const STAGES=[Progress.GATE,Progress.BRIDGE]
var bridge_save:=Progress.new()
var icons := {}
var areas := {}
var pages: Array[String] = []
var pressed := ""
var hover := ""
var message := ""
var message_time := 0.0
var clock := 0.0
var ui_scale := 1.0
var w := 1280.0
var h := 720.0
var sans: Font
var shade := GradientTexture2D.new()
var vertical := GradientTexture2D.new()
var bottom := GradientTexture2D.new()
var prefs := ConfigFile.new()
var preview: SubViewport

func _ready():
	sans = get_theme_default_font()
	shade.gradient = Gradient.new()
	shade.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	shade.fill_to = Vector2.RIGHT
	for gradient in [vertical,bottom]:
		gradient.gradient = shade.gradient
		gradient.fill_to = Vector2.DOWN
	bottom.fill_from = Vector2.DOWN
	bottom.fill_to = Vector2.ZERO
	prefs.load("user://hud.cfg")
	apply_settings()
	resized.connect(queue_redraw)
	get_tree().auto_accept_quit = false

func apply_settings():
	Engine.max_fps = prefs.get_value("game","fps",30)
	AudioServer.set_bus_mute(0, not prefs.get_value("game","sound",true))

func _process(dt):
	clock += dt
	message_time = maxf(0,message_time-dt)
	if message_time==0 and message!="":
		message=""
		queue_redraw()
	if pages.is_empty() or message_time>0 or preview or pages.back()=="Macera":
		queue_redraw()

func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST or what==NOTIFICATION_WM_CLOSE_REQUEST:
		if pages.is_empty():
			get_tree().quit()
		else:
			back()

func _unhandled_key_input(e):
	if e.is_action_pressed("ui_cancel"):
		back()
	elif e.is_action_pressed("ui_accept") and pages.is_empty():
		act("Sefer")

func back():
	if preview:
		preview.queue_free()
		preview = null
	pressed = ""
	if not pages.is_empty():
		pages.pop_back()
	message_time = 0
	hover = ""
	queue_redraw()

func at_point(p: Vector2) -> String:
	for key in areas:
		if areas[key].has_point(p/ui_scale):
			return key
	return ""

func _gui_input(event):
	if event is InputEventMouseMotion:
		if pressed=="Döndür" and preview:
			preview.angle -= event.relative.x*.012/ui_scale
			return
		hover = at_point(event.position)
		mouse_default_cursor_shape = CURSOR_ARROW if hover=="" else CURSOR_POINTING_HAND
		queue_redraw()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		var key := at_point(event.position)
		if event.pressed:
			pressed = key
		else:
			if key!="" and pressed==key:
				act(key)
			pressed = ""
		queue_redraw()

func act(key: String):
	message_time = 0
	hover = ""
	match key:
		"Geri": back()
		"Başlat":
			get_tree().auto_accept_quit = true
			var bridge:bool = not pages.is_empty() and pages.back()=="Kül Köprüsü"
			get_tree().change_scene_to_file("res://bridge/bridge.tscn" if bridge else "res://arena.tscn")
		"1-1","1-2":
			if not pages.is_empty() and pages.back() in CHAPTERS: pages.pop_back()
			pages.append(CHAPTERS[int(key=="1-2")])
		"Harita":
			pages.pop_back()
			if pages.is_empty() or pages.back()!="Macera": pages.append("Macera")
		"Zırh","Kılıç":
			message="N +0 "+key+"   ·   %20"
			message_time=2.3
		"Ses","FPS","Köz":
			if key=="FPS":
				prefs.set_value("game","fps",60 if Engine.max_fps==30 else 30)
			else:
				var field := "sound" if key=="Ses" else "embers"
				prefs.set_value("game",field,not prefs.get_value("game",field,true))
			prefs.save("user://hud.cfg")
			apply_settings()
		"Sefer","Hedefler":
			pages.append(CHAPTERS[suggested_stage()])
		"Warrior":
			preview = preload("res://fitting_room.gd").new()
			add_child(preview)
			pages.append(key)
		"Odak":
			preview.close_up = not preview.close_up
		"Döndür":
			pass
		"Menü","PvE","Co-op","PvP","Ayarlar","Macera":
			pages.append(key)
		_:
			message = key+"   ·   Yakında"
			if key in ["Ekipman","Yetenekler","Demirci"] and not suggested_stage():
				message = key+"   ·   Kırık Kapı sonrası planlanıyor"
			if key.begins_with("1-"):
				message = CHAPTERS[int(key.substr(2))-1]+"   ·   Yakında"
			if key.begins_with("Sandık "):
				var target:=int(key.substr(7))
				message="%d yıldız gerekli"%target
				if target==5 and bridge_save.stars()+bridge_save.stars(Progress.GATE)>=5:
					message="Ödül alındı" if bridge_save.value("chest5") else ("+40 altın    +2 demir" if bridge_save.claim_chest() else "Ödül kaydedilemedi")
			if key in ["Altın","Demir"]:
				message = key+"   ·   Bölüm zaferlerinden kazanılır"
			message_time = 2.3
	queue_redraw()

# HUD coordinates use a 1280 × 720 safe area, expanded on wider screens.
func region(key: String, r: Rect2):
	areas[key] = r
	if key==pressed or key==hover:
		draw_rect(r.grow(-3),Color(1,0.82,0.53,0.13 if key==pressed else 0.06))

func text_line(value: String, p: Vector2, px: int, tint:=IVORY, serif:=false, center:=false):
	var font: Font = TITLE if serif else sans
	if center:
		p.x -= font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x/2
	p = p.round()
	draw_string(font,p+Vector2(1,2),value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("05070be0"))
	draw_string(font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)

func icon(id: String, pos: Vector2, width: float, tint:=IVORY):
	if not icons.has(id):
		icons[id] = load("res://ui/icons/"+id+".svg")
	var r := Rect2(pos-Vector2.ONE*width/2,Vector2.ONE*width)
	draw_texture_rect(icons[id],Rect2(r.position+Vector2(1,2),r.size),false,DARK)
	draw_texture_rect(icons[id],r,false,tint)

func diamond(p: Vector2, r: float, tint:=GOLD):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),tint)

func frame(r: Rect2, fill:=INK, border:=EDGE, cut:=8.0):
	var a := r.position
	var b := r.end
	var corners := PackedVector2Array([a+Vector2(cut,0), Vector2(b.x-cut,a.y),
		Vector2(b.x,a.y+cut),b-Vector2(0,cut),b-Vector2(cut,0),
		Vector2(a.x+cut,b.y),Vector2(a.x,b.y-cut),a+Vector2(0,cut)])
	draw_colored_polygon(corners,fill)
	corners.append(corners[0])
	draw_polyline(corners,border,1.2,true)

func seal(p: Vector2, radius: float, tint:=INK):
	draw_circle(p,radius+2,DARK)
	draw_circle(p,radius,tint)
	draw_arc(p,radius,0,TAU,64,GOLD,1.4,true)
	draw_arc(p,radius-4,0,TAU,64,EDGE,1,true)

func lock(p: Vector2):
	draw_circle(p,10,DARK)
	icon("padlock",p,15,Color("dec599"))

func _draw():
	ui_scale = minf(size.x/1280,size.y/720)
	if ui_scale<=0: return
	w = size.x/ui_scale
	h = size.y/ui_scale
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*ui_scale)
	areas.clear()
	if not pages.is_empty() and (pages.back()=="Macera" or pages.back() in CHAPTERS):
		draw_campaign(pages.back())
		return
	var art_size := Vector2(CAMP.get_size())*maxf(w/CAMP.get_width(),h/CAMP.get_height())
	var offset := Vector2((w-art_size.x)*0.5,(h-art_size.y)*0.12)
	draw_texture_rect(CAMP,Rect2(offset,art_size),false)
	if prefs.get_value("game","embers",true):
		embers(offset+art_size*Vector2(0.75,0.765))
	# Vignettes keep typography clear against the moon and camp lights.
	draw_texture_rect(shade,Rect2(0,0,325,h),false,Color("050810ac"))
	draw_texture_rect(shade,Rect2(w-184,0,-184,h),false,Color("050810b4"))
	draw_texture_rect(vertical,Rect2(0,0,w,114),false,Color("050810d4"))
	draw_texture_rect(bottom,Rect2(0,h-155,w,155),false,Color("050810ff"))
	draw_header()
	draw_quests()
	draw_shortcuts()
	draw_footer()
	if not pages.is_empty():
		areas.clear()
		draw_rect(Rect2(0,0,w,h),Color("02060ac7"))
		draw_dialog(pages.back())
	if message_time>0:
		frame(Rect2(w/2-245,h-115,490,46),INK,GOLD)
		text_line(message,Vector2(w/2,h-85),18,IVORY,false,true)

func embers(source: Vector2):
	for i in 48:
		var t := fposmod(i*0.618+clock*(0.24+i%5*0.026),1.0)
		var p := source+Vector2(sin(i*72.2)*46+t*58+sin(t*6+i)*9,-t*(78+i%8*15))
		var alpha := sin(t*PI)*0.85
		draw_circle(p,3.5,Color(1,0.29,0.04,alpha*0.12))
		draw_circle(p,0.7+0.4*(i%3),Color(1,0.66,0.21,alpha))

func draw_header():
	var c := Vector2(65,59)
	draw_texture_rect(shade,Rect2(58,21,265,74),false,Color("080c18c5"))
	diamond(c,53,EDGE)
	diamond(c,51,INK)
	seal(c,41,Color("541c26"))
	icon("spartan-helmet",c,58)
	diamond(c+Vector2.DOWN*43,6)
	text_line("Warrior",Vector2(124,49),26,IVORY,true)
	text_line("Sv. 1",Vector2(254,48),16,GOLD)
	draw_line(Vector2(122,58),Vector2(287,58),EDGE,1)
	diamond(Vector2(122,58),3)
	icon("crossed-swords",Vector2(136,76),22,GOLD)
	text_line("800 CP",Vector2(155,83),19,GOLD)
	region("Warrior",Rect2(12,10,280,100))
	for i in 4:
		var x := w/2-239+i*124
		frame(Rect2(x,25,106,34),Color("070e17de"),Color("866f4c"),6)
		var tint: Color = [Color("ffd059"),Color("cee3ef"),Color("78ddff"),Color("ffc86d")][i]
		icon(["coins","metal-bar","cut-diamond","heavy-lightning"][i],Vector2(x+18,42),31,tint)
		text_line(str(bridge_save.value(["gold","iron"][i])) if i<2 else "—",Vector2(x+60,49),19,IVORY,false,true)
		if i>=2: lock(Vector2(x+95,42))
		region(["Altın","Demir","Elmas","Enerji"][i],Rect2(x-4,14,115,56))
		var p := Vector2(w-220+i*57,43)
		seal(p,21)
		icon(["ringing-bell","chat-bubble","envelope","big-gear"][i],p,25)
		if i<3: lock(p+Vector2(15,16))
		region(["Bildirimler","Sohbet","Posta","Ayarlar"][i],Rect2(p-Vector2.ONE*26,Vector2.ONE*52))

func draw_quests():
	var y := h*0.39
	var base := Vector2(26,y)
	frame(Rect2(base,Vector2(280,90)),Color("090f1bec"),GOLD,10)
	draw_rect(Rect2(base+Vector2(3,11),Vector2(3,68)),Color("bb3430"))
	var badge := base+Vector2(39,45)
	diamond(badge,28,EDGE)
	diamond(badge,26,Color("691e29"))
	icon("tattered-banner",badge,33)
	text_line("ANA GÖREV",base+Vector2(78,34),15,GOLD,true)
	text_line("1-2   Kül Köprüsü" if suggested_stage() else "1-1   Kırık Kapı",base+Vector2(77,66),20)
	draw_polyline(PackedVector2Array([base+Vector2(252,37),base+Vector2(260,45),base+Vector2(252,53)]),GOLD,2,true)
	region("Hedefler",Rect2(base,Vector2(280,90)))
	for i in 2:
		var a := base+Vector2(0,100+i*54)
		var title := "Günlük Görevler" if i==0 else "Haftalık Görevler"
		frame(Rect2(a,Vector2(242,48)),Color("0a111cda"),Color("736448"),5)
		icon("scroll-unfurled" if i==0 else "calendar",a+Vector2(28,24),26,DIM)
		text_line(title,a+Vector2(52,30),17,DIM)
		icon("padlock",a+Vector2(219,24),16,GOLD)
		region(title,Rect2(a,Vector2(242,48)))

func draw_shortcuts():
	for i in 3:
		var p := Vector2(w-73,h/2-122+i*114)
		var title: String = ["Etkinlikler","Giriş Ödülü","Mağaza"][i]
		diamond(p,41,EDGE)
		diamond(p,39,DARK)
		seal(p,32,Color("18202b"))
		icon(["knight-banner","present","open-treasure-chest"][i],p,41,GOLD)
		lock(p+Vector2(25,20))
		text_line(title,p+Vector2(0,57),17,IVORY,false,true)
		region(title,Rect2(p-Vector2(56,43),Vector2(112,106)))

func draw_footer():
	var y := h-99
	draw_rect(Rect2(0,y,w,99),Color("080d16e0"))
	draw_line(Vector2(0,y),Vector2(w,y),EDGE,1.4)
	draw_line(Vector2(0,y+4),Vector2(w,y+4),Color("75604685"))
	for i in 5:
		var p := Vector2(64+i*109,y+39)
		var title: String = ["Menü","Arkadaşlar","Lonca","Kamp","PvP"][i]
		if i==4: p.x=w-463
		footer_item(title,["menu","three-friends","knight-banner","campfire","sword-clash"][i],p,i!=0)
	footer_item("Co-op","backup",Vector2(w-363,y+39),true)
	footer_item("PvE","castle",Vector2(w-263,y+39),false)
	var center := (w-90)/2
	diamond(Vector2(center,y),7,GOLD)
	diamond(Vector2(center,y),4,Color("8b1e1d"))
	text_line("ORCMASTER",Vector2(center,y+56),26,GOLD,true,true)
	for side in [-1,1]:
		var tip := Vector2(center+side*69,y+70)
		diamond(tip,3)
		draw_line(tip,tip+Vector2(side*25,0),EDGE)
		draw_line(Vector2(center+side*12,y),Vector2(center+side*23,y+10),GOLD)
		draw_line(Vector2(center+side*23,y+10),Vector2(center+side*84,y+10),EDGE)
	draw_line(Vector2(center-59,y+70),Vector2(center+59,y+70),EDGE)
	diamond(Vector2(center,y+70),4)
	primary("Sefer",Rect2(w-209,y+13,188,74))

func footer_item(title: String, id: String, p: Vector2, locked: bool):
	var tint := Color("d6d1c5") if locked else GOLD
	if id=="menu":
		for i in [-1,0,1]:
			draw_line(p+Vector2(-16,i*10),p+Vector2(16,i*10),GOLD,3)
			diamond(p+Vector2(-17,i*10),3)
	else:
		icon(id,p,42,tint)
	if locked: lock(p+Vector2(22,13))
	text_line(title,p+Vector2(0,40),17,IVORY if not locked else DIM,false,true)
	region(title,Rect2(p-Vector2(48,32),Vector2(96,87)))

func primary(key: String, r: Rect2):
	frame(r,Color("380d17"),GOLD,13)
	frame(r.grow(-4),Color("981f29"),Color("d28450"),10)
	draw_texture_rect(vertical,r.grow(-9),false,Color("ed714033"))
	var p := r.get_center()
	for x in [r.position.x,r.end.x]: diamond(Vector2(x,p.y),5)
	icon("crossed-swords",p-Vector2(54,0),38)
	text_line("SEFER" if key=="Sefer" else "BAŞLAT",p+Vector2(22,9),25,IVORY,true,true)
	region(key,r)

func draw_dialog(page: String):
	var r := Rect2((w-820)/2,(h-508)/2,820,508)
	var a := r.position
	frame(r,Color("0b121dfc"),GOLD,18)
	frame(r.grow(-6),Color("131c2b88"),EDGE,14)
	text_line(page,Vector2(w/2,a.y+58),32,GOLD,true,true)
	draw_line(a+Vector2(38,82),a+Vector2(782,82),EDGE)
	diamond(a+Vector2(410,82),5)
	text_line("‹  Geri",a+Vector2(36,54),20)
	region("Geri",Rect2(a+Vector2(18,12),Vector2(105,64)))
	match page:
		"Menü":
			for i in MENU.size():
				var key: String = MENU[i]
				tile(key,key,a+Vector2(34+(i%3)*254,103+int(i/3.0)*76),240,key!="Hedefler")
		"Warrior":
			draw_warrior(a)
		"Ayarlar":
			tile("Ses","Ana ses     ·     "+("Kapalı" if AudioServer.is_bus_mute(0) else "Açık"),a+Vector2(60,115),700,false)
			tile("FPS","Kare hızı     ·     %d FPS" % Engine.max_fps,a+Vector2(60,197),700,false)
			tile("Köz","Kamp közleri     ·     "+("Açık" if prefs.get_value("game","embers",true) else "Kapalı"),a+Vector2(60,279),700,false)
			text_line("Tercihler bu cihazda kaydedilir.",a+Vector2(62,409),18,DIM)
		_:
			var items: Array = MODES[page]
			for i in items.size():
				var item: String = items[i]
				tile(item,item,a+Vector2(55,117+85*i),710,item!="Macera")

func draw_warrior(a:Vector2):
	var area := Rect2(a+Vector2(25,94),Vector2(358,358))
	var c := area.get_center()
	for i in range(24,0,-1):
		draw_circle(c,i*6.81,Color(.24,.31,.49,.023))
	draw_arc(c,149,0,TAU,100,Color("574539"),1.0,true)
	draw_arc(c,153,0,TAU,100,Color("443939"),1.0,true)
	for i in 24:
		var axis := Vector2.RIGHT.rotated(TAU*i/24)
		draw_line(c+axis*149,c+axis*(156 if i%3 else 161),EDGE,1.2)
	draw_texture_rect(preview.get_texture(),area,false)
	region("Döndür",area)
	text_line("Döndürmek için sürükle",a+Vector2(202,475),16,DIM,false,true)
	draw_line(a+Vector2(394,119),a+Vector2(394,464),Color("534637"))
	var x := a.x+427
	text_line("Köz Muhafızı",Vector2(x,a.y+140),27,GOLD,true)
	text_line("Seviye 1    ·    800 CP",Vector2(x,a.y+174),19,IVORY)
	var labels := ["Saldırı","Azami can","Kılıç ve zırh","Aktif yetenek"]
	var values := ["30","500","N +0","Yarma"]
	for i in labels.size():
		var y := a.y+225+44*i
		draw_line(Vector2(x,y-30),Vector2(x+333,y-30),Color("354150"))
		text_line(labels[i],Vector2(x,y),19,DIM)
		text_line(values[i],Vector2(x+245,y),19,IVORY)
	tile("Odak","Tam boy" if preview.close_up else "Yakından incele",Vector2(x,a.y+399),332,false)

func row(a: Vector2,i: int,title: String,value: String):
	var p := a+Vector2(50,134+60*i)
	text_line(title,p,20)
	text_line(value,p+Vector2(384,0),19,GOLD)
	draw_line(p+Vector2(0,19),p+Vector2(716,19),Color("41404a"))

func tile(key: String,title: String,p: Vector2,width: int,locked: bool):
	var box := Rect2(p,Vector2(width,61))
	frame(box,Color("121a26") if locked else Color("42202a"),EDGE if locked else GOLD)
	text_line(title,p+Vector2(18,38),19,DIM if locked else IVORY)
	if locked:
		icon("padlock",p+Vector2(width-28,30),19,GOLD)
	else:
		text_line("›",p+Vector2(width-35,40),30,GOLD)
	region(key,box)

func suggested_stage()->int:
	return int(bridge_save.value("wins",Progress.GATE)>0)

func draw_campaign(page:String):
	var map:=page=="Macera"
	if map:
		draw_map()
	else:
		draw_stage(CHAPTERS.find(page))
	var back_rect:=Rect2(25,22,112,49)
	frame(back_rect,INK,GOLD)
	text_line("‹  Geri",back_rect.get_center()+Vector2(0,7),21,IVORY,false,true)
	region("Geri",back_rect)
	if message_time>0:
		frame(Rect2(w/2-248,h-149,496,46),INK,GOLD)
		text_line(message,Vector2(w/2,h-119),18,IVORY,false,true)

func draw_map():
	draw_texture_rect(preload("res://ui/world.png"),Rect2(0,0,w,h),false)
	draw_texture_rect(vertical,Rect2(0,0,w,165),false,Color("030918fc"))
	draw_texture_rect(bottom,Rect2(0,h-151,w,151),false,DARK)
	text_line("Dökümhane",Vector2(w*.5,56),36,IVORY,true,true)
	for sign_x in [-1,1]:
		var p:=Vector2(w*.5+sign_x*150,43)
		diamond(p,5,GOLD)
		draw_line(p,p+Vector2(76*sign_x,0),EDGE,2,true)
	# Pins follow the painted gate, bridge, watchtower, foundry and citadel.
	var route:=[Vector2(.132,.72),Vector2(.286,.436),Vector2(.131,.225),
		Vector2(.377,.173),Vector2(.53,.369),Vector2(.603,.575),
		Vector2(.775,.713),Vector2(.895,.53),Vector2(.745,.315),Vector2(.869,.19)]
	for i in route.size(): route[i]*=Vector2(w,h)
	for i in range(1,route.size()):
		var a:Vector2=route[i-1]
		var b:Vector2=route[i]
		var path:=Curve2D.new()
		path.add_point(a,Vector2.ZERO,Vector2(0,(b.y-a.y)*.58))
		path.add_point(b,Vector2((a.x-b.x)*.45,0))
		var length:=path.get_baked_length()
		for j in range(0,int(length),14):
			var dot:=path.sample_baked(j)
			draw_circle(dot,4.8,Color("110d13cd"),true,-1,true)
			draw_circle(dot,3.,GOLD if i==1 else Color("c5b7a6"),true,-1,true)
	for i in route.size():
		var p:Vector2=route[i]
		var key:="1-"+str(i+1)
		if i<2:
			if i==suggested_stage():
				var pulse:=sin(clock*3.)*3.
				draw_arc(p,48+pulse,0,TAU,72,Color("ffe9a8bd"),2,true)
				diamond(p-Vector2(0,59+pulse),8,IVORY)
			seal(p,40,Color("721e20") if i==suggested_stage() else Color("182d49"))
			icon(["magic-gate","bridge"][i],p,51,IVORY)
			frame(Rect2(p+Vector2(-96,42),Vector2(192,36)),INK,GOLD)
			text_line(key+"   "+CHAPTERS[i],p+Vector2(0,67),19,IVORY,false,true)
			var flags:=bridge_save.value("goals",STAGES[i])
			for n in 3:
				icon("beveled-star",p+Vector2(26*(n-1),86),25,GOLD if flags&(1<<n) else Color("798297"))
			region(key,Rect2(p-Vector2(72,44),Vector2(144,142)))
		else:
			var boss:=i==9
			seal(p,34 if boss else 24,Color("41141f") if boss else INK)
			icon("crowned-skull" if boss else "padlock",p,44 if boss else 25,GOLD if boss else DIM)
			if boss: lock(p+Vector2(25,-21))
			frame(Rect2(p+Vector2(-27,20 if not boss else 30),Vector2(54,24)),INK,EDGE,4)
			text_line(key,p+Vector2(0,48 if boss else 38),15,DIM,false,true)
			region(key,Rect2(p-Vector2(36,32),Vector2(72,87)))
	var count:=bridge_save.stars(Progress.GATE)+bridge_save.stars()
	var mid:=Vector2(w*.5,h-50)
	frame(Rect2(mid-Vector2(388,38),Vector2(776,76)),INK,EDGE,13)
	icon("beveled-star",mid-Vector2(339,0),43,GOLD)
	text_line("%d / 30"%count,mid+Vector2(-274,8),22,IVORY,false,true)
	var origin:=mid+Vector2(-209,0)
	draw_line(origin,origin+Vector2(535,0),EDGE,4.)
	draw_line(origin,origin+Vector2(535*count/30.,0),IVORY,5.)
	for target in [5,10,20,30]:
		var c:=origin+Vector2(535*target/30.,0)
		seal(c,28)
		var claimed:bool=target==5 and bridge_save.value("chest5")>0
		icon("open-treasure-chest" if claimed else "present",c-Vector2(0,6),32,GOLD if count>=target else DIM)
		text_line(str(target),c+Vector2(0,20),15,GOLD,false,true)
		region("Sandık "+str(target),Rect2(c-Vector2.ONE*33,Vector2.ONE*66))

func draw_stage(index:int):
	var stage:String=STAGES[index]
	var flags:=bridge_save.value("goals",stage)
	var art:Texture2D=[preload("res://ui/gate.png"),preload("res://ui/bridge.png")][index]
	var extent:=art.get_size()*maxf(w/art.get_width(),h/art.get_height())
	draw_texture_rect(art,Rect2((Vector2(w,h)-extent)*Vector2(.72,.18),extent),false)
	draw_texture_rect(shade,Rect2(0,0,w*.69,h),false,DARK)
	draw_texture_rect(shade,Rect2(0,0,w*.49,h),false,Color("070c1df3"))
	draw_texture_rect(vertical,Rect2(0,0,w,126),false,Color("030815bc"))
	draw_texture_rect(bottom,Rect2(0,h-242,w,242),false,Color("040815f9"))
	frame(Rect2(155,22,151,49))
	icon("treasure-map",Vector2(184,46),33,GOLD)
	text_line("Harita",Vector2(209,54),21)
	region("Harita",Rect2(155,22,151,49))
	var y:=h*.5-204
	text_line("DÖKÜMHANE    /    1-"+str(index+1),Vector2(60,y),18,GOLD,true)
	text_line(CHAPTERS[index],Vector2(56,y+65),49,IVORY,true)
	draw_line(Vector2(60,y+85),Vector2(414,y+85),EDGE,1.6)
	diamond(Vector2(418,y+85),5)
	for i in 3:
		var c:=Vector2(108+i*130,y+149)
		seal(c,35,Color("61331e") if flags&(1<<i) else INK)
		icon(["tattered-banner","sword-clash","spartan-helmet"][i],c,42)
		icon("beveled-star",c+Vector2(23,24),30,GOLD if flags&(1<<i) else Color("7c8194"))
		text_line(["Zafer","Çifte isabet","%50 can"][i],c+Vector2(0,66),18,IVORY,false,true)
	var amount:=bridge_save.rewards(stage)
	text_line("İlk zafer" if flags==0 else "Tekrar zaferi",Vector2(59,y+279),22,GOLD,true)
	for i in 3:
		var c:=Vector2(108+130*i,y+351)
		frame(Rect2(c-Vector2(49,52),Vector2(98,104)),Color("121b2df2"),GOLD if i==2 else EDGE)
		draw_texture_rect(vertical,Rect2(c-Vector2(46,49),Vector2(92,96)),false,Color("784d8b98") if i==2 else Color("53679078"))
		icon(["coins","metal-bar","spartan-helmet" if index else "crossed-swords"][i],c-Vector2(0,11),53,[GOLD,DIM,IVORY][i])
		text_line([str(amount.gold),str(amount.iron),"%20"][i],c+Vector2(0,40),19,IVORY,false,true)
		region(["Altın","Demir","Zırh" if index else "Kılıç"][i],Rect2(c-Vector2(49,52),Vector2(98,104)))
	for i in 2:
		var c:=Vector2(154+i*227,h-64)
		frame(Rect2(c-Vector2(107,32),Vector2(214,64)),Color("6c1823") if i==index else INK,GOLD if i==index else EDGE)
		icon("bridge" if i else "magic-gate",c-Vector2(78,0),39,GOLD)
		text_line("1-%d  "%(i+1)+CHAPTERS[i],c+Vector2(21,6),17,IVORY,false,true)
		region("1-"+str(i+1),Rect2(c-Vector2(107,32),Vector2(214,64)))
	var boss:=Vector2(w-203,h-163)
	icon("crowned-skull",boss-Vector2(109,1),41,GOLD)
	text_line(["Ustabaşı","Köprü Beyi"][index],boss+Vector2(14,8),26,IVORY,true,true)
	primary("Başlat",Rect2(w-340,h-112,277,79))
