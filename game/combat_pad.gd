extends Control
## Touch targets remain fixed while the stick and cooldown are drawn inside.
const BRASS := Color("c59151")
const IVORY := Color("fff0c9")
const RIM := Color("ffd996")
const EDGE := Color("87613f")
const INK := Color("080e1bef")
var kind: int
var stick := Vector2.ZERO
var remaining := 0.
var lit := false

func _init(index: int):
	kind = index
	size = Vector2(136,136)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func refresh(axis: Vector2, wait: float, engaged: bool):
	if axis!=stick or wait!=remaining or lit!=engaged:
		stick=axis
		remaining=wait
		lit=engaged
		queue_redraw()

func diamond(center:Vector2, radius:float, tint:Color):
	var points := PackedVector2Array()
	for i in 4:
		points.append(center + Vector2.UP.rotated(i*PI/2.)*radius)
	draw_colored_polygon(points,tint)

func circle(c:Vector2, radius:float, color:Color, weight:float):
	draw_arc(c,radius,0.,TAU,90,color,weight,true)

func _draw():
	var c := size*.5
	var radius := 64. if kind!=2 else 55.
	draw_circle(c+Vector2.DOWN*4.,radius+4.,Color("06081170"))
	draw_circle(c,radius,Color("08102186") if kind==0 else INK)
	circle(c,radius,BRASS,1.6)
	circle(c,radius-5.,EDGE,1.)
	for i in 4:
		var a := i*PI/2.
		draw_arc(c,radius-2.,a-.45,a+.45,24,BRASS,1.1,true)
		diamond(c+Vector2.RIGHT.rotated(a)*radius,4.,RIM)
	if kind==0:
		for i in 4:
			var axis := Vector2.UP.rotated(i*PI/2.)
			var tip := c+axis*52.
			var base := c+axis*43.
			draw_polyline(PackedVector2Array([base+axis.orthogonal()*7.,tip,base-axis.orthogonal()*7.]),RIM,2.,true)
		var knob := c+stick*34.
		draw_circle(knob,28.,INK)
		circle(knob,26.,BRASS,1.7)
		circle(knob,22.,EDGE,1.)
		diamond(knob,9.,RIM)
		diamond(knob,6.,INK)
		return
	var fill := Color("8c2635") if kind==1 else Color("29374a")
	if lit:
		fill=fill.lightened(.32)
	for j in 8:
		draw_circle(c,(radius-7.)*(1.-j*.11),fill.darkened(.37-j*.05))
	if remaining > 0.:
		draw_circle(c,radius-6.,INK)
		draw_arc(c,radius-6.,-PI*.5,-PI*.5+TAU*(1.-remaining/1.2),68,RIM,4.,true)
		draw_string(ThemeDB.fallback_font,c+Vector2(-40,8),"%.1f"%remaining,HORIZONTAL_ALIGNMENT_CENTER,80,23,IVORY)
		return
	if kind==1:
		var grip := c+Vector2(-11,3)
		var dir := Vector2(1,-1).normalized()
		var side := dir.orthogonal()
		draw_line(grip-dir*14.,grip+dir*9.,BRASS,5.,true)
		diamond(grip-dir*15.,4.,RIM)
		draw_line(grip-side*15.,grip+side*15.,RIM,4.,true)
		var point := grip+dir*53.
		for sign_x in [-1,1]:
			var a := grip+dir*5.
			var b: Vector2 = a+side*sign_x*6.
			draw_colored_polygon(PackedVector2Array([a,b,b+dir*33.,point]),IVORY if sign_x>0 else BRASS)
	else:
		var origin := c+Vector2(0,-10)
		draw_arc(origin,17.,-2.3,2.64,32,IVORY,4.,true)
		var end := origin+Vector2.RIGHT.rotated(-2.3)*17.
		draw_colored_polygon(PackedVector2Array([end+Vector2(-3,10),end+Vector2(-5,-4),end+Vector2(9,1)]),IVORY)
		for j in 3:
			draw_line(origin+Vector2(-26,1+j*5),origin+Vector2(-12+j*4,1+j*5),BRASS,1.8,true)
	draw_string(ThemeDB.fallback_font,c+Vector2(-40,36 if kind==1 else 31),"KILIÇ" if kind==1 else "TAKLA",HORIZONTAL_ALIGNMENT_CENTER,80,15,IVORY)
