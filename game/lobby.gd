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
const MENU = ["Ekipman","Envanter","Yetenekler","Kostümler","Demirci","Rünler",
	"Mücevherler","Evcil Hayvanlar","Başarımlar","Mağaza","Sandıklar","Sıralama","Ödüller","Posta","Ayarlar"]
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
var champion:=preload("res://camp_hero.gd").new()
var drag_distance:=0.
var original_angle:=0.
var turned:=false
var armory:RefCounted

func _ready():
	add_child(champion)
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
	var live:bool=(pages.is_empty() or pages.back()=="Menü" or armory!=null) and is_visible_in_tree()
	champion.render_target_update_mode=SubViewport.UPDATE_ALWAYS if live else SubViewport.UPDATE_DISABLED
	champion.process_mode=Node.PROCESS_MODE_INHERIT if live else Node.PROCESS_MODE_DISABLED
	message_time = maxf(0,message_time-dt)
	if message_time==0 and message!="":
		message=""
		queue_redraw()
	if live or message_time>0 or preview or (not pages.is_empty() and pages.back()=="Macera"):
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
	if armory:
		if armory.draft!=champion.gear.worn: champion.dress(champion.gear.worn)
		champion.fitting=false
		champion.facing=armory.entry_angle
		armory=null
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
		if pressed=="Muhafız":
			drag_distance+=event.relative.x/ui_scale
			turned=turned or absf(drag_distance)>7.
			champion.facing=original_angle-drag_distance*.008
			return
		if pressed=="Döndür" and preview:
			preview.angle -= event.relative.x*.012/ui_scale
			return
		hover = at_point(event.position)
		mouse_default_cursor_shape = CURSOR_DRAG if hover=="Muhafız" else CURSOR_ARROW if hover=="" else CURSOR_POINTING_HAND
		queue_redraw()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		var key := at_point(event.position)
		if event.pressed:
			pressed = key
			turned=false
			drag_distance=0.
			original_angle=champion.facing
		else:
			if key!="" and pressed==key:
				act(key)
			pressed = ""
		queue_redraw()

func act(key: String):
	message_time = 0
	hover = ""
	if armory and key!="Geri":
		armory.act(key)
		queue_redraw()
		return
	match key:
		"Geri": back()
		"Envanter","Ekipman":
			armory=preload("res://armory.gd").new(self,key=="Ekipman")
			champion.fitting=true
			champion.facing=champion.REST
			pages.append(key)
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
		"Kamp":
			champion.facing=champion.REST
		"Muhafız":
			if not turned: act("Warrior")
		"Warrior","Karakter":
			preview = preload("res://fitting_room.gd").new()
			preview.gear=champion.gear
			add_child(preview)
			pages.append("Warrior")
		"Odak":
			preview.close_up = not preview.close_up
		"Döndür":
			pass
		"Menü","PvE","Co-op","PvP","Ayarlar","Macera":
			pages.append(key)
		_:
			message = key+"   ·   Yakında"
			if key in ["Yetenekler","Demirci"] and not suggested_stage():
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
	var offset := Vector2((w-art_size.x)*0.5,(h-art_size.y)*.23)
	draw_texture_rect(CAMP,Rect2(offset,art_size),false)
	if armory:
		armory.draw()
		return
	var fire:=offset+art_size*Vector2(.804,.744)
	if prefs.get_value("game","embers",true):
		embers(fire)
		for i in 3:
			var pulse:=1.+.075*sin(clock*6.+i)
			draw_circle(fire-Vector2(0,21),pulse*(38+25*i),Color(1.,.34,.06,.048))
	var hall:bool=not pages.is_empty() and pages.back()=="Menü"
	var height:=minf(h*.90,w*.52) if hall else minf(h*.98,w*.645)
	var extent:=Vector2(1.28,1.)*height
	var anchor:=Vector2(w*(.24 if hall else .547),h-height*.5)
	if hall:
		anchor.y-=minf(48.,h*.065)
	draw_texture_rect(champion.get_texture(),Rect2(anchor-extent*.5,extent),false)

	# Vignettes keep typography clear against the moon and camp lights.
	draw_texture_rect(shade,Rect2(0,0,325,h),false,Color("050810ac"))
	draw_texture_rect(shade,Rect2(w-238,0,-238,h),false,Color("050810b4"))
	draw_texture_rect(vertical,Rect2(0,0,w,114),false,Color("050810d4"))
	draw_texture_rect(bottom,Rect2(0,h-155,w,155),false,Color("050810ff"))
	if hall:
		draw_hall(anchor)
	elif pages.is_empty():
		draw_header()
		draw_quests()
		draw_shortcuts()
		draw_footer()
		areas["Muhafız"]=Rect2(anchor-Vector2(height*.275,height*.37),Vector2(.55*height,.72*height))
	else:
		areas.clear()
		draw_rect(Rect2(0,0,w,h),Color("02060ac7"))
		draw_dialog(pages.back())
	if message_time>0:
		var pos:=Vector2(w*.7,h*.5-88) if hall else Vector2(w/2,h-92)
		frame(Rect2(pos-Vector2(245,23),Vector2(490,46)),INK,GOLD)
		text_line(message,pos+Vector2(0,7),17,IVORY,false,true)

