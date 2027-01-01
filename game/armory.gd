extends RefCounted
## One transient fitting session shared by both views. Only confirm writes gear.
const Gear=preload("res://gear.gd")
const ATLAS=preload("res://ui/gear.png")
const GOOD:=Color("88edc4")
const LOSS:=Color("ff997d")
const HAIRLINE:=Color("555361")
var ui:Control
var gear:Gear
var entry_angle:float
var by_slot:bool
var draft:Array
var slot:=0
var style:=0
var whole:=false
var notice:=""

func _init(lobby,filtered:bool):
	ui=lobby
	gear=lobby.champion.gear
	entry_angle=lobby.champion.facing
	by_slot=filtered
	restore()

func restore():
	whole=false
	draft=gear.worn.duplicate()
	style=maxi(0,draft[slot])

func act(key:String):
	notice=""
	var before:=draft.duplicate()
	var args:=key.split("/")
	match args[0]:
		"Envanter","Ekipman":
			by_slot=key=="Ekipman"
		"Yuva":
			slot=int(args[1])
			by_slot=true
			restore()
		"Parça":
			slot=int(args[2])
			restore()
			style=int(args[1])
			draft[slot]=style
		"Set":
			style=int(args[1])
			whole=true
			draft.fill(style)
		"Çıkar":
			restore()
			if args.size()>1:
				whole=true
				draft.fill(-1)
			else:
				draft[slot]=-1
		"Vazgeç":
			restore()
		"Kuşan":
			if gear.equip(draft):
				notice="Kaydedildi"
			else:
				notice="Kayıt başarısız"
		_:
			return
	if before!=draft: ui.champion.dress(draft)

func button(key:String,label:String,r:Rect2,accent:=false):
	ui.frame(r,Color("803622") if accent else Color("142237"),ui.GOLD if accent else ui.EDGE,7)
	if accent: ui.frame(r.grow(-4),Color("983e2140"),Color("eba75f80"),4)
	ui.text_line(label,r.get_center()+Vector2(0,6),18,ui.IVORY,false,true)
	ui.region(key,r)

func draw():
	var delta:=Vector2((ui.w-1280)*.5,(ui.h-720)*.5).round()
	ui.draw_rect(Rect2(0,0,ui.w,ui.h),Color("02081463"))
	ui.draw_texture_rect(ui.vertical,Rect2(0,0,ui.w,ui.h*.48),false,Color("030711e7"))
	ui.draw_texture_rect(ui.bottom,Rect2(0,ui.h*.55,ui.w,ui.h*.45),false,ui.DARK)
	ui.draw_set_transform(delta*ui.ui_scale,0,Vector2.ONE*ui.ui_scale)
	draw_model()
	ui.frame(Rect2(579,22,677,676),Color("070e1cf5"),ui.GOLD,18)
	ui.frame(Rect2(585,28,665,664),Color("16233833"),Color("776047"),14)
	for i in 2:
		var active:=by_slot==(i==1)
		var label:String=["Envanter","Ekipman"][i]
		var r:=Rect2(604+i*316,42,312,54)
		if active: ui.draw_texture_rect(ui.bottom,r,false,Color("90552c75"))
		ui.icon(["open-treasure-chest","crossed-swords"][i],r.get_center()+Vector2(-79,0),25,ui.GOLD if active else ui.DIM)
		ui.text_line(label,r.get_center()+Vector2(14,8),23,ui.IVORY if active else ui.DIM,true,true)
		ui.draw_line(r.position+Vector2(0,54),r.end,ui.GOLD if active else HAIRLINE,2 if active else 1)
		ui.region(label,r)
	if by_slot: draw_comparison()
	else: draw_grid()
	draw_detail()
	for k in ui.areas: ui.areas[k].position+=delta
	ui.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*ui.ui_scale)

