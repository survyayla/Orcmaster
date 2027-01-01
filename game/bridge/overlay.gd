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
var bloom:GradientTexture2D
var aura:=GradientTexture2D.new()
var shade:=GradientTexture2D.new()

func setup(scene):
	game=scene
	mouse_filter=MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.gradient=Gradient.new()
	shade.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	shade.fill_to=Vector2.DOWN
	aura.gradient=Gradient.new()
	aura.gradient.offsets=PackedFloat32Array([0.,.52,.91,1.])
	aura.gradient.colors=PackedColorArray([Color.WHITE,Color("e0e4ed"),Color("7b7691"),Color("29253a00")])
	aura.fill=GradientTexture2D.FILL_RADIAL
	aura.fill_from=Vector2(.5,.5)
	aura.fill_to=Vector2(1.,.5)
	aura.width=128
	aura.height=128
	bloom=aura.duplicate()
	bloom.gradient=Gradient.new()
	bloom.gradient.offsets=PackedFloat32Array([0.,.36,.72,1.])
	bloom.gradient.colors=PackedColorArray([Color.WHITE,Color("ffffffbc"),Color("ffffff3a"),Color("ffffff00")])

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

func result_actions() -> Array:
	if not game.is_bridge() and game.phase==game.Phase.WON:
		return ["Tekrar dene","Kampa dön","Sonraki bölüm"]
	return ["Tekrar dene","Kampa dön"]

func action_rect(i:int,count:int)->Rect2:
	var width:=174. if count==3 else 235.
	var x:=(i-(count-1)*.5)*(186. if count==3 else 262.)
	return Rect2(size*.5+Vector2(x-width*.5,141),Vector2(width,63))

func tap(pos:Vector2) -> bool:
	if game.ended():
		if game.finish_time>.35:
			var actions:=result_actions()
			for i in actions.size():
				if not action_rect(i,actions.size()).has_point(pos): continue
				match i:
					0: game.retry()
					1: game.return_to_camp()
					2: game.next_level()
				break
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
	var width:=w*clampf(f,0.,1.)
	draw_rect(Rect2(p,Vector2(width,h)),color.darkened(.39))
	draw_texture_rect(shade,Rect2(p,Vector2(width,h)),false,color.lightened(.17))
	draw_rect(Rect2(p,Vector2(width,1)),color.lightened(.68))
	if h>=10.:
		draw_rect(Rect2(p-Vector2.ONE,Vector2(w+2,h+2)),EDGE,false,1.)
		for j in range(1,5):
			draw_rect(Rect2(p+Vector2(w*.2*j,0),Vector2(1,h)),Color("2b051e83"))
		draw_line(p+Vector2(width,0),p+Vector2(width,h),IVORY,1.)
		diamond(p+Vector2(w+2,h*.5),4.,GOLD)

func meter():
	draw_texture_rect(shade,Rect2(0,0,size.x,144),false,Color("060914b9"))
	var c:=Vector2(size.x*.5,44)
	panel(c,318,63,Color("0b101fdf"))
	label(game.stage_name(),c+Vector2(0,-2),21,GOLD,true)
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
	draw_circle(center,31,Color("451420"))
	draw_texture_rect(aura,Rect2(center-Vector2.ONE*31,Vector2.ONE*62),false,Color("a82c2e"))
	draw_arc(center,28.,-.83*PI,-.12*PI,28,GOLD,1.3,true)
	draw_circle(center,31,EDGE,false,1.5,true)
	draw_texture_rect(HELM,Rect2(center-Vector2.ONE*23,Vector2.ONE*46),false,IVORY)
	if game.hero_flash>0.:
		var tint:=Color(1.,.053,.016,game.hero_flash*1.7)
		draw_texture_rect(shade,Rect2(0,0,size.x,162),false,tint)
		draw_texture_rect(shade,Rect2(0,size.y,size.x,-170),false,tint)

