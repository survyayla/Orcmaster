extends SceneTree
const Driver=preload("res://route_driver.gd")

func _init():
	test.call_deferred()

func wait_for_defeat(scene):
	var game=scene.run
	scene.stick=Vector2.ZERO
	for i in 3600:
		if game.ended: break
		scene._physics_process(1./60.)
	assert(game.ended and game.health==0)
	assert(game.ui.retry.visible)
	var checkpoint:int=game.wave
	game.ui.retry.pressed.emit()
	assert(game.health==500 and game.wave==checkpoint and not game.ui.retry.visible)
	assert(game.enemies.size()==game.WAVES[checkpoint].size())
	assert(not scene.rolling and not scene.queued and scene.chain==0)

func check_thresholds(game,level):
	var front:float=game.FRONT[game.wave]
	var gate:int=game.GATE[game.wave]
	assert(is_equal_approx(game.confine(Vector3(0,0,-120)).z,front))
	if gate<0: return
	# No early entry while the portcullis is rising. Moving beside an open
	# gate must stop at the wall, never snap sideways into the passage.
	var side:=Vector3(3.,0,front)
	game.cleared=true
	level.lifts[gate]=.7
	assert(is_equal_approx(game.confine(Vector3(0,0,-120)).z,front))
	level.lifts[gate]=1.
	assert(game.confine(side+Vector3.FORWARD,side).is_equal_approx(side))
	assert(game.confine(Vector3(0,0,front-1.)).z<front)
	level.lifts[gate]=0.
	game.cleared=false

func check_helmet(foe):
	var rig=foe.model.get_node("Armature/Skeleton3D")
	var data=rig.get_node("EmberGuard").mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var bones:PackedInt32Array=data[Mesh.ARRAY_BONES]
	var horns:=[false,false]
	for i in vertices.size():
		var v:=vertices[i]
		if v.y>1.86 and absf(v.x)>.16 and absf(v.x)<.4:
			assert(bones[4*i]==rig.find_bone("Head"))
			horns[int(v.x>0.)]=true
	assert(horns.all(func(bound): return bound))

func test():
	var scene=load("res://arena.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	var game=scene.run
	var level=scene.room
	assert(game.enemies.size()==2 and level.gates.size()==4)
	assert(game.obstructed(Vector3(2.54,0,-19),Vector3(2.54,0,-26)))
	assert(not game.obstructed(Vector3(0,0,-19),Vector3(0,0,-26)))
	scene.stick=Vector2.UP
	scene.roll()
	for i in 240: scene._physics_process(1./60.)
	assert(scene.body.position.z>=game.FRONT[0] and game.wave==0)
	wait_for_defeat(scene)
	var current:=-1
	var before:float=game.time
	var crossed:=0
	for i in 18000:
		if game.ended: break
		if current!=game.wave:
			assert(current+1==game.wave)
			current=game.wave
			check_thresholds(game,level)
			if current in [0,7]: check_helmet(game.enemies[0])
			print("WAVE ",current+1,"   t ", snappedf(game.time-before,.1),"   z ",snappedf(scene.body.position.z,.1),"   HP ",game.health)
		Driver.step(scene)
		assert(scene.camera.position.is_finite())
		for pillar in level.GUARDS:
			assert(scene.body.position.distance_to(pillar)>1.21)
		if game.cleared and not game.ended and crossed==current:
			crossed+=1
			var saved:Vector3=scene.body.position
			scene.stick=Vector2.ZERO
			for k in 35: scene._physics_process(1./60.)
			assert(game.wave==current and game.cleared)
			assert(saved.distance_to(scene.body.position)<.9)
		if i%60==0: await process_frame
	print("END   hp ",game.health,"  wave ",game.wave+1,"  kills ",game.total,"  z ",scene.body.position.z)
	assert(game.ended and game.health>0 and game.wave==7 and game.total==26)
	assert(level.unlocked==4 and crossed==7)
	game.attempt_again()
	assert(game.wave==0 and level.unlocked==0 and game.total==0)
	for i in 900:
		if game.wave==1: break
		Driver.step(scene)
	assert(game.wave==1)
	wait_for_defeat(scene)
	assert(game.wave==1 and level.unlocked==1 and game.total==2)
	print("PASS eight sequential fights, wall collision, defeat, retry, reinforcements, victory and replay")
	quit()
