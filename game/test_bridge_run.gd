extends SceneTree
## Play the entire level with the normal stick, dodge, skills and attacks.
## Run with -- 30, -- 60 or -- 120 to select the simulation frequency.
var game
var last_wave=-1
var last_phase=-1
var visited:=0
var delta=1./60.
var damage=0
func _init():
	preload("res://gear.gd").profile_path=""
	run.call_deferred()

func run():
	var args=OS.get_cmdline_user_args()
	if args.size():delta=1./float(args[0])
	game=load("res://bridge/bridge.tscn").instantiate()
	game.progress=load("res://bridge/progress.gd").new("user://bot_%d.cfg"%Time.get_ticks_usec())
	game.effects_enabled=false
	root.add_child(game)
	game.set_physics_process(false)
	game.overlay.set_process(false)
	var original_hp=game.hp
	var file:String=game.progress.path
	for step in int(240./delta):
		if game.wave!=last_wave or game.phase!=last_phase:
			print("time %.2f wave %d phase %d hero %s health %d kills %d"%[step*delta,game.wave+1,game.phase,game.body.position,game.hp,game.total_kills])
			visited|=1<<game.wave
			last_wave=game.wave
			last_phase=game.phase
		if game.ended():break
		pilot()
		game._physics_process(delta)
		if game.hp<original_hp:damage+=original_hp-game.hp
		original_hp=game.hp
		if step%300==0:await process_frame
	print("END ",game.phase," damage received ",damage," remaining ",game.hp," multi ",game.multi," kills ",game.total_kills)
	for e in game.foes:
		print(e.label," at ",e.position," hp ",e.hp," mode ",e.mode)
	var won=game.phase==game.Phase.WON and visited==255 and game.total_kills==27
	if won:
		var save=game.Progress.new(file)
		assert(save.value("wins")==1 and save.value("gold")==60 and save.value("iron")==3)
		game.finish(true)
		assert(game.Progress.new(file).value("wins")==1)
		print("PASS eight waves, three gates, 27 kills, single reward")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	quit(0 if won else 1)

func pilot():
	game.stick=Vector2.ZERO
	if game.phase==game.Phase.CROSS:
		var x=game.body.position.x
		var z=-16.*game.section
		var goal=Vector3(0,0,z-9.)
		if game.body.position.z>z+4 and absf(x)>1:
			goal=Vector3(0,0,z+3.8)
		move_to(goal)
		return
	if game.phase!=game.Phase.BATTLE:return
	var hero=game.body.position
	var best=999.
	var next
	for e in game.foes:
		var score=hero.distance_to(e.position)
		if not game.Deck.clear_path(hero,e.position):score+=6.
		if e.leader and game.foes.size()>1:score+=12.
		if not e.ranged and game.foes.size()>2:score+=1.
		if score<best:best=score;next=e
	if not next:return
	best=hero.distance_to(next.position)
	for risk in game.foes:
		if risk.mode!=game.Foe.Mode.WARN or game.cooldown>0. or risk.timer>.21:continue
		if risk.ranged and hero.distance_to(risk.target)>1.25:continue
		if not risk.ranged and not risk.smash and (hero-risk.position).cross(risk.heading).length()>1.2:continue
		var dodge=hero.direction_to(next.position) if risk.ranged else risk.heading.rotated(Vector3.UP,PI*.5)
		game.stick=Vector2(dodge.x,dodge.z).rotated(game.yaw)
		game.roll()
		if game.rolling:return
	move_to(next.position)
	if game.busy>0.:return
	if game.finisher_target() and game.skill_wait[3]<=0.: game.cast(3)
	elif best<2.45:
		if game.skill_wait[1]<=0.:game.cast(1)
		else:game.strike()
	elif best>4. and best<=6.5 and game.skill_wait[2]<=0.:game.cast(2)
	elif best>=3. and best<4.6 and game.skill_wait[0]<=0.:game.cast(0)

func move_to(goal):
	var here=game.body.position
	var dir=here.direction_to(goal)
	if not game.Deck.clear_path(here,goal,.33):
		var d=9999.
		var way=goal
		for post in game.Deck.POSTS:
			if here.distance_to(post)>10.:continue
			for i in 16:
				var p=post+Vector3.RIGHT.rotated(Vector3.UP,i*PI/8.)*1.8
				if p.distance_to(here)<.27:continue
				if not game.Deck.clear_path(here,p,.31): continue
				var dist=here.distance_to(p)+p.distance_to(goal)
				if not game.Deck.clear_path(p,goal,.32):dist+=6.
				if dist<d:d=dist;way=p
		dir=here.direction_to(way)
	game.stick=Vector2(dir.x,dir.z).rotated(game.yaw)