# Reserve a slot above a crowded group rather than drawing names through each other.
func bar_slot(anchor:Vector2,reserved:Array[Rect2]) -> Vector2:
	var p:=anchor.round().clamp(Vector2(53,116),size-Vector2(53,58))
	var offset:=Vector2(48,24)
	var rect:=Rect2(p-offset,Vector2(96,35))
	# Each wave contains at most four actors. Prefer a free slot above the head.
	for j in range(1+reserved.size()*2):
		var rows:=ceilf(j*.5)*(-1. if j%2 else 1.)
		rect.position.y=p.y-offset.y+35.*rows
		if rect.position.y<84. or rect.end.y>size.y-32.: continue
		var used:=false
		for slot in reserved:
			if rect.intersects(slot):
				used=true
				break
		if not used: break
	reserved.append(rect)
	return rect.position+offset

func enemy_bars():
	var reserved:Array[Rect2]=[]
	for actor in game.foes:
		if actor.leader and actor.hp>0:
			reserved.append(Rect2(28,89,293,61))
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
		var anchor:=p
		p=bar_slot(anchor,reserved)
		if p.distance_to(anchor)>18.:
			draw_line(p+Vector2(0,6),anchor,Color("fff1bc80"),1.,true)
		var width:=74.
		var color:=Color("fa6a23") if active else Color("d43a45")
		var t:String=enemy.label
		if enemy.mode==FOE.Mode.STUN:
			color=Color("69cfff")
			t="Sersemledi"
		bar(p-Vector2(width*.5,1.),width,6.,float(enemy.hp)/enemy.maximum,color)
		label(t,p+Vector2(0,-7),14,IVORY)
		if active: diamond(p+Vector2(width*.5+6,2),5,GOLD)

func cut(c:Vector2,axis:Vector2,span:float,tint:Color):
	var v:=axis.orthogonal()
	var heel:=c-axis*span*.48
	var point:=c+axis*span
	var joint:=c+axis*span*.59
	for side in [-1.,1.]:
		var bevel:Vector2=v*side*span*.167
		draw_colored_polygon(PackedVector2Array([heel,heel+bevel*.62,joint+bevel,point]),IVORY if side==1. else tint)
	draw_line(heel,heel-axis*span*.47,GOLD,3.,true)
	draw_line(heel-v*span*.4,heel+v*span*.4,IVORY,2.,true)
	diamond(heel,3.6,EDGE)
	diamond(heel,2.2,IVORY)

func insignia(i:int,c:Vector2,tint:Color):
	match i:
		0:
			cut(c,Vector2(3,-4).normalized(),23.,tint)
			for k in 3:
				var p:=c+Vector2(-19.+k*6.,2.+k*5.)
				draw_line(p,p+Vector2(8.,-11.),tint,1.5,true)
		1:
			# A tapered, twin-edged sweep.
			for j in 2:
				var arc:=PackedVector2Array()
				var mid:=c+Vector2(0,11.+j*5.)
				for n in 29:
					var a:=lerpf(-2.99,-.16,n/28.)
					arc.append(mid+Vector2.from_angle(a)*(27.-j*6.))
				for n in range(28,-1,-1):
					var a:=lerpf(-2.99,-.16,n/28.)
					arc.append(mid+Vector2.from_angle(a)*(27.-j*6.-sin(n*PI/28.)*(5.-j*2.)))
				draw_colored_polygon(arc,IVORY if j==0 else tint)
			diamond(c+Vector2(0,10),4.,GOLD)
		2:
			cut(c,Vector2.UP,22.,tint)
			for s in [-1.,1.]:
				for k in 3:
					var p:=c+Vector2(s*7.,-5.+k*6.)
					var tip:=p+Vector2(s*(14.-k*3.),7.)
					draw_colored_polygon(PackedVector2Array([p,tip,p+Vector2(0,4.)]),tint)
		3:
			cut(c,Vector2(1,-1).normalized(),22.,tint)
			cut(c,Vector2(-1,-1).normalized(),22.,tint)

