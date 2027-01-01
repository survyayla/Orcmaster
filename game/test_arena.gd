extends SceneTree

func _init():
	run.call_deferred()

func run():
	var scene = load("res://arena.tscn").instantiate()
	scene.expedition=false
	root.add_child(scene)
	scene.set_physics_process(false)
	var armor = scene.hero.get_node("Armature/Skeleton3D/EmberGuard")
	assert(armor.mesh.get_surface_count()==1)
	assert(armor.skin.get_bind_count()==armor.get_parent().get_bone_count())
	assert(armor.mesh.surface_get_array_len(0)>0)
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
	scene._physics_process(1.2)
	scene.strike()
	scene.roll()
	assert(not scene.rolling)
	scene.strike()
	scene._physics_process(scene.busy-.10)
	scene.roll()
	assert(scene.rolling and not scene.queued)
	scene._physics_process(.6)
	assert(not scene.rolling and scene.chain==0)
	print("PASS armor, recovery cancel, movement, touch, combo, roll distance, cooldown, camera")
	quit()