func embers(source: Vector2):
	for i in 48:
		var t := fposmod(i*0.618+clock*(0.24+i%5*0.026),1.0)
		var p := source+Vector2(sin(i*72.2)*46+t*58+sin(t*6+i)*9,-t*(78+i%8*15))
		var alpha := sin(t*PI)*0.85
		draw_circle(p,3.5,Color(1,0.29,0.04,alpha*0.12))
		draw_circle(p,0.7+0.4*(i%3),Color(1,0.66,0.21,alpha))

func draw_header():
	var c:=Vector2(70,62)
	draw_texture_rect(shade,Rect2(0,0,368,115),false,Color("060c17c1"))
	diamond(c,59,EDGE)
	diamond(c,57,INK)
	seal(c,47,Color("44202e"))
	var points:=PackedVector2Array()
	var uv:=PackedVector2Array()
	for i in 72:
		var d:=Vector2.RIGHT.rotated(TAU*i/72.)
		points.append(c+d*42)
		uv.append(Vector2(.5,.5)+d*.495)
	draw_polygon(points,PackedColorArray([Color.WHITE]),uv,champion.badge.get_texture())
	diamond(c+Vector2.DOWN*43,15,GOLD)
	diamond(c+Vector2.DOWN*43,13,Color("731b2b"))
	text_line("1",c+Vector2(0,48),15,IVORY,false,true)
	text_line("Köz Muhafızı",Vector2(133,52),24,IVORY,true)
	draw_line(Vector2(133,62),Vector2(318,62),EDGE)
	diamond(Vector2(133,62),3)
	diamond(Vector2(318,62),3)
	icon("crossed-swords",Vector2(145,82),20,GOLD)
	text_line("%d CP"%champion.gear.current().cp,Vector2(163,89),18,GOLD)
	region("Warrior",Rect2(12,8,322,110))
	var start:=w-671
	frame(Rect2(start,20,408,43),Color("080f1adb"),Color("917042"),10)
	for i in 4:
		var x:=start+i*102
		if i>0:
			draw_line(Vector2(x,30),Vector2(x,53),Color("8d7049"))
		var tint:Color=[Color("ffd059"),Color("cee3ef"),Color("78ddff"),Color("ffc86d")][i]
		icon(["coins","metal-bar","cut-diamond","heavy-lightning"][i],Vector2(x+23,41),27,tint)
		var amount:=str(bridge_save.value(["gold","iron"][i])) if i<2 else "—"
		text_line(amount,Vector2(x+65,48),18 if amount.length()<6 else 14,IVORY,false,true)
		if i>=2: lock(Vector2(x+86,41))
		region(["Altın","Demir","Elmas","Enerji"][i],Rect2(x,13,102,57))
		var p:=Vector2(w-219+i*56,41)
		seal(p,21)
		icon(["ringing-bell","chat-bubble","envelope","big-gear"][i],p,24)
		if i<3: lock(p+Vector2(15,16))
		region(["Bildirimler","Sohbet","Posta","Ayarlar"][i],Rect2(p-Vector2.ONE*26,Vector2.ONE*52))

