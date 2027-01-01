extends SceneTree
## At 30 fps, four 60 Hz gameplay ticks per frame give a continuous 2x run.
var scene
var finish:=0
var frame:=0
const Driver=preload("res://route_driver.gd")

func _initialize():
	start.call_deferred()

func start():
	scene=load("res://arena.tscn").instantiate()
	scene.progress=scene.Progress.new("user://trial_%d.cfg"%Time.get_ticks_usec())
	root.add_child(scene)
	scene.set_physics_process(false)
	root.msaa_3d=Viewport.MSAA_DISABLED

func _process(_dt):
	if not scene: return false
	if frame%120==0:
		print("Frame ",frame,"  wave ",scene.run.wave+1,"  hp ",scene.run.health)
	frame+=1
	if frame<8: return false
	for i in 4:
		if scene.run.ended: break
		Driver.step(scene)
	if scene.run.ended:
		finish+=1
		if finish==1: print("Run ended ",scene.run.time,"   kills ",scene.run.total,"   HP ",scene.run.health)
		if finish>=50: quit()
	elif frame>2300:
		quit(1)
	return false
