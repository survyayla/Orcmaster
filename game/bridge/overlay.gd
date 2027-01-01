extends Control
const TITLE=preload("res://ui/cinzel.ttf")
const INK=Color("080d19ed")
const GOLD=Color("f3c883")
const EDGE=Color("997348")
const IVORY=Color("fff0d8")
const FOE=preload("foe.gd")
const HELM=preload("res://ui/icons/spartan-helmet.svg")
var game
var message:=""
var left:=0.
var numbers:Array[Dictionary]=[]
var shade:=GradientTexture2D.new()

func setup(scene):
	game=scene
	mouse_filter=MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.gradient=Gradient.new()
	shade.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	shade.fill_to=Vector2.DOWN

func notice(value:String,duration:float):
	message=value
	left=duration

func number(value:String,p:Vector3,tint:Color):
	numbers.append({"p":p,"text":value,"c":tint,"t":0.})

func _process(dt):
	left=maxf(0.,left-dt)
	for n in numbers: n.t+=dt
	while not numbers.is_empty() and numbers.front().t>.83: numbers.pop_front()
	queue_redraw()

func skill_pos(index:int) -> Vector2:
	return size-[Vector2(390,226),Vector2(273,282),Vector2(138,323),Vector2(414,355)][index]

func tap(pos:Vector2) -> bool:
	if game.ended():
		if game.finish_time>.35:
			if Rect2(size*.5+Vector2(-249,141),Vector2(235,63)).has_point(pos): game.retry()
			elif Rect2(size*.5+Vector2(14,141),Vector2(235,63)).has_point(pos): game.return_to_camp()
		return true
	for i in 4:
		if i==3 and not game.finisher_target(): continue
		if pos.distance_to(skill_pos(i))<=56:
			game.cast(i)
			return true
	return false

func label(s:String,p:Vector2,px:int,tint:=IVORY,title:=false):
	var font:Font=TITLE if title else ThemeDB.fallback_font
	p.x-=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*.5
	draw_string_outline(font,p.round(),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,5,Color("050915dc"))
	draw_string(font,p.round(),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)

func diamond(c:Vector2,r:float,color:Color):
	draw_colored_polygon(PackedVector2Array([c+Vector2.UP*r,c+Vector2.RIGHT*r,c+Vector2.DOWN*r,c+Vector2.LEFT*r]),color)

func panel(c:Vector2,w:float,h:float,fill:=INK,stroke:=EDGE):
	var a:=Vector2(w,h)*.5
	var polygon:=PackedVector2Array()
	for direction in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
		var d:=Vector2(7,0) if direction.x==direction.y else Vector2(0,7)
		polygon.append(c+(a-Vector2(d.y,d.x))*direction)
		polygon.append(c+(a-d)*direction)
	draw_colored_polygon(polygon,fill)
	polygon.append(polygon[0])
	draw_polyline(polygon,stroke,1.3,true)

func bar(p:Vector2,w:float,h:float,f:float,color:Color):
	draw_rect(Rect2(p-Vector2.ONE*2,Vector2(w+4,h+4)),Color("0b0a12"))
	draw_rect(Rect2(p,Vector2(w,h)),Color("351820"))
	draw_rect(Rect2(p,Vector2(w*f,h)),color)
	draw_rect(Rect2(p,Vector2(w*f,2)),color.lightened(.39))

