extends SceneTree
# godot --resolution 1600x900 -s capture.gd -- /absolute/output/path
func _init():
	run.call_deferred()

func run():
	var lobby = load("res://lobby.tscn").instantiate()
	root.add_child(lobby)
	var args := OS.get_cmdline_user_args()
	var folder := "/tmp" if args.is_empty() else args[0]
	for state in ["main","menu","stage","map","settings"]:
		match state:
			"menu": lobby.act("Menü")
			"stage": lobby.act("Sefer")
			"map": lobby.act("Macera")
			"settings": lobby.act("Ayarlar")
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := folder.path_join(state+".png")
		var err := root.get_texture().get_image().save_png(path)
		if err!=OK:
			push_error("Görüntü kaydedilemedi: "+path)
			quit(1)
			return
		lobby.back()
	quit()