func draw_model():
	button("Geri","‹  Geri",Rect2(26,30,108,48))
	ui.text_line("Köz Muhafızı",Vector2(315,64),31,ui.IVORY,true,true)
	ui.text_line("Önizleme" if draft!=gear.worn else "Kuşanılan ekipman",Vector2(315,99),17,ui.GOLD,false,true)
	for i in 16:
		ui.draw_circle(Vector2(298,344),244-9*i,Color(.2,.41,.65,.023))
	ui.draw_texture_rect(ui.champion.get_texture(),Rect2(-33,44,678,530),false)
	ui.areas["Muhafız"]=Rect2(123,102,337,478)
	for i in 6:
		var p:=Vector2(72 if i<3 else 510,169+147*(i%3))
		var r:=Rect2(p-Vector2.ONE*43,Vector2.ONE*86)
		card(r,draft[i],i,false,whole or i==slot)
		ui.text_line(Gear.SLOTS[i],p+Vector2(0,68),17,ui.IVORY,false,true)
		ui.region("Yuva/%d"%i,r.expand(p+Vector2(0,75)))
	ui.text_line("Döndürmek için sürükle",Vector2(292,595),15,ui.DIM,false,true)
	var initial:=gear.current()
	var stats:=Gear.stats(draft)
	ui.frame(Rect2(28,610,524,85),Color("0a1321dc"),ui.EDGE,12)
	for i in 3:
		var k:String=["cp","attack","hp"][i]
		var change:int=stats[k]-initial[k]
		var x:=116.+175*i
		if i: ui.diamond(Vector2(x-88,653),4)
		ui.text_line(["Güç (CP)","Saldırı","Can"][i],Vector2(x,641),17,ui.GOLD,false,true)
		ui.text_line(str(stats[k]),Vector2(x-(29 if change else 0),677),28,ui.IVORY,false,true)
		if change: ui.text_line("%+d"%change,Vector2(x+34,675),18,GOOD if change>0 else LOSS,false,true)

func card(r:Rect2,kind:int,part:int,equipped:bool,selected:bool):
	var tint:Color=Gear.TINT[kind] if kind>=0 else ui.GOLD
	ui.frame(r,Color("0b1426"),ui.GOLD if selected else tint.darkened(.48),8)
	ui.draw_texture_rect(ui.bottom,r.grow(-4),false,Color(tint,.3 if selected else .14))
	if selected: ui.frame(r.grow(-3),Color("ffd37616"),ui.IVORY,6)
	ui.draw_texture_rect_region(ATLAS,r.grow(-5),Rect2(part*256,(kind+1)*256,256,256))
	if equipped:
		var c:=r.end-Vector2(10,10)
		ui.diamond(c,13,ui.DARK)
		ui.diamond(c,11,GOOD)
		ui.draw_polyline(PackedVector2Array([c+Vector2(-5,0),c+Vector2(-1,4),c+Vector2(5,-4)]),ui.DARK,2.5,true)

func draw_grid():
	for i in 3:
		var y:=115+i*91
		var label:PackedStringArray=Gear.SETS[i].split(" ")
		var num:=draft.count(i)
		ui.text_line(label[0],Vector2(610,y+24),18,Gear.TINT[i])
		ui.text_line(label[1],Vector2(610,y+45),18,Gear.TINT[i])
		ui.text_line("Seti dene  ›",Vector2(610,y+70),15,ui.IVORY)
		ui.region("Set/%d"%i,Rect2(604,y,123,80))
		for j in 6:
			var r:=Rect2(734+j*84,y,78,78)
			card(r,i,j,gear.worn[j]==i,i==style and (whole or j==slot) and draft[j]==i)
			ui.region("Parça/%d/%d"%[i,j],r)
		if num: ui.diamond(Vector2(717,y+18),5,Gear.TINT[i])

func contribution(i:int)->String:
	var effects:=[]
	if Gear.ATTACK[i][slot]: effects.append("+%d saldırı"%Gear.ATTACK[i][slot])
	if Gear.LIFE[i][slot]: effects.append("+%d can"%Gear.LIFE[i][slot])
	return "   ".join(effects)