func skill(i:int):
	var c:=skill_pos(i)
	var wait:float=game.skill_wait[i]
	var ready:=wait<=0.
	var r:=44.
	var tint:=Color(["5ceaff","ffbf51","ce86ff","ff6035"][i])
	var stone:=Color(["115384","922d19","622394","a20921"][i])
	draw_circle(c+Vector2.DOWN*3.,r+4.,Color("03051096"))
	draw_circle(c,r+3.,INK)
	draw_arc(c,r,0,TAU,64,EDGE,3.,true)
	draw_arc(c,r,-2.85,-.56,26,IVORY if ready else EDGE,1.7,true)
	draw_arc(c,r,.42,2.59,26,GOLD if ready else EDGE,1.5,true)
	draw_arc(c,r-4.,0,TAU,64,EDGE,1.,true)
	if ready:
		var mid:=c+Vector2(0,-8)
		draw_texture_rect(aura,Rect2(c-Vector2.ONE*40,Vector2.ONE*80),false,stone)
		draw_texture_rect(aura,Rect2(mid-Vector2.ONE*30,Vector2.ONE*60),false,Color(tint,.55))
		draw_arc(c,r-6.,-2.49,-.64,26,Color(tint,.58),1.5,true)
		insignia(i,mid,tint)
		for s in [-1.,1.]:
			diamond(c+Vector2(s*r,0),4.,GOLD)
			diamond(c+Vector2(s*r,0),2.,tint)
	else:
		draw_arc(c,r-5.,-PI*.5,TAU*clampf(1.-wait/game.RECOVERY[i],0.,1.)-PI*.5,56,GOLD,3.,true)
		label("%.1f"%wait,c,20)
	label(game.SKILLS[i],c+Vector2(0,24),13,IVORY if ready else EDGE)
	diamond(c+Vector2(0,-43),13.,EDGE)
	diamond(c+Vector2(0,-43),12.,INK)
	label(["1","2","3","F"][i],c+Vector2(0,-38),13,GOLD)

func star(center:Vector2,earned:bool,index:int):
	var delay:=.45+.16*index
	var progress:=smoothstep(delay,delay+.29,game.finish_time) if earned else 0.
	var r:=22.+5.*sin(progress*PI)+3.*progress
	var dark:=Color("3b2d28").lerp(Color("cd7023"),progress)
	var light:=Color("77604b").lerp(Color("fff2af"),progress)
	draw_texture_rect(bloom,Rect2(center-Vector2.ONE*48,Vector2.ONE*96),false,Color(Color("f38e21"),progress*.68))
	for i in 14:
		var dir:=Vector2.from_angle(TAU*i/14.+.14)
		draw_line(center+dir*15.,center+dir*(30. if i%2 else 35.),Color(1.,.75,.26,.32*progress),1.,true)
	for i in 10:
		var a:=center+Vector2.UP.rotated(i*PI/5.)*r*(.49 if i%2 else 1.)
		var b:=center+Vector2.UP.rotated((i+1)*PI/5.)*r*(1. if i%2 else .49)
		draw_colored_polygon(PackedVector2Array([center,a,b]),light if i%2 else dark)
		draw_line(a,b,GOLD if earned else EDGE,1.,true)

func wings(c:Vector2,won:bool):
	var tint:=GOLD if won else Color("e49975")
	for side in [-1.,1.]:
		for j in range(4):
			var p:=c+Vector2(24.*side,-9.+9.*j)
			var end:=c+Vector2((116.-17.*j)*side,-34.+j*14.)
			var wing:=PackedVector2Array([p,end,end+Vector2(-17.*side,10.),p+Vector2(0,6.)])
			draw_colored_polygon(wing,tint.darkened(.18+j*.13))
			draw_line(p,end,tint,1.,true)
	diamond(c,45,EDGE)
	diamond(c,42,INK)
	draw_circle(c,33,Color("45212b"))
	draw_arc(c,33,0,TAU,48,tint,1.6,true)
	draw_arc(c,30,0,TAU,48,EDGE,1.,true)
	var mark:=preload("res://ui/icons/crossed-swords.svg") if won else preload("res://ui/icons/tattered-banner.svg")
	draw_texture_rect(mark,Rect2(c-Vector2.ONE*23,Vector2.ONE*46),false,IVORY)

