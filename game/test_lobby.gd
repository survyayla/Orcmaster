extends SceneTree

func _init():
	run.call_deferred()

func click(lobby, key):
	var point = lobby.areas[key].get_center()*lobby.ui_scale
	assert(lobby.at_point(point)==key)
	for state in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = point
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = state
		root.push_input(e,true)
	await process_frame
	await process_frame

func run():
	change_scene_to_file("res://lobby.tscn")
	await scene_changed
	await process_frame
	var lobby = current_scene
	await click(lobby,"Menü")
	assert(lobby.pages.back()=="Menü")
	await click(lobby,"Demirci")
	assert(lobby.message.contains("Kırık Kapı"))
	await click(lobby,"Geri")
	for mode in ["PvP","Co-op","Ayarlar","Warrior"]:
		await click(lobby,mode)
		assert(lobby.pages.back()==mode)
		await click(lobby,"Geri")
	await click(lobby,"PvE")
	await click(lobby,"Macera")
	await click(lobby,"1-2")
	assert(lobby.message_time>0 and lobby.pages.back()=="Macera")
	await click(lobby,"1-1")
	assert(lobby.pages.back()=="Kırık Kapı")
	for i in 3:
		await click(lobby,"Geri")
	await click(lobby,"Sefer")
	await click(lobby,"Başlat")
	assert(current_scene.name=="KirikKapi")
	current_scene.return_button.pressed.emit()
	await scene_changed
	assert(current_scene.name=="Kamp")
	print("PASS menu, locked items, modes, map, arena and back")
	quit()
