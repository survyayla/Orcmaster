extends SceneTree
## godot --resolution 1600x900 -s capture.gd -- /absolute/output/path
var folder: String

func _init():
	run.call_deferred()

func save_frame(key:String):
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := folder.path_join(key+".png")
	var error := root.get_texture().get_image().save_png(path)
	if error!=OK:
		push_error("Görüntü kaydedilemedi: "+path)
		quit(1)
	print("Captured ",key)

func run():
	var lobby = load("res://lobby.tscn").instantiate()
	root.add_child(lobby)
	var args := OS.get_cmdline_user_args()
	folder = "/tmp" if args.is_empty() else args[0]
	for state in ["main","menu","stage","map","settings","profile","portrait"]:
		match state:
			"menu": lobby.act("Menü")
			"stage": lobby.act("Sefer")
			"map": lobby.act("Macera")
			"settings": lobby.act("Ayarlar")
			"profile","portrait": lobby.act("Warrior")
		if state=="portrait":
			lobby.act("Odak")
			lobby.preview.zoom = 1.
		await save_frame(state)
		lobby.back()
	lobby.hide()
	lobby.queue_free()
	await process_frame
	var arena = load("res://arena.tscn").instantiate()
	root.add_child(arena)
	await save_frame("arena")
	arena.yaw = 3.3
	arena.pitch = 16.
	arena.zoom(-1.55)
	arena.update_camera(.3)
	await save_frame("guard")
	quit()