func draw_quests():
	var a:=Vector2(32,h*.41)
	var chapter:=suggested_stage()
	var stars:=bridge_save.stars(STAGES[chapter])
	draw_texture_rect(shade,Rect2(-4,a.y-18,390,263),false,Color("040917da"))
	draw_texture_rect(shade,Rect2(0,a.y-3,377,111),false,Color("13182aea"))
	for dy in [0.,104.]:
		draw_line(a+Vector2(-12,dy),a+Vector2(269,dy),EDGE,1.)
		diamond(a+Vector2(269,dy),3)
	draw_line(a+Vector2(-12,0),a+Vector2(-12,104),GOLD,2.)
	var emblem:=a+Vector2(25,45)
	diamond(emblem,33,GOLD)
	diamond(emblem,31,Color("6b1928"))
	diamond(emblem,26,Color("932837"))
	icon("tattered-banner",emblem,36,IVORY)
	text_line("ANA GÖREV    •    1-%d"%(chapter+1),a+Vector2(73,27),15,GOLD,true)
	text_line(CHAPTERS[chapter],a+Vector2(72,62),26,IVORY,true)
	for i in 3:
		var star:=PackedVector2Array()
		var center:=a+Vector2(84+i*26,83)
		for j in 10:
			star.append(center+Vector2.UP.rotated(j*PI/5.)*(10. if j%2==0 else 4.6))
		draw_colored_polygon(star,GOLD if i<stars else Color("141d2c"))
		star.append(star[0])
		draw_polyline(star,IVORY if i<stars else Color("999389"),1.,true)
	var tip:=a+Vector2(263+2*sin(clock*3.),52)
	draw_polyline(PackedVector2Array([tip-Vector2(7,9),tip,tip+Vector2(-7,9)]),GOLD,2.,true)
	region("Hedefler",Rect2(a-Vector2(12,0),Vector2(290,105)))
	for i in 2:
		var b:=a+Vector2(0,117+i*52)
		var title:="Günlük Görevler" if i==0 else "Haftalık Görevler"
		icon("scroll-unfurled" if i==0 else "calendar",b+Vector2(18,24),25,GOLD)
		text_line(title,b+Vector2(45,30),17,DIM)
		icon("padlock",b+Vector2(213,24),15,GOLD)
		if i==0: draw_line(b+Vector2(5,50),b+Vector2(229,50),Color("ad96646a"))
		region(title,Rect2(b,Vector2(241,48)))

func draw_shortcuts():
	for i in 3:
		var p:=Vector2(w-74,h*.5-120+i*118)
		var title:String=["Etkinlikler","Giriş Ödülü","Mağaza"][i]
		diamond(p,42,GOLD)
		diamond(p,40,DARK)
		seal(p,33,Color("18202b"))
		icon(["knight-banner","present","open-treasure-chest"][i],p,39,GOLD)
		lock(p+Vector2(25,20))
		text_line(title,p+Vector2(0,58),17,IVORY,false,true)
		region(title,Rect2(p-Vector2(56,43),Vector2(112,106)))

func draw_footer():
	var y:=h-94
	draw_rect(Rect2(0,y,w,94),Color("070c16e8"))
	draw_texture_rect(vertical,Rect2(0,y,w,78),false,Color("24344c66"))
	draw_line(Vector2(0,y),Vector2(w,y),EDGE,1.4)
	draw_line(Vector2(0,y+4),Vector2(w,y+4),Color("75604685"))
	for i in 4:
		var p:=Vector2(66+i*104,y+37)
		footer_item(["Menü","Arkadaşlar","Lonca","Kamp"][i],["menu","three-friends","knight-banner","campfire"][i],p,i==1 or i==2)
		if i<3:
			draw_line(p+Vector2(52,-15),p+Vector2(52,35),Color("9c7f504d"))
	for i in 3:
		footer_item(["PvP","Co-op","PvE"][i],["sword-clash","backup","castle"][i],Vector2(w-464+i*93,y+37),i<2)
	var center:=w*.5-42
	diamond(Vector2(center,y),9,GOLD)
	diamond(Vector2(center,y),7,Color("6f1625"))
	diamond(Vector2(center,y),3,Color("ffac55"))
	text_line("ORCMASTER",Vector2(center,y+53),29,GOLD,true,true)
	for side in [-1,1]:
		var tip:=Vector2(center+side*72,y+68)
		diamond(tip,3)
		draw_line(tip,tip+Vector2(side*25,0),EDGE)
		draw_line(Vector2(center+side*15,y),Vector2(center+side*26,y+11),GOLD)
		draw_line(Vector2(center+side*26,y+11),Vector2(center+side*99,y+11),EDGE)
	draw_line(Vector2(center-61,y+68),Vector2(center+61,y+68),EDGE)
	diamond(Vector2(center,y+68),4)
	primary("Sefer",Rect2(w-220,y+10,199,73))

