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

var bridge_save := preload("res://bridge/progress.gd").new()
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
	if pages.is_empty() or message_time>0 or preview:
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
		"1-2":
			pages.append("Kül Köprüsü")
		"Ses","FPS","Köz":
			if key=="FPS":
				prefs.set_value("game","fps",60 if Engine.max_fps==30 else 30)
			else:
				var field := "sound" if key=="Ses" else "embers"
				prefs.set_value("game",field,not prefs.get_value("game",field,true))
			prefs.save("user://hud.cfg")
			apply_settings()
		"Sefer","Hedefler","1-1":
			if pages.is_empty() or pages.back()!="Kırık Kapı":
				pages.append("Kırık Kapı")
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
			if key in ["Ekipman","Yetenekler","Demirci"]:
				message = key+"   ·   Kırık Kapı zaferiyle açılacak"
			if key.begins_with("1-"):
				message = key+"   ·   Önceki bölümü tamamla"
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
	text_line("1-1   Kırık Kapı",base+Vector2(77,66),23)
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
		"Macera":
			for i in CHAPTERS.size():
				var key := "1-"+str(i+1)
				var title:String = key+"    "+CHAPTERS[i]
				if i==1: title+="    %d/3 ★"%bridge_save.stars()
				tile(key,title,a+Vector2(38+(i%2)*380,103+int(i/2.0)*76),362,i>1)
		"Kırık Kapı":
			row(a,0,"Dökümhane    /    1-1","800 CP    /    Önerilen 800")
			row(a,1,"◇   Bölümü tamamla","Ork akıncısı ve atıcısı")
			row(a,2,"◇   Bir zamanında kaçış yap","Yarma")
			row(a,3,"◇   75 saniyenin altında bitir","İlk zafer   ·   60 altın  /  3 demir")
			tile("1-2","1-2    Kül Köprüsü    ·    8 dalga",a+Vector2(49,346),413,false)
			text_line("1-1    Hareket denemesi",a+Vector2(49,437),17,GOLD)
			text_line("Düşmanlar ve ödüller henüz etkin değil.",a+Vector2(49,463),17,DIM)
			primary("Başlat",Rect2(a+Vector2(568,382),Vector2(200,78)))
		"Kül Köprüsü":
			row(a,0,"Dökümhane    /    1-2","8 dalga   ·   Önerilen 860 CP")
			var goals := ["Köprü Beyi’ni yen","Tek beceriyle iki hedefe vur","En az %50 canla bitir"]
			var details := ["Imp ve Puglin","İki dalgada bir kapı açılır","Yarma · Geniş Kesik · Delici Hamle"]
			for i in 3:
				var earned := bridge_save.value("goals") & (1<<i)
				row(a,i+1,("★" if earned else "◇")+"   "+goals[i],details[i])
			var first := bridge_save.value("wins")==0
			text_line("İlk zafer   ·   60 altın   /   3 demir" if first else "Tekrar   ·   20 altın   /   1 demir",a+Vector2(49,378),21,GOLD)
			text_line("%20 şansla N +0 göğüs zırhı",a+Vector2(49,409),17,DIM)
			text_line("1 / 2 / 3   Yetenekler      F   Bitirici      J   Kılıç      K   Takla",a+Vector2(49,454),17,IVORY)
			primary("Başlat",Rect2(a+Vector2(568,382),Vector2(200,78)))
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
