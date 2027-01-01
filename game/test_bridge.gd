extends SceneTree
## Targeted combat and save checks use a disposable profile.
const Progress=preload("res://bridge/progress.gd")
const Foe=preload("res://bridge/foe.gd")
const Deck=preload("res://bridge/deck.gd")

func _init():
	preload("res://gear.gd").profile_path=""
	run.call_deferred()

func run():
	var file:="user://trial_%d.cfg"%Time.get_ticks_usec()
	var save:=Progress.new(file)
	var first:=save.award(true,false,.60)
	assert(first.first and first.gold==60 and first.armor==0)
	assert(save.stars()==2)
	save=Progress.new(file)
	var second:=save.award(false,true,.1)
	assert(second.tickets==1 and second.armor==1 and second.gold==20)
	save=Progress.new(file)
	assert(save.stars()==3 and save.value("gold")==80 and save.value("iron")==4)
	assert(save.award(true,true,.2).tickets==0)
	assert(save.value("armor")==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	var scene=load("res://bridge/bridge.tscn").instantiate()
	scene.progress=Progress.new(file)
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.effects_enabled=false
	assert(scene.foes.size()==2)
	var unit=scene.foes[0]
	var other=scene.foes[1]
	check_presentation(scene,unit)
	for post in Deck.POSTS:
		assert(not Deck.clear_path(post+Vector3.BACK*2.,post+Vector3.FORWARD*2.))
		assert(Deck.on_deck(post+Vector3.RIGHT*.5).distance_to(post)>1.1)
	unit.position=Deck.POSTS[0]+Vector3.FORWARD*2.
	scene.body.position=Deck.POSTS[0]+Vector3.BACK*2.
	unit.wait=0.
	unit.tick(scene,.016,true)
	assert(unit.mode==Foe.Mode.SEEK)
	scene.body.position=Vector3(0,0,4.)
	unit.position=Vector3(-.5,0,2.4)
	other.position=Vector3(.5,0,2.4)
	var event:=InputEventScreenTouch.new()
	event.index=2
	event.position=scene.overlay.skill_pos(1)
	event.pressed=true
	scene._input(event)
	assert(not scene.fingers.has(event.index) and scene.action==5)
	event.pressed=false
	scene._input(event)
	assert(scene.routed_touches.is_empty())
	for step in 42: scene._physics_process(1./60.)
	assert(scene.multi and unit.hp==27 and other.hp==27)
	scene.cast(1)
	assert(scene.action==-1)
	unit.take_damage(15)
	assert(scene.finisher_target()==unit)
	scene.cast(3)
	for step in 36: scene._physics_process(1./60.)
	assert(unit.hp==0 and scene.foes.size()==1)
	scene.roll()
	scene.hurt(35,other)
	assert(scene.hp==500)
	scene._physics_process(.3)
	scene.hurt(35,other)
	assert(scene.hp==465)
	var pug:=Foe.new()
	scene.add_child(pug)
	pug.position=Vector3(0,0,-6)
	pug.setup("P",0)
	pug.warn(Vector3(0,0,-7.))
	pug.impact(scene)
	for i in 24:
		if pug.mode==Foe.Mode.RUSH:pug.rush(scene,1./60.)
	assert(pug.mode==Foe.Mode.STUN and pug.timer==2.)
	scene.hurt(600,other)
	scene._physics_process(.01)
	assert(scene.phase==scene.Phase.LOST and not FileAccess.file_exists(file))
	print("PASS cover, touch, cooldown, multihit, finisher, dodge, stagger, defeat, persistent goals and rewards")
	quit()

func check_presentation(scene,unit):
	# Four coincident nameplates must remain legible near both viewport edges.
	for y in [92.,340.,650.]:
		var reserved:Array[Rect2]=[]
		for i in 4:
			scene.overlay.bar_slot(Vector2(640,y),reserved)
			assert(reserved[-1].position.y>=84. and reserved[-1].end.y<=scene.overlay.size.y)
			for j in i: assert(not reserved[-1].intersects(reserved[j]))
	var colors:=[]
	for i in 4:
		scene.deck.light_span(-Deck.SPAN*i)
		assert(scene.deck.firelight.size()==4)
		assert(not scene.deck.air.fog_light_color in colors)
		colors.append(scene.deck.air.fog_light_color)
	# Keep the hero in front and the attacker directly behind the left pillar.
	var pos:Vector3=unit.position
	var cam:Vector3=scene.camera.position*Vector3(1,0,1)
	unit.position=Deck.POSTS[0]+cam.direction_to(Deck.POSTS[0])*1.8
	unit.mode=Foe.Mode.WARN
	scene.update_camera()
	var mat=scene.deck.statues[0].material_override
	assert(mat.get_shader_parameter("fade")>.8)
	unit.mode=Foe.Mode.SEEK
	scene.update_camera()
	assert(is_zero_approx(mat.get_shader_parameter("fade")))
	unit.position=pos
	print("PASS nameplate layout, four lighting palettes and attack visibility")