func meter():
	draw_texture_rect(shade,Rect2(0,0,size.x,144),false,Color("060914b9"))
	var c:=Vector2(size.x*.5,44)
	panel(c,318,63,Color("0b101fdf"))
	label("1-2    Kül Köprüsü",c+Vector2(0,-2),21,GOLD,true)
	label("DALGA  %d / 8     ·     %s"%[game.wave+1,game.PLACES[game.section]],c+Vector2(0,21),15)
	for i in 8:
		var p:=c+Vector2((i-3.5)*21,32)
		diamond(p,7.,Color("080919"))
		diamond(p,5.4,GOLD if i<=game.wave else EDGE)
		if i>=game.wave: diamond(p,3.,Color("ed6834") if i==game.wave else INK)
	panel(Vector2(184,48),280,55)
	bar(Vector2(86,47),223,14,float(game.hp)/game.max_hp,Color("bd3244"))
	label("Warrior",Vector2(134,39),17,IVORY,true)
	label("%d / %d"%[game.hp,game.max_hp],Vector2(263,39),16)
	var center:=Vector2(52,48)
	diamond(center,42,GOLD)
	diamond(center,40,INK)
	draw_circle(center,31,Color("631c25"))
	draw_circle(center,31,EDGE,false,1.5,true)
	draw_texture_rect(HELM,Rect2(center-Vector2.ONE*23,Vector2.ONE*46),false,IVORY)
	if game.hero_flash>0.:
		var tint:=Color(1.,.053,.016,game.hero_flash*1.7)
		draw_texture_rect(shade,Rect2(0,0,size.x,162),false,tint)
		draw_texture_rect(shade,Rect2(0,size.y,size.x,-170),false,tint)

func enemy_bars():
	for enemy in game.foes:
		if enemy.hp<=0: continue
		var head:Vector3=enemy.position+Vector3.UP*enemy.height
		var p:Vector2=game.camera.unproject_position(head)
		var active:bool=enemy.mode==FOE.Mode.WARN or enemy.mode==FOE.Mode.RUSH
		if enemy.leader:
			panel(Vector2(174,119),286,56)
			label("Köprü Beyi",Vector2(105,114),17,GOLD,true)
			label("%d / %d"%[enemy.hp,enemy.maximum],Vector2(253,114),15)
			bar(Vector2(46,123),256,10,float(enemy.hp)/enemy.maximum,Color("c344ad"))
		if game.camera.is_position_behind(head) or not Rect2(38,78,size.x-76,size.y-136).has_point(p):
			var rel:Vector3=game.camera.to_local(enemy.position)
			var axis:=Vector2(rel.x,rel.z).normalized()
			var bounds:=size*.5-Vector2(42,122)
			var end:=size*.5+axis*minf(bounds.x/maxf(.001,absf(axis.x)),bounds.y/maxf(.001,absf(axis.y)))
			var ortho:=axis.orthogonal()*8.
			draw_colored_polygon(PackedVector2Array([end+axis*13.,end-axis*8.+ortho,end-axis*8.-ortho]),Color("ff5425") if active else GOLD)
			continue
		if enemy.leader: continue
		var width:=74.
		var color:=Color("fa6a23") if active else Color("d43a45")
		var t:String=enemy.label
		if enemy.mode==FOE.Mode.STUN:
			color=Color("69cfff")
			t="Sersemledi"
		bar(p-Vector2(width*.5,1.),width,6.,float(enemy.hp)/enemy.maximum,color)
		label(t,p+Vector2(0,-7),14,IVORY)
		if active: diamond(p+Vector2(width*.5+6,2),5,GOLD)

func skill(i:int):
	var c:=skill_pos(i)
	var wait:float=game.skill_wait[i]
	var ready:=wait<=0.
	var r:=44.
	draw_circle(c,r+3.,INK)
	draw_circle(c,r,Color(["253f53","712631","3b2c59","973b18"][i]) if ready else INK)
	draw_arc(c,r,0,TAU,56,GOLD if ready else EDGE,1.6,true)
	draw_arc(c,r-4.,0,TAU,56,EDGE,1.,true)
	if ready:
		var tint:=Color(["97e3ff","ffe3ae","d8b7fc","ffde84"][i])
		var middle:=c+Vector2(0,-7)
		for side in [-1.,1.]:
			if i==1:
				draw_arc(middle+Vector2(0,14),23.,PI*1.09,PI*1.91,28,tint,3.,true)
				draw_arc(middle+Vector2(0,14),16.,PI*1.09,PI*1.91,28,tint,1.6,true)
			else:
				draw_line(middle+Vector2(3*side,-15),middle+Vector2(0,15),tint,2.,true)
				draw_line(middle+Vector2(11*side,-5),middle+Vector2(0,-19),tint,2.,true)
				for j in i+1:
					draw_line(middle+Vector2(8*side,1+j*5),middle+Vector2(17*side,6+j*5),tint,2.,true)
		draw_line(middle+Vector2(-8,9),middle+Vector2(8,9),GOLD,2.,true)
		diamond(middle+Vector2(0,14),3.,GOLD)
	else:
		draw_arc(c,r-5.,-PI*.5,TAU*(1.-wait/game.RECOVERY[i])-PI*.5,56,GOLD,3.,true)
		label("%.1f"%wait,c,20)
	label(game.SKILLS[i],c+Vector2(0,24),13,IVORY if ready else EDGE)
	diamond(c+Vector2(0,-43),13.,EDGE)
	diamond(c+Vector2(0,-43),12.,INK)
	label(["1","2","3","F"][i],c+Vector2(0,-38),13,GOLD)