func footer_item(title: String, id: String, p: Vector2, locked: bool):
	var tint := Color("d6d1c5") if locked else GOLD
	if id=="campfire":
		draw_line(p+Vector2(-37,-36),p+Vector2(37,-36),GOLD,3)
		diamond(p+Vector2(0,-36),5)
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

func draw_hall(center:Vector2):
	# Keep the 3D portrait visible to the left of every menu shortcut.
	var a:=Vector2(w*.695-366,h*.5-306)
	var panel:=Rect2(a,Vector2(732,612))
	draw_texture_rect(bottom,Rect2(0,h-200,w,200),false,DARK)
	draw_texture_rect(shade,Rect2(w*.27,0,-w*.73,h),false,Color("050a15ed"))
	text_line("Köz Muhafızı",Vector2(center.x,h-81),31,IVORY,true,true)
	text_line("Seviye 1     •     %d CP"%champion.gear.current().cp,Vector2(center.x,h-45),17,GOLD,false,true)
	frame(Rect2(26,25,110,48),INK,GOLD)
	text_line("‹  Geri",Vector2(81,56),20,IVORY,false,true)
	region("Geri",Rect2(26,25,110,48))
	areas["Muhafız"]=Rect2(0,82,a.x,h-82)
	frame(panel,Color("080f1ceb"),EDGE,19)
	frame(panel.grow(-6),Color("10192955"),Color("915e3680"),14)
	text_line("Menü",a+Vector2(366,56),32,GOLD,true,true)
	for side in [-1.,1.]:
		var end:=a+Vector2(366+side*103,45)
		diamond(end,4)
		draw_line(end,end+Vector2(222*side,0),EDGE,1.)
	for i in 3:
		var key:String=["Karakter","Hedefler","Macera"][i]
		var box:=Rect2(a+Vector2(31+228*i,85),Vector2(214,127))
		frame(box,Color("261622"),GOLD,11)
		frame(box.grow(-4),Color("65202d") if i==1 else Color("1f334b"),EDGE,9)
		draw_texture_rect(bottom,box.grow(-7),false,Color("070b18db"))
		var tip:=box.position+Vector2(107,35)
		icon(["spartan-helmet","tattered-banner","treasure-map"][i],tip,41,GOLD)
		text_line(key,tip+Vector2(0,47),21,IVORY,true,true)
		text_line(["Köz Muhafızı",CHAPTERS[suggested_stage()],"Dökümhane"][i],tip+Vector2(0,72),16,DIM,false,true)
		region(key,box)
	for i in MENU.size():
		var key:String=MENU[i]
		var p:=a+Vector2(31+(i%3)*228,239+int(i/3.)*69)
		var box:=Rect2(p,Vector2(214,55))
		var active:=key in ["Ayarlar","Ekipman","Envanter"]
		frame(box,Color("263b50" if active else "111c2bee"),GOLD if active else Color("534c43"),6)
		text_line(key,p+Vector2(15,34),17,IVORY if active else DIM)
		icon({"Ayarlar":"big-gear","Ekipman":"crossed-swords","Envanter":"open-treasure-chest"}.get(key,"padlock"),p+Vector2(190,27),21 if active else 15,GOLD if active else Color("b5a17c"))
		region(key,box)

func draw_dialog(page: String):
	var r := Rect2((w-820)/2,(h-508)/2,820,508)
	var a := r.position
	frame(r,Color("0b121dfc"),GOLD,18)
	frame(r.grow(-6),Color("131c2b88"),EDGE,14)
	text_line("Karakter" if page=="Warrior" else page,Vector2(w/2,a.y+58),32,GOLD,true,true)
	draw_line(a+Vector2(38,82),a+Vector2(782,82),EDGE)
	diamond(a+Vector2(410,82),5)
	text_line("‹  Geri",a+Vector2(36,54),20)
	region("Geri",Rect2(a+Vector2(18,12),Vector2(105,64)))
	match page:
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
	text_line("Seviye 1    ·    %d CP"%champion.gear.current().cp,Vector2(x,a.y+174),19,IVORY)
	var labels := ["Saldırı","Azami can","Kılıç ve zırh","Aktif yetenek"]
	var values := [str(champion.gear.current().attack),str(champion.gear.current().hp),"N +0","Yarma"]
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
