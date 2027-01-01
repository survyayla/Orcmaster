extends SceneTree

func _init():
	preload("res://gear.gd").profile_path=""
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

func rotate_guard(lobby):
	var start:float=lobby.champion.facing
	var button:=InputEventMouseButton.new()
	button.position=lobby.areas["Muhafız"].get_center()*lobby.ui_scale
	button.button_index=MOUSE_BUTTON_LEFT
	button.pressed=true
	lobby._gui_input(button)
	assert(lobby.pressed=="Muhafız")
	var drag:=InputEventMouseMotion.new()
	drag.relative=Vector2(78.,0)*lobby.ui_scale
	lobby._gui_input(drag)
	button.pressed=false
	lobby._gui_input(button)
	assert(not is_equal_approx(start,lobby.champion.facing))
	assert(lobby.preview==null)

func run():
	change_scene_to_file("res://lobby.tscn")
	await scene_changed
	await process_frame
	var lobby = current_scene
	var file:="user://lobby_%d.cfg"%Time.get_ticks_usec()
	lobby.bridge_save=lobby.Progress.new(file)
	assert(lobby.champion.rig.has_node("EmberGuard"))
	rotate_guard(lobby)
	await click(lobby,"Kamp")
	assert(is_equal_approx(lobby.champion.facing,lobby.champion.REST))
	await click(lobby,"Muhafız")
	assert(lobby.preview and lobby.pages.back()=="Warrior")
	await click(lobby,"Geri")
	await click(lobby,"Menü")
	rotate_guard(lobby)
	await click(lobby,"Karakter")
	assert(lobby.preview and lobby.pages.back()=="Warrior")
	await click(lobby,"Geri")
	await click(lobby,"Macera")
	assert(lobby.pages.back()=="Macera")
	await click(lobby,"Geri")
	await click(lobby,"Hedefler")
	assert(lobby.pages.back()=="Kırık Kapı")
	await click(lobby,"Geri")
	await click(lobby,"Ayarlar")
	assert(lobby.pages.back()=="Ayarlar")
	await click(lobby,"Geri")
	assert(lobby.pages.back()=="Menü")
	await click(lobby,"Demirci")
	assert(lobby.message.contains("Kırık Kapı"))
	await click(lobby,"Geri")
	for mode in ["PvP","Co-op","Ayarlar","Warrior"]:
		await click(lobby,mode)
		assert(lobby.pages.back()==mode)
		if mode=="Warrior":
			assert(is_instance_valid(lobby.preview))
			await click(lobby,"Odak")
			assert(lobby.preview.close_up)
			var start = lobby.preview.angle
			var drag := InputEventMouseMotion.new()
			drag.position = lobby.areas["Döndür"].get_center()*lobby.ui_scale
			drag.relative = Vector2(64.,0)
			var press := InputEventMouseButton.new()
			press.button_index = MOUSE_BUTTON_LEFT
			press.position = drag.position
			press.pressed = true
			lobby._gui_input(press)
			lobby._gui_input(drag)
			press.pressed = false
			lobby._gui_input(press)
			assert(not is_equal_approx(start,lobby.preview.angle))
		await click(lobby,"Geri")
		assert(lobby.preview==null)
	await click(lobby,"PvE")
	await click(lobby,"Macera")
	await click(lobby,"1-3")
	assert(lobby.message_time>0 and lobby.pages.back()=="Macera")
	await click(lobby,"1-2")
	assert(lobby.pages.back()=="Kül Köprüsü")
	await click(lobby,"Geri")
	await click(lobby,"1-1")
	assert(lobby.pages.back()=="Kırık Kapı")
	for i in 3:
		await click(lobby,"Geri")
	await click(lobby,"Sefer")
	await click(lobby,"Harita")
	assert(lobby.pages==["Macera"])
	await click(lobby,"1-2")
	await click(lobby,"1-1")
	assert(lobby.pages.size()==2)
	await click(lobby,"Geri")
	await click(lobby,"Geri")
	await click(lobby,"Sefer")
	await click(lobby,"Başlat")
	assert(current_scene.name=="KirikKapi")
	current_scene.return_button.pressed.emit()
	await scene_changed
	assert(current_scene.name=="Kamp")
	lobby=current_scene
	lobby.bridge_save=lobby.Progress.new(file)
	lobby.bridge_save.award(true,true,.6,lobby.Progress.GATE)
	await process_frame
	await click(lobby,"Sefer")
	assert(lobby.pages.back()=="Kül Köprüsü")
	await click(lobby,"1-1")
	await click(lobby,"1-2")
	await click(lobby,"Başlat")
	assert(current_scene.name=="KulKoprusu" and current_scene.foes.size()==2)
	current_scene.finish(false)
	current_scene.finish_time=1.
	assert(current_scene.overlay.tap(current_scene.overlay.size*.5+Vector2(-131,173)))
	await scene_changed
	assert(current_scene.name=="KulKoprusu" and current_scene.wave==0 and current_scene.hp==500)
	current_scene.return_button.pressed.emit()
	await scene_changed
	assert(current_scene.name=="Kamp")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("PASS camp rotation, character, menu shortcuts, preview, modes, map, 1-1, 1-2, defeat, retry and return")
	quit()
