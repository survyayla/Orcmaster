extends SceneTree
## Run with godot --headless -s test_motion.gd after importing the project.
func _init():
	run.call_deferred()

func finger(scene, id:int, point:Vector2, down:bool):
	var event:=InputEventScreenTouch.new()
	event.index=id
	event.position=point
	event.pressed=down
	scene._input(event)

func drag(scene, id:int, point:Vector2, diff:Vector2):
	var event:=InputEventScreenDrag.new()
	event.index=id
	event.position=point
	event.relative=diff
	scene._input(event)

func run():
	var scene=load("res://arena.tscn").instantiate()
	scene.expedition=false
	root.add_child(scene)
	scene.set_physics_process(false)
	var start:Vector2=scene.pads[0].get_rect().get_center()
	finger(scene,0,start,true)
	drag(scene,0,start+Vector2.UP*60,Vector2.UP*60)
	finger(scene,1,Vector2(520,302),true)
	finger(scene,2,Vector2(764,310),true)
	var heading:float=scene.yaw
	drag(scene,2,Vector2(910,310),Vector2(146,0))
	assert(scene.desired_distance<4. and scene.yaw==heading)
	assert(scene.stick==Vector2.UP)
	finger(scene,2,Vector2(910,310),false)
	drag(scene,1,Vector2(515,310),Vector2(-5,8))
	assert(scene.yaw!=heading)
	finger(scene,1,Vector2(515,310),false)
	finger(scene,0,start,false)
	assert(scene.orbit_contacts.is_empty() and scene.stick==Vector2.ZERO)
	scene.zoom(-20.)
	assert(is_equal_approx(scene.desired_distance,2.1))
	scene.zoom(20.)
	assert(is_equal_approx(scene.desired_distance,6.5))
	scene.yaw=0.
	scene.body.position=Vector3(0,0,8)
	scene.update_camera()
	assert(scene.camera.position.z<=9.251)
	scene.body.position=Vector3.ZERO
	scene.update_camera(.1)
	assert(scene.follow_distance<5.)
	for hz in [30,60,120]:
		scene.hero.rotation.y=PI
		scene.body.position=Vector3.ZERO
		var dt:float=1./hz
		scene.strike()
		for i in 3:
			assert(scene.player.current_animation==scene.COMBO[i])
			assert(scene.action==i)
			scene.strike()
			var previous:=0.
			for frame in 3*hz:
				if scene.action!=i:
					break
				scene._physics_process(dt)
				if scene.action==i:
					assert(scene.player.current_animation_position>=previous)
					previous=scene.player.current_animation_position
		assert(scene.busy==0 and scene.action==-1)
		assert(absf(scene.body.position.z+1.688)<.001)
		scene.roll()
		for step in hz:
			scene._physics_process(dt)
		assert(not scene.rolling and absf(scene.body.position.z+4.688)<.001)
		assert(scene.player.current_animation=="Sword_Idle")
		for step in hz:
			scene._physics_process(dt)
		print("PASS ",hz," Hz: combo timing, distance, roll, recovery")
	print("PASS pinch zoom, joystick isolation, wall camera")
	quit()