func draw_comparison():
	ui.text_line(Gear.SLOTS[slot],Vector2(916,132),21,ui.GOLD,false,true)
	for i in 3:
		var center:=Vector2(708+209*i,221)
		var selected:bool=draft[slot]==i
		var r:=Rect2(center-Vector2(98,71),Vector2(196,219))
		ui.frame(r,Color("141e30"),ui.GOLD if selected else HAIRLINE,10)
		card(Rect2(center-Vector2.ONE*58,Vector2.ONE*116),i,slot,gear.worn[slot]==i,selected)
		ui.text_line(Gear.PARTS[i][slot],center+Vector2(0,89),18,Gear.TINT[i],false,true)
		ui.text_line(contribution(i),center+Vector2(0,120),17,ui.IVORY,false,true)
		ui.region("Parça/%d/%d"%[i,slot],r)

func lost_bonuses()->Array:
	var lost:=[]
	for i in 3:
		for j in 3:
			var need:=2*(j+1)
			if gear.worn.count(i)>=need and draft.count(i)<need:
				lost.append(Gear.TRAITS[i][j])
	return lost

func draw_detail():
	ui.draw_line(Vector2(605,394),Vector2(1231,394),ui.EDGE)
	ui.diamond(Vector2(918,394),5)
	var tint:Color=Gear.TINT[style]
	var starter:bool=draft[slot]<0
	var title:String="Başlangıç ekipmanı" if starter else (Gear.SETS[style] if whole else Gear.PARTS[style][slot])
	var note:String="6 parça   ·   N +0" if whole else (Gear.SLOTS[slot]+"    ·    N +0"+("" if starter else "    ·    "+contribution(style)))
	ui.text_line(title,Vector2(610,434),26,ui.IVORY,true)
	ui.text_line(note,Vector2(610,463),17,ui.DIM)
	if not whole and not starter:
		button("Set/%d"%style,"Seti dene",Rect2(1078,415,149,47))
	if starter and draft==gear.worn:
		ui.text_line("Denemek için bir parça veya set seç.",Vector2(919,534),20,ui.GOLD,false,true)
		ui.text_line("Sefer ganimeti    ·    %d kılıç    ·    %d göğüslük"%[ui.bridge_save.value("sword"),ui.bridge_save.value("armor")],Vector2(919,579),17,ui.DIM,false,true)
	else:
		var count:=draft.count(style)
		ui.text_line("%s    %d / 6"%[Gear.SETS[style],count],Vector2(610,512),20,tint)
		var missing:=[]
		for j in 6:
			if draft[j]!=style: missing.append(["Kafa","Gövde","Kol","Bacak","Ayak","Kılıç"][j])
		if missing:
			ui.text_line("Eksik   ·   "+", ".join(missing),Vector2(866,511),15,ui.DIM)
		for i in 3:
			var need:=2*(i+1)
			var color:Color=GOOD if count>=need else ui.DIM
			var p:=Vector2(626+208*i,555)
			ui.diamond(p,17,color.darkened(.45))
			ui.diamond(p,15,Color("20614e") if count>=need and gear.worn.count(style)<need else ui.INK)
			ui.text_line(str(need),p+Vector2(0,6),16,color,false,true)
			ui.text_line(Gear.TRAITS[style][i],p+Vector2(24,6),16,color)
	var status:=notice if gear.readable else "Ekipman kaydı okunamadı"
	var lost:=lost_bonuses()
	if status=="" and lost:
		status="Kaybolacak bonus   ·   "+"   ·   ".join(lost)
	ui.text_line(status,Vector2(610,601),16,GOOD if status=="Kaydedildi" else LOSS)
	if draft!=gear.worn:
		button("Vazgeç","Vazgeç",Rect2(608,622,190,53))
		button("Kuşan","Çıkar" if starter else ("Seti kuşan" if whole else "Kuşan"),Rect2(982,622,245,53),true)
	elif not starter:
		button("Çıkar/Set" if whole else "Çıkar","Seti çıkar" if whole else "Parçayı çıkar",Rect2(608,622,190,53))
		ui.text_line("Kuşanıldı",Vector2(1107,655),20,GOOD,false,true)
	else:
		ui.text_line("18 parça    ·    3 set",Vector2(919,653),18,ui.DIM,false,true)
