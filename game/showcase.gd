extends SceneTree
## Offline character reel. Both speeds use the arena's animation clock.
var arena
var frame := -1
var fps := 30
var preview := false

func _initialize():
	call_deferred("start")

func start():
	arena = load("res://arena.tscn").instantiate()
	arena.expedition=false
	root.add_child(arena)
	arena.hud.hide()
	arena.set_physics_process(false)
	var args := OS.get_cmdline_user_args()
	if args.size():
		fps = maxi(1,int(args[0]))
	preview = args.has("proof")
	root.msaa_3d = Viewport.MSAA_DISABLED if preview else Viewport.MSAA_2X
	frame = 0

func shot(angle:float, height:float, distance:float, focus:float, fov:float, shift:=Vector3.ZERO):
	var cam: Camera3D = arena.camera
	var center: Vector3 = arena.body.position + shift
	cam.fov = fov
	cam.position = center + Vector3(sin(angle)*distance,height,cos(angle)*distance)
	cam.look_at(center+Vector3.UP*focus)

func _process(_dt):
	if frame<0:
		return false
	var t := float(frame)/fps
	var slow := t>=12. and t<17.
	var rate := .56 if slow else 1.
	if frame==fps*8:
		arena.body.position.z = 6.6
	if frame==fps*11:
		arena.body.position = Vector3.ZERO
	if frame==fps*18:
		arena.body.position = Vector3(0,0,1.3)
	arena.stick = Vector2.UP if t>=8 and t<10. else Vector2.ZERO
	if frame==fps*10:
		arena.roll()
	if frame==fps*12 or frame==fps*18:
		arena.strike()
	if arena.busy>0 and arena.chain!=0 and not arena.queued:
		arena.strike()
	arena._physics_process(rate/fps)
	if t<3:
		# The circlet and uncovered face.
		var u := t/3.
		shot(2.82+.62*u,1.52-.085*u,1.36+1.24*u,1.441-.196*u,25)
	elif t<5:
		# Moving detail of the fuller, crossguard and gauntlet.
		var u := (t-3.)*.5
		shot(.38+.79*u,1.07+.26*u,2.04+.25*u,1.016-.036*u,26,Vector3(.58,0,-.39+.1*u))
	elif t<8:
		var u := (t-5.)/3.
		shot(3.39+2.48*u,.69+.63*u,4.19+.17*u,.85,28)
	elif t<11.:
		shot(1.64+.315*(t-8.),1.13,4.37,.85,33)
	elif t<18.:
		shot(4.21-.29*(t-11.),1.28+.165*(t-11.),4.58,1.06,33,Vector3(0,0,-.25))
	elif t<21.:
		shot(-.78+.31*(t-18.),2.39,4.43,.94,35)
	else:
		var u := (t-21.)/3.
		shot(3.57-.74*u,1.03+.14*u,4.75-.68*u,.86,28)
	frame+=1
	return frame>=fps*24
