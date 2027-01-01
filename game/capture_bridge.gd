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
	if "results" in args:
		# Pose a full reward row without granting items or touching a player save.
		for actor in scene.foes: actor.queue_free()
		scene.foes.clear()
		for pad in scene.pads: pad.hide()
		scene.return_button.hide()
		scene.phase=scene.Phase.WON
		scene.wave=7
		scene.total_kills=27
		scene.elapsed=108.
		scene.multi=true
		scene.finish_time=1.8
		scene.prize={"gold":60,"iron":3,"armor":1,"tickets":1,"first":true}
		await frame("bridge_victory")
		scene.phase=scene.Phase.LOST
		scene.total_kills=24
		scene.last_source="Köprü Beyi   ·   65 hasar"
		await frame("bridge_defeat")
		quit()
		return
	if "spans" in args:
		await span(1,2,-.49,20.,"bridge_chains")
		await span(2,4,-.69,21.,"bridge_foundry")
		quit()
		return
	if not "skills" in args:
		scene.foes[0].warn(scene.body.position)
		scene.foes[0].tick(scene,.52,false)
		await frame("bridge")
		await span(3,7,.31,18.,"bridge_boss")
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

func span(index:int, wave:int, yaw:float, pitch:float, tag:String):
	for actor in scene.foes: actor.queue_free()
	scene.foes.clear()
	for i in index: scene.deck.gates[i].position.y=5.1
	scene.section=index
	scene.wave=wave
	scene.body.position=Vector3(0,0,4.-index*scene.Deck.SPAN)
	scene.sparks_node.position=scene.body.position
	scene.spawn_wave()
	scene.overlay.left=0.
	scene.yaw=yaw
	scene.pitch=pitch
	scene.update_camera(.4)
	await frame(tag)