func prizes(c:Vector2):
	if game.prize.is_empty():
		label("Ödül kaydedilemedi",c,21)
		return
	var names:=["%d altın"%game.prize.gold,"%d demir"%game.prize.iron]
	var icons:=[preload("res://ui/icons/coins.svg"),preload("res://ui/icons/metal-bar.svg")]
	if game.prize.get("sword",0):
		names.append("N +0 kılıç")
		icons.append(preload("res://ui/icons/crossed-swords.svg"))
	if game.prize.armor:
		names.append("N +0 zırh")
		icons.append(HELM)
	if game.prize.tickets:
		names.append("1 bilet")
		icons.append(preload("res://ui/icons/scroll-unfurled.svg"))
	var width:=minf(166.,543./names.size())
	for i in names.size():
		var p:=c+Vector2((i-.5*(names.size()-1))*width,0)
		panel(p,width-8,51,Color("0a111e"),Color("785338"))
		draw_texture_rect(icons[i],Rect2(p+Vector2(-56,-17),Vector2.ONE*34),false,GOLD)
		label(names[i],p+Vector2(20,6),17)
	label("İlk zafer" if game.prize.first else "Tekrar zaferi",c+Vector2(0,54),16,GOLD)

func results():
	draw_rect(Rect2(Vector2.ZERO,size),Color("0409139e"))
	var c:=size*.5
	var won:bool=game.phase==game.Phase.WON
	var accent:=Color("51373b") if won else Color("572132")
	panel(c,614,488,Color("090c18f3"),GOLD)
	panel(c,602,476,Color("10182ee7"),EDGE)
	draw_texture_rect(bloom,Rect2(c-Vector2(297,234),Vector2(594,350)),false,accent)
	for x in [-1.,1.]:
		for y in [-1.,1.]:
			var q:=c+Vector2(x*289,y*226)
			var a:=q-Vector2(x*44,0)
			var b:=q-Vector2(0,y*44)
			draw_polyline(PackedVector2Array([a,q-Vector2(x*10,0),q-Vector2(0,y*10),b]),EDGE,1.2,true)
			diamond(q-Vector2(x*12,y*12),4.,GOLD)
			diamond(q-Vector2(x*18,y*18),2.,EDGE)
	wings(c-Vector2(0,233),won)
	for side in [-1.,1.]:
		for y in [-124.,26.,133.]:
			var end:=c+Vector2(266*side,y)
			draw_line(end,c+Vector2((109 if y<0 else 12)*side,y),Color("b88b5866"),1.,true)
			diamond(end,4.,GOLD)
			diamond(end-Vector2(11.*side,0),2.,EDGE)
	label(game.stage_name(),c+Vector2(0,-163),19,GOLD,true)
	label("Zafer" if won else "Yenilgi",c+Vector2(0,-110),44,IVORY,true)
	label("%d / 8 dalga    ·    %d düşman    ·    %02d:%02d"%[game.wave+int(won),game.total_kills,int(game.elapsed/60.),int(game.elapsed)%60],c+Vector2(0,-77),18)
	if won:
		for i in 3:
			var p:=c+Vector2((i-1)*145,-39)
			var achieved:bool=[true,game.multi,game.hp*2>=game.max_hp][i]
			star(p,achieved,i)
			label(["Zafer","Çifte isabet","%50 can"][i],p+Vector2(0,46),16,IVORY if achieved else EDGE)
		prizes(c+Vector2(0,65))
	else:
		label(game.last_source,c+Vector2(0,-12),22,Color("ffac8c"))
		var advice:="Puglin çömeldiğinde yana kaçıp onu heykele yönlendir."
		if game.last_source.begins_with("Imp"):
			advice="Köz parladığında yana kaç. Sonra sipere geç."
		elif game.last_source.begins_with("Köprü Beyi"):
			advice="Hücumda yana kaç. Ağır vuruştan önce uzaklaş."
		label(advice,c+Vector2(0,67),18)
		label("Ücretsiz tekrar   ·   Ödül verilmedi",c+Vector2(0,103),17,GOLD)
	var actions:=result_actions()
	for i in actions.size():
		var rect:=action_rect(i,actions.size())
		panel(rect.get_center(),rect.size.x,63,Color("832940") if i==(2 if actions.size()==3 else 0) else Color("222d42"),GOLD)
		draw_texture_rect(shade,rect.grow(-5),false,Color("fff1cc28"))
		label(actions[i],rect.get_center()+Vector2(0,7),20)

func _draw():
	if not game:return
	if game.ended():
		if game.finish_time>.35: results()
		return
	if game.is_bridge():
		enemy_bars()
		meter()
	elif game.run.ended: return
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
