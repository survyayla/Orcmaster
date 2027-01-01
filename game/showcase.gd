extends SceneTree
## Offline camera pass. Play the same arena, driving its real input and animations.
var arena
var frame := -1
var fps := 30

func _initialize():
	call_deferred("start")

func start():
	arena = load("res://arena.tscn").instantiate()
	root.add_child(arena)
	arena.hud.hide()
	arena.set_physics_process(false)
	root.msaa_3d = Viewport.MSAA_4X
	if OS.get_cmdline_user_args().size():
		fps = int(OS.get_cmdline_user_args()[0])
	frame = 0

func shot(angle:float, height:float, distance:float, focus:float, fov:float):
	var cam: Camera3D = arena.camera
	cam.fov = fov
	cam.position = arena.body.position + Vector3(sin(angle)*distance,height,cos(angle)*distance)
	cam.look_at(arena.body.position + Vector3.UP*focus)

func _process(_dt):
	if frame<0:
		return false
	var t := float(frame)/fps
	var slow := t>=10.0 and t<14.5
	var rate := .55 if slow else 1.0
	arena.player.speed_scale = rate
	if frame==fps*6:
		arena.body.position.z = 6.6
	if frame==fps*9:
		arena.body.position = Vector3.ZERO
	arena.stick = Vector2.UP if t>=6 and t<8.0 else Vector2.ZERO
	if frame==fps*8:
		arena.roll()
	if frame==fps*10 or frame==fps*15:
		arena.strike()
	if arena.busy>0 and arena.chain!=0 and not arena.queued:
		arena.strike()
	arena._physics_process(rate/fps)
	if t<3:
		shot(2.58+t*.23,1.18+.08*t,2.32+.19*t,1.27-.045*t,25)
	elif t<6:
		var u := (t-3)/3
		shot(3.28+2.21*u,.76+.52*u,3.98+.24*u,.87,29)
	elif t<9.0:
		shot(1.84+.29*(t-6),1.26,4.4,.88,32)
	elif t<14.5:
		shot(3.95-.285*(t-9.0),1.58+.12*(t-8.95),4.72,1.04,34)
	elif t<17.7:
		shot(-.7+.35*(t-14.5),2.44,4.22,.97,36)
	else:
		shot(3.54-(t-17.7)*.19,.89,4.05-(t-17.7)*.21,.88,29)
	frame+=1
	return frame>=fps*20
