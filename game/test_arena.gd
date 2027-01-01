extends SceneTree

func _init():
	run.call_deferred()

func run():
	var scene = load("res://arena.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	assert(scene.player.has_animation("Jog_Fwd"))
	assert(scene.hero.get_node("Armature/Skeleton3D").find_bone("hand_r")>=0)
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = scene.pads[0].get_rect().get_center()
	scene._input(touch)
	var drag := InputEventScreenDrag.new()
	drag.position = touch.position+Vector2(0,-60)
	scene._input(drag)
	scene._physics_process(0.25)
	assert(scene.body.position.is_equal_approx(Vector3.FORWARD))
	touch.pressed = false
	scene._input(touch)
	assert(scene.stick==Vector2.ZERO)
	scene.strike()
	for i in 3:
		assert(scene.player.current_animation==scene.COMBO[i])
		scene.strike()
		scene._physics_process(scene.busy)
	assert(scene.busy==0)
	var start = scene.body.position
	scene.roll()
	for frame in 37:
		scene._physics_process(1.0/60)
	assert(is_equal_approx(scene.body.position.distance_to(start),3.0))
	scene.roll()
	assert(not scene.rolling)
	scene.orbit(Vector2(100,1000))
	assert(scene.pitch==40)
	print("PASS movement, touch, combo, roll distance, cooldown, camera")
	quit()
