extends Control
const INK:=Color("080d19dd")
const GOLD:=Color("eabd77")
const PALE:=Color("ffebc3")
const TITLE=preload("res://ui/cinzel.ttf")
var game
var retry:=Button.new()

func setup():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(retry)
	retry.size=Vector2(256,58)
	retry.pressed.connect(game.attempt_again)
	retry.add_theme_font_size_override("font_size",21)
	retry.add_theme_color_override("font_color",PALE)
	var frame:=StyleBoxFlat.new()
	frame.bg_color=Color("672531")
	frame.border_color=GOLD
	frame.set_border_width_all(2)
	frame.set_corner_radius_all(6)
	retry.add_theme_stylebox_override("normal",frame)
	refresh()

func refresh():
	size=get_viewport_rect().size
	retry.visible=game.ended
	if game.ended:
		retry.position=size*.5+Vector2(-128,50)
		retry.text="Bölümü tekrarla" if game.health else "Dalgayı tekrarla"
	for pad in game.arena.pads:
		pad.visible=not game.ended
	queue_redraw()

func caption(pos:Vector2,text:String,px:int,col:Color,fancy:=false):
	var font:Font=TITLE if fancy else ThemeDB.fallback_font
	draw_string_outline(font,pos-Vector2(300,0),text,HORIZONTAL_ALIGNMENT_CENTER,600,px,5,Color("060916bb"))
	draw_string(font,pos-Vector2(300,0),text,HORIZONTAL_ALIGNMENT_CENTER,600,px,col)

func diamond(p:Vector2,r:float,c:Color):
	draw_colored_polygon(PackedVector2Array([p+Vector2.LEFT*r,p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r]),c)

func bar(center:Vector2,w:float,h:float,f:float,c:Color):
	var r:=Rect2(center-Vector2(w,h)*.5,Vector2(w,h))
	draw_rect(r.grow(2.),Color("090717"))
	draw_rect(r,Color("38212a"))
	draw_rect(Rect2(r.position,Vector2(w*f,h)),c)
	draw_rect(Rect2(r.position,Vector2(w*f,h*.31)),Color("ffdeb744"))
	draw_rect(r.grow(2.),Color("c99058"),false,1.)

func project(p:Vector3)->Vector2:
	return game.arena.camera.unproject_position(p)

func _draw():
	var mid:=size.x*.5
	var camera:Camera3D=game.arena.camera
	if game.invincibility>.12:
		draw_rect(Rect2(Vector2.ZERO,size),Color(.9,.044,.033,(game.invincibility-.12)*.36))
	for foe in game.enemies:
		if foe.hp<=0: continue
		var point:Vector3=foe.position+Vector3.UP*foe.size_factor*2.18
		var screen:=project(point)
		if camera.is_position_behind(point) or not Rect2(0,0,size.x,size.y).has_point(screen):
			var v:Vector3=camera.to_local(foe.position)
			var axis:=Vector2(v.x,v.z).normalized()
			var c:=size*.5+axis*Vector2(mid-73,size.y*.42)
			draw_colored_polygon(PackedVector2Array([c+axis*13.,c+axis.orthogonal()*9.,c-axis.orthogonal()*9.]),Color("ff7556"))
		if foe.kind==foe.Kind.FOREMAN:
			bar(Vector2(mid,61),348,10,float(foe.hp)/foe.maximum,Color("cd3737"))
			caption(Vector2(mid,39),"8 / 8    ·    USTABAŞI",22,PALE,true)
		elif not camera.is_position_behind(point):
			bar(screen,62,5,float(foe.hp)/foe.maximum,Color("c93638"))
	for event in game.hits:
		if camera.is_position_behind(event.p): continue
		var f:float=1.-event.life/.32
		var c:=project(event.p)
		var tint:=Color("ff6d3e" if event.red else "ffe183")
		tint.a=1.-f*f
		for i in 11:
			var axis:=Vector2.RIGHT.rotated(i*TAU/11.+event.p.z)
			var d:float=(19+i%4*18)*sqrt(f)
			draw_line(c+axis*d*.6,c+axis*d,tint,2.6*(1.-f),true)
		if event.damage: caption(c-Vector2(0,30+f*48.),str(event.damage),24,tint)
	if game.ended:
		draw_rect(Rect2(Vector2(0,size.y*.5-120),Vector2(size.x,264)),INK)
		var win:bool=game.health>0
		caption(size*.5-Vector2(0,36),"Son Ocak düştü" if win else "Yenilgi",39,GOLD,true)
		caption(size*.5+Vector2(0,14),"%d / 8 dalga    •    %d düşman    •    %d dk %02d sn"%[8 if win else game.wave,game.total,int(game.time/60),int(game.time)%60],22,PALE)
		return
	draw_rect(Rect2(24,18,265,61),INK)
	draw_rect(Rect2(24,18,265,61),Color("946436"),false,1.)
	caption(Vector2(156,44),game.NAMES[game.wave],20,PALE,true)
	bar(Vector2(156,62),222,10,float(game.health)/game.MAX_HP,Color("bf3240"))
	caption(Vector2(156,67),str(game.health)+" / 500",14,PALE)
	for enemy in game.enemies:
		if enemy.kind==enemy.Kind.FOREMAN and enemy.hp: return
	var advance:bool=game.cleared
	var title:="İlerle" if advance else "Dalga  %d / 8"%(game.wave+1)
	caption(Vector2(mid,40),title,22,GOLD if advance else PALE,true)
	draw_line(Vector2(mid-105,61),Vector2(mid+105,61),Color("d6a264"),1.,true)
	for i in 8:
		var p:=Vector2(mid+(i-3.5)*25,61)
		diamond(p,9 if i==game.wave else 7,INK)
		diamond(p,7 if i==game.wave else 5,GOLD)
		if i>game.wave or (i==game.wave and not advance):
			diamond(p,5 if i==game.wave else 3,Color("ce3829") if i==game.wave else INK)
	if advance and game.banner_time>0.:
		caption(Vector2(mid,104),"Geçit açıldı",21,PALE)
