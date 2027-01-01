extends SceneTree
## Stage reproducible gameplay poses for visual checks, without writing to the save.
## godot --fixed-fps 30 -s capture_bridge.gd -- /absolute/output/folder
var scene
var folder:String
func _init():
	run.call_deferred()

func frame(tag:String):
	scene.overlay.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var file:=folder.path_join(tag+".png")
	if root.get_texture().get_image().save_png(file)!=OK:
		push_error(file)
		quit(1)
	print(file)

func run():
	var args:=OS.get_cmdline_user_args()
	if args.is_empty() or not DirAccess.dir_exists_absolute(args[0]):
		quit(1)
		return
	folder=args[0]
	scene=load("res://bridge/bridge.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.overlay.set_process(false)
	for i in 3: await process_frame
	if not "skills" in args:
		scene.foes[0].warn(scene.body.position)
		scene.foes[0].tick(scene,.52,false)
		await frame("bridge")
		for actor in scene.foes: actor.queue_free()
		scene.foes.clear()
		for gate in scene.deck.gates:gate.position.y=5.1
		scene.section=3
		scene.wave=7
		scene.body.position=Vector3(0,0,-44)
		scene.spawn_wave()
		scene.overlay.left=0.
		scene.yaw=.31
		scene.pitch=18.
		scene.update_camera(.4)
		await frame("bridge_boss")
		quit()
		return
	for i in 4:
		scene.body.position=Vector3(0,0,1.6 if i%2 else 3.5)
		scene.hero.rotation.y=PI
		scene.yaw=.31 if i%2 else -.88
		scene.pitch=20.
		scene.desired_distance=5.45
		scene.foes[0].position=Vector3(-.45,0,.14)
		scene.foes[1].position=Vector3(.72,0,-.17)
		for foe in scene.foes:
			foe.hp=90
			foe.mode=scene.Foe.Mode.SEEK
			foe.flash_time=0.
			foe.play("Idle")
		if i==3: scene.foes[0].hp=12
		scene.skill_wait.fill(0.)
		scene.cast(i)
		for j in 16: scene.advance_action(scene.duration*.51/16.)
		scene.update_camera(.5)
		await frame(["bridge_dash","bridge_cleave","bridge_pierce","bridge_finish"][i])
		scene.advance_action(scene.duration)
		scene.overlay.numbers.clear()
		await process_frame
	quit()
