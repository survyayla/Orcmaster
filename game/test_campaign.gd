extends "res://test_bridge_run.gd"
## Optional PNG captures: godot --fixed-fps 30 -s test_campaign.gd -- /tmp
const Progress=preload("res://bridge/progress.gd")
const Driver=preload("res://route_driver.gd")
var file:="user://campaign_%d.cfg"%Time.get_ticks_usec()
var output:=""

func snapshot(tag:String):
	if output.is_empty():return
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var path:=output.path_join(tag+".png")
	var error:=root.get_texture().get_image().save_png(path)
	assert(error==OK)
	print(path)

func check_skills():
	var a=game.foes[0]
	var b=game.foes[1]
	a.position=game.body.position+Vector3(-.65,0,-1.8)
	b.position=game.body.position+Vector3(.65,0,-1.8)
	var touch:=InputEventScreenTouch.new()
	touch.position=game.overlay.skill_pos(1)
	touch.pressed=true
	game._input(touch)
	touch.pressed=false
	game._input(touch)
	for j in 19: game._physics_process(delta)
	assert(game.multi and a.hp==45 and b.hp==45)
	await snapshot("gate_skills")
	for j in 24: game._physics_process(delta)
	game.cast(1)
	assert(game.busy==0. and game.skill_wait[1]>0.)
	a.hp=20
	assert(game.finisher_target()==a)
	game.cast(3)
	for j in 36:game._physics_process(delta)
	assert(a.hp==0 and game.skill_wait[3]>0.)
	for slot in [0,2]:
		game.cast(slot)
		for j in 40:game._physics_process(delta)
		assert(game.skill_wait[slot]>0.)
	print("PASS four gate skills, touch, multihit, cooldown and finisher")

func run():
	var args:=OS.get_cmdline_user_args()
	if args.size():output=args[0]
	root.msaa_3d=Viewport.MSAA_DISABLED
	change_scene_to_file("res://lobby.tscn")
	await scene_changed
	var lobby=current_scene
	lobby.bridge_save=Progress.new(file)
	lobby.act("PvE")
	lobby.act("Macera")
	await snapshot("campaign")
	lobby.act("1-2")
	await snapshot("bridge_prep")
	lobby.act("1-1")
	await snapshot("gate_prep")
	lobby.act("Başlat")
	await scene_changed
	game=current_scene
	game.set_physics_process(false)
	game.progress=Progress.new(file)
	await check_skills()
	reload_current_scene()
	await scene_changed
	game=current_scene
	game.set_physics_process(false)
	game.progress=Progress.new(file)
	game.effects_enabled=false
	for step in 18000:
		if game.run.ended:break
		Driver.step(game)
	assert(game.phase==game.Phase.WON and game.total_kills==26 and game.prize.gold==40 and game.prize.iron==2)
	for i in 90:game._physics_process(delta)
	assert(Progress.new(file).value("wins",Progress.GATE)==1)
	await snapshot("gate_win")
	var next=game.overlay.action_rect(2,3).get_center()
	game.overlay.tap(next)
	await scene_changed
	game=current_scene
	assert(game.name=="KulKoprusu")
	game.set_physics_process(false)
	game.progress=Progress.new(file)
	game.effects_enabled=false
	for step in 14400:
		if game.ended():break
		pilot()
		game._physics_process(delta)
	assert(game.phase==game.Phase.WON and game.total_kills==27 and game.prize.gold==60)
	for i in 90:game._physics_process(delta)
	await snapshot("bridge_win")
	var save:=Progress.new(file)
	assert(save.value("gold")==100 and save.value("iron")==5)
	assert(save.value("wins",Progress.GATE)==1 and save.value("wins")==1)
	assert(save.value("goals")==game.prize.goals and save.stars(Progress.GATE)==2)
	var old_flags:=save.value("goals")
	var repeat:=save.award(true,true,.1,Progress.GATE)
	assert(not repeat.first and repeat.sword==1 and repeat.armor==0 and repeat.gold==20 and repeat.tickets==1)
	assert(save.value("goals")==old_flags and save.award(true,true,.8,Progress.GATE).tickets==0)
	var armor:=save.award(true,true,.1)
	assert(armor.armor==1 and armor.sword==0 and armor.gold==20)
	assert(save.claim_chest() and not save.claim_chest())
	assert(save.value("gold")==200 and save.value("iron")==10)
	assert(Progress.new(file).value("tickets")==2 and Progress.new(file).stars()==3)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("PASS 1-1 victory → 1-2 victory, 53 kills, shared wallet, separate stars, chest and replay")
	quit()
