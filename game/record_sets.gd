extends SceneTree
## godot --audio-driver Dummy --write-movie ../Sets.avi --fixed-fps 24 -s record_sets.gd
var scene
var frame:=-1

func _initialize():
	create_actor.call_deferred(0)

func create_actor(index:int):
	if scene: scene.free()
	scene=load("res://arena.tscn").instantiate()
	scene.expedition=false
	scene.equipment.worn.fill(index)
	root.add_child(scene)
	scene.hud.hide()
	scene.pitch=8.
	scene.yaw=3.7
	scene.desired_distance=3.64
	scene.follow_distance=3.64
	scene.camera.fov=42.
	scene.update_camera()
	frame=index*80

func _process(_dt):
	if frame<0: return false
	var step:=frame%80
	if step==0 and frame>0:
		if frame==240:
			quit()
			return false
		create_actor(frame/80)
	if step in [9,17,32]: scene.strike()
	scene.yaw=3.7-1.46*smoothstep(0.,79.,step)
	scene.pitch=8.+8.*sin(step*PI/80.)
	if step==10: print("Set ",int(frame/80))
	frame+=1
	return false