func results():
	draw_rect(Rect2(Vector2.ZERO,size),Color("0409139e"))
	var c:=size*.5
	var won:bool=game.phase==game.Phase.WON
	panel(c,604,484)
	panel(c,588,468,Color("11192a"),Color("59412d"))
	label("KÜL KÖPRÜSÜ    /    1-2",c+Vector2(0,-182),20,GOLD,true)
	label("Zafer" if won else "Yenilgi",c+Vector2(0,-127),42,IVORY,true)
	label("%d / 8 dalga    ·    %d düşman    ·    %02d:%02d"%[game.wave+int(won),game.total_kills,int(game.elapsed/60.),int(game.elapsed)%60],c+Vector2(0,-88),19)
	if won:
		for i in 3:
			var p:=c+Vector2((i-1)*127,-44)
			var achieved:bool=[true,game.multi,game.hp*2>=game.max_hp][i]
			diamond(p,21.,GOLD if achieved else EDGE)
			diamond(p,15.,Color("cf712f") if achieved else INK)
			label(["Zafer","Çifte isabet","%50 can"][i],p+Vector2(0,45),16)
		if game.prize.is_empty():
			label("Ödül kaydedilemedi",c+Vector2(0,60),21)
		else:
			var reward:String="%d altın   ·   %d demir"%[game.prize.gold,game.prize.iron]
			if game.prize.armor: reward+="   ·   N +0 zırh"
			if game.prize.tickets: reward+="   ·   1 bilet"
			label(reward,c+Vector2(0,55),20,GOLD)
			label("İlk zafer" if game.prize.first else "Tekrar zaferi",c+Vector2(0,98),17)
	else:
		label(game.last_source,c+Vector2(0,-6),22,Color("ff9d81"))
		label("Köz parladığında ya da Puglin çömeldiğinde yana kaç.",c+Vector2(0,45),18)
		label("Ücretsiz tekrar   ·   Ödül verilmedi",c+Vector2(0,91),17,GOLD)
	for i in 2:
		var pos:=c+Vector2(-131 if i==0 else 131,173)
		panel(pos,235,63,Color("702637") if i==0 else INK,GOLD)
		label(["Tekrar dene","Kampa dön"][i],pos+Vector2(0,7),20)

func _draw():
	if not game:return
	if game.ended():
		if game.finish_time>.35: results()
		return
	enemy_bars()
	meter()
	for i in 3: skill(i)
	if game.finisher_target() and game.skill_wait[3]<=0: skill(3)
	for n in numbers:
		if game.camera.is_position_behind(n.p):continue
		var p:Vector2=game.camera.unproject_position(n.p)
		label(n.text,p+Vector2(0,-94*n.t),26,Color(n.c,1.-smoothstep(.49,.83,n.t)))
	var hint:=message if left>0 else ""
	if game.phase==game.Phase.CROSS and game.next_gate<=0.:
		var gate:=Vector3(0,1.5,-game.section*16.-8.)
		var diff:Vector3=game.camera.to_local(gate)
		hint="Kapıdan geç   ·   "+game.PLACES[game.section+1]
		if diff.z>0: hint="Arkaya dön ve kapıdan geç"
		elif not game.camera.is_position_behind(gate):
			var p:Vector2=game.camera.unproject_position(gate)
			diamond(p,19.,GOLD)
			diamond(p,13.,INK)
			diamond(p,7.,GOLD)
	if hint!="":
		panel(Vector2(size.x*.5,size.y-66),356,40,Color("080e19c8"))
		label(hint,Vector2(size.x*.5,size.y-60),18,GOLD)
