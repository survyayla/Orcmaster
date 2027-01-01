extends "res://arena.gd"
const Deck = preload("deck.gd")
const Foe = preload("foe.gd")
const Progress = preload("progress.gd")
const Overlay = preload("overlay.gd")
const WAVES := ["II","PII","PPI","III","PPII","PIII","PPPI","KIPI"]
const PLACES := ["Kül Eşiği","Zincir Geçidi","İkiz Ocaklar","Son Nöbet"]
const SKILLS := ["Yarma","Geniş Kesik","Delici Hamle","Son Kesik"]
const RECOVERY := [6.,8.,12.,8.]
const DAMAGE := [30,33,45]
const STRIKE_AT := [.38,.39,.40]
const CAST_TIME := [.50,.65,.58,.55]
const TRAVEL := [4.,0.,6.,0.]
enum Phase { BATTLE, BREATHER, CROSS, WON, LOST }
var deck:=Deck.new()
var overlay:=Overlay.new()
var progress:=Progress.new()
var foes: Array[Foe]=[]
var phase:=Phase.BATTLE
var wave:=0
var section:=0
var hp:=500
var max_hp:=500
var multi:=false
var elapsed:=0.
var rest:=0.
var next_attack:=0.
var next_gate:=0.
var skill_wait: Array[float]=[0.,0.,0.,0.]
var skill_hits: Array[Foe]=[]
var kill_target:Foe
var last_source:=""
var prize:={}
var total_kills:=0
var hero_flash:=0.
var finish_time:=0.
var effects_enabled:=true
var skill_fx:Node3D
var routed_touches:={}
var focus_time:=0.
var focus_angle:=0.
var sparks_node:CPUParticles3D

func build_scenery():
	add_child(deck)

func _ready():
	body.position=Vector3(0,0,4.6)
	desired_distance=5.9
	follow_distance=5.9
	pitch=22.
	super._ready()
	for part in hero.get_children():
		if part.get_script()==preload("res://mantle.gd"):
			Deck.brocade(part.silk)
			part.silk.set_shader_parameter("embroidered",true)
	player.add_animation_library("bridge",preload("abilities.res"))
	status.hide()
	return_button.z_index=1
	for node in get_children():
		if node is CPUParticles3D: sparks_node=node
	hud.add_child(overlay)
	overlay.setup(self)
	spawn_wave()

func ended() -> bool:
	return phase==Phase.WON or phase==Phase.LOST

func spawn_wave():
	phase=Phase.BATTLE
	next_attack=.85
	var center:=Vector3.FORWARD*section*Deck.SPAN
	var sign_z:=1. if body.position.z>=center.z else -1.
	var positions:=[Vector3(-1.18,0,-1.8),Vector3(1.18,0,-2.35)]
	if WAVES[wave].length()>=3:
		positions=[Vector3(0,0,-.5),Vector3(-3.5,0,-4.6),Vector3(3.4,0,-4.8),Vector3(.55,0,-6.5)]
	if wave==4 or wave==6:
		positions=[Vector3(-1.25,0,-2.7),Vector3(1.25,0,-2.7),Vector3(-3.6,0,-5.75),Vector3(3.6,0,-5.75)]
	for i in WAVES[wave].length():
		var unit:=Foe.new()
		var offset:Vector3=positions[i]
		offset.z*=sign_z
		unit.position=Deck.on_deck(center+offset,.72)
		add_child(unit)
		unit.setup(WAVES[wave][i],1.1+i*.48)
		unit.model.rotation.y=unit.position.direction_to(body.position).signed_angle_to(Vector3.BACK,Vector3.DOWN)
		foes.append(unit)
		if wave>0:
			burst(unit.position,Color("e6793c"),1.)
	overlay.notice(["Sütunları siper al","Hücumdan yana kaç","Akıncıları duvara çek","Atıcıları dağıt","İki hedefi tek hamlede vur","Köz parladığında kaç","Hücum hattından çık","Köprü Beyi’ni devir"][wave],2.)

func limit_point(point: Vector3, margin:=.37) -> Vector3:
	var p:=Deck.on_deck(point,margin)
	var center:float=-section*Deck.SPAN
	var front:=center-8.+margin
	if phase==Phase.CROSS and next_gate<=0.:
		front-=3.
	p.z=clampf(p.z,front,center+8.-margin)
	# No clipping into the masonry at the ends of the draw gates.
	if absf(p.z-center)>6.9:
		p.x=clampf(p.x,-3.85,3.85)
	return p

func orbit(delta:Vector2):
	focus_time=0.
	super.orbit(delta)

func focus_threat():
	var nearest:Vector3=body.position+hero.basis.z
	if phase==Phase.CROSS:
		nearest=Vector3(0,0,-section*Deck.SPAN-9.)
	else:
		var dist:=INF
		for enemy in foes:
			var d:=body.position.distance_to(enemy.position)
			if not Deck.clear_path(body.position,enemy.position): d+=8.
			if d<dist:
				dist=d
				nearest=enemy.position
	var axis:=body.position-nearest
	focus_angle=atan2(axis.x,axis.z)
	focus_time=.35

func update_camera(dt:=1./60.):
	if focus_time>0.:
		yaw=lerp_angle(yaw,focus_angle,minf(1.,dt/focus_time))
		focus_time=maxf(0.,focus_time-dt)
	var target:=body.position+Vector3.UP*1.04
	var offset:=Vector3.BACK.rotated(Vector3.RIGHT,-deg_to_rad(pitch)).rotated(Vector3.UP,yaw)
	var distance:=desired_distance
	for sign_z in [-1.,1.]:
		if offset.z*sign_z<=.001: continue
		var end:float=9.25 if sign_z>0 else -56.95
		if sign_z<0 and section<3 and phase!=Phase.CROSS: end=-section*Deck.SPAN-7.65
		distance=minf(distance,maxf(1.25,(end-body.position.z)/offset.z))
	follow_distance=minf(distance,move_toward(follow_distance,distance,dt*18.))
	camera.position=target+offset*follow_distance
	camera.look_at(target)
	deck.light_span(body.position.z)
	# Keep the Warrior readable when a guardian is between the lens and the player.
	var flat:=camera.position*Vector3(1,0,1)
	for i in deck.statues.size():
		var p:Vector3=Deck.POSTS[i]
		var nearest:=Geometry3D.get_closest_point_to_segment(p,body.position,flat)
		var fade:=1.-smoothstep(.84,1.32,p.distance_to(nearest))
		if body.position.distance_to(nearest)<=.01: fade=0.
		# Only dissolve foreground cover for an actual attack animation.
		# The stone continues to block movement, line of sight and projectiles.
		for enemy in foes:
			if enemy.mode!=Foe.Mode.WARN and enemy.mode!=Foe.Mode.RUSH: continue
			var sight:=Geometry3D.get_closest_point_to_segment(p,enemy.position,flat)
			if enemy.position.distance_to(sight)>.01 and not camera.is_position_behind(enemy.position):
				fade=maxf(fade,.89*(1.-smoothstep(.64,1.27,p.distance_to(sight))))
		deck.statues[i].material_override.set_shader_parameter("fade",fade)

func _input(e):
	if e.is_action_pressed("ui_cancel"):
		return_to_camp()
		return
	if e is InputEventScreenTouch:
		if e.pressed and e.double_tap and not return_button.get_rect().has_point(e.position) and e.position.y<get_viewport().get_visible_rect().size.y*.45:
			focus_threat()
			return
		if e.pressed and overlay.tap(e.position):
			routed_touches[e.index]=true
			return
		if not e.pressed and routed_touches.has(e.index):
			routed_touches.erase(e.index)
			return
	if e is InputEventScreenDrag and routed_touches.has(e.index): return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed and e.device!=InputEvent.DEVICE_ID_EMULATION:
		if overlay.tap(e.position): return
		for i in [1,2]:
			if pads[i].get_rect().has_point(e.position):
				if i==1: strike()
				else: roll()
				return
	if e is InputEventKey and e.pressed and not e.echo:
		if ended():
			if e.keycode==KEY_R: retry()
			return
		if e.keycode==KEY_Q: focus_threat()
		var index:=[KEY_1,KEY_2,KEY_3,KEY_F].find(e.keycode)
		if index>=0: cast(index)
	if not ended(): super._input(e)

func target_in_range(reach:float,axis:Vector3,min_dot:float,finisher:=false) -> Foe:
	var result:Foe
	for enemy in foes:
		if enemy.hp==0 or (finisher and (enemy.leader or enemy.hp*5>enemy.maximum)): continue
		var diff:=enemy.position-body.position
		if diff.length()>reach or axis.dot(diff.normalized())<min_dot: continue
		if not Deck.clear_path(body.position,enemy.position): continue
		result=enemy
		reach=diff.length()
	return result

func finisher_target() -> Foe:
	return target_in_range(2.,Vector3.ZERO,-1.,true)

func assist(reach:=2.55):
	var input:=direction()
	var axis:Vector3=input.normalized() if input.length()>.1 else hero.basis.z
	var enemy:=target_in_range(reach,axis,.819 if input.length()>.1 else .35)
	face(enemy.position-body.position if enemy else axis)

func strike():
	if ended() or action>=4: return
	var free:=busy<=0.
	super.strike()
	if free: assist()

func roll():
	if ended() or action>=4: return
	super.roll()

func cast(index:int):
	if ended() or busy>0 or skill_wait[index]>0: return
	if index==3:
		kill_target=finisher_target()
		if not kill_target: return
		face(kill_target.position-body.position)
	else:
		assist(maxf(2.5,TRAVEL[index]))
	action=index+4
	chain=0
	queued=false
	duration=CAST_TIME[index]
	busy=duration
	skill_hits.clear()
	if index!=3: skill_wait[index]=RECOVERY[index]
	player.play("bridge/Sword_Dash" if TRAVEL[index]>0 else "bridge/Sword_Attack",.052)
	if effects_enabled:
		skill_fx=preload("ability_fx.gd").new()
		add_child(skill_fx)
		skill_fx.setup(index,body.position,hero.rotation.y)
		skill_fx.sample(0.,body.position)
	overlay.notice(SKILLS[index],.54)

func deal(enemy:Foe,amount:int,stun:=0.):
	if enemy.hp<=0:return
	var hit:=mini(amount,enemy.hp)
	enemy.take_damage(hit,stun)
	var p:=enemy.position+Vector3.UP*enemy.height*.62
	burst(p,Color("ffd799"),.62)
	overlay.number(str(hit),p,Color("fff0ad") if action>=4 else Color.WHITE)
	if enemy.hp==0: total_kills+=1

func sweep(reach:float,cosine:float,damage:int):
	for enemy in foes:
		var diff:=enemy.position-body.position
		if diff.length()>reach or hero.basis.z.dot(diff.normalized())<cosine: continue
		if enemy.hp>0 and Deck.clear_path(body.position,enemy.position):
			deal(enemy,damage)
			if action>=4: skill_hits.append(enemy)

func advance_action(dt:float):
	var f:=1.-busy/duration
	var next:=minf(1.,f+dt/duration)
	if action<4:
		if action>=0 and action<3 and f<STRIKE_AT[action] and next>=STRIKE_AT[action]:
			sweep(2.42,.34,DAMAGE[action])
		super.advance_action(dt)
		return
	var slot:=action-4
	if TRAVEL[slot]>0.:
		var travel_step:float=TRAVEL[slot]*(smoothstep(.08,.75,next)-smoothstep(.08,.75,f))
		var start:=body.position
		var pieces:=maxi(1,ceili(travel_step/.14))
		for i in pieces:
			body.position=limit_point(body.position+hero.basis.z*travel_step/pieces)
		for enemy in foes:
			if enemy.hp==0 or enemy in skill_hits: continue
			var nearest:=start
			if not start.is_equal_approx(body.position):
				nearest=Geometry3D.get_closest_point_to_segment(enemy.position,start,body.position)
			if enemy.position.distance_to(nearest)<=.63+enemy.radius and Deck.clear_path(nearest,enemy.position):
				skill_hits.append(enemy)
				deal(enemy,48 if slot==0 else 42,1.5 if slot==2 else 0.)
		if travel_step>0 and int(f*14.)!=int(next*14.):
			burst(start+Vector3.UP*.28,Color("8fefff"),.48)
	elif f<.43 and next>=.43:
		if slot==1:
			sweep(2.5,cos(deg_to_rad(75)),63)
			burst(body.position+hero.basis.z*1.8,Color("ffc961"),1.)
		elif is_instance_valid(kill_target) and kill_target.hp>0 and kill_target.position.distance_to(body.position)<=2. and Deck.clear_path(body.position,kill_target.position):
			deal(kill_target,kill_target.hp)
			skill_wait[3]=RECOVERY[3]
	if skill_hits.size()>=2 and not multi:
		multi=true
		overlay.notice("İki hedef, tek hamle!",1.6)
	if is_instance_valid(skill_fx):
		var aim:Vector3=kill_target.position if slot==3 and is_instance_valid(kill_target) else body.position
		skill_fx.sample(next,aim)
		camera.fov=55.+(4. if TRAVEL[slot]>0. else -2.5)*sin(next*PI)
		if next>=.99999:
			skill_fx.queue_free()
			camera.fov=55.
	player.advance((next-f)*player.current_animation_length*.96)
	busy=maxf(0.,busy-dt)
	if busy==0.: action=-1

func hurt(amount:int,enemy:Foe):
	if ended() or hp<=0: return
	if rolling and duration-busy<=.25:
		overlay.notice("Sıyrıldın",.72)
		return
	hp=maxi(0,hp-amount)
	hero_flash=.24
	last_source=enemy.label+"   ·   "+str(amount)+" hasar"
	overlay.number("−"+str(amount),body.position+Vector3.UP*1.64,Color("ff7459"))

func ripple(p:Vector3,radius:float,tint:Color,angle:=0.,arc:=PI,height:=.045):
	if not effects_enabled:return
	var pulse:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2.ONE*radius*2.
	pulse.mesh=plane
	var mat:=ShaderMaterial.new()
	mat.shader=preload("sigil.gdshader")
	mat.set_shader_parameter("aperture",arc)
	mat.set_shader_parameter("tint",tint)
	pulse.material_override=mat
	pulse.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pulse.position=p+Vector3.UP*height
	pulse.rotation.y=angle
	add_child(pulse)
	var tween:=pulse.create_tween()
	tween.tween_method(func(f:float):mat.set_shader_parameter("progress",f),0.,1.,.35)
	tween.tween_callback(pulse.queue_free)

func burst(pos:Vector3,tint:Color,strength:float):
	if not effects_enabled: return
	var fx:=CPUParticles3D.new()
	fx.one_shot=true
	fx.amount=int(18*strength)
	fx.lifetime=.45
	fx.explosiveness=.96
	fx.direction=Vector3.UP
	fx.spread=82
	fx.gravity=Vector3.DOWN*10.
	fx.initial_velocity_min=1.6*strength
	fx.initial_velocity_max=5.2*strength
	fx.scale_amount_min=.42
	fx.scale_amount_max=1.2
	var quad:=QuadMesh.new()
	quad.size=Vector2(.074,.20)
	var mat:=ShaderMaterial.new()
	mat.shader=preload("spark.gdshader")
	mat.set_shader_parameter("tint",tint)
	quad.material=mat
	fx.mesh=quad
	fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fx)
	fx.position=pos
	fx.finished.connect(fx.queue_free)
	fx.emitting=true

func clear_wave():
	if wave==WAVES.size()-1:
		finish(true)
		return
	var heal:=mini(max_hp-hp,max_hp if wave%2 else 125)
	hp+=heal
	if heal>0:
		overlay.number("+"+str(heal),body.position+Vector3.UP*1.65,Color("91ffc6"))
		ripple(body.position,1.85,Color("55efc2"))
	if wave%2==1:
		phase=Phase.CROSS
		next_gate=1.1
		deck.lift(section)
		overlay.notice("Kapı açıldı   ·   Can yenilendi",1.1)
	else:
		phase=Phase.BREATHER
		rest=2.5
		overlay.notice("Dalga temizlendi",1.45)

func finish(win:bool):
	if ended():return
	phase=Phase.WON if win else Phase.LOST
	if is_instance_valid(skill_fx):skill_fx.queue_free()
	camera.fov=55.
	for pad in pads: pad.hide()
	return_button.hide()
	if win:
		prize=progress.award(multi,hp*2>=max_hp,randf())
		player.play("Sword_Idle",.21)
	else:
		player.play("bridge/Death01",.08)
	for enemy in foes:
		if enemy.spell: enemy.spell.hide()
		enemy.play("Idle")
	overlay.queue_redraw()

func retry():
	if ended() and finish_time>.35:
		get_tree().reload_current_scene()

func _physics_process(dt):
	if ended():
		finish_time+=dt
		player.advance(dt)
		return
	super._physics_process(dt)
	sparks_node.position=body.position
	elapsed+=dt
	hero_flash=maxf(0.,hero_flash-dt)
	for i in skill_wait.size(): skill_wait[i]=maxf(0.,skill_wait[i]-dt)
	if phase==Phase.CROSS:
		next_gate=maxf(0.,next_gate-dt)
		if body.position.z < -section*Deck.SPAN-8.55:
			section+=1
			wave+=1
			spawn_wave()
		return
	if phase==Phase.BREATHER:
		rest-=dt
		if rest<=0.:
			wave+=1
			spawn_wave()
		return
	next_attack=maxf(0.,next_attack-dt)
	var preparing:=0
	for unit in foes:
		if unit.mode==Foe.Mode.WARN: preparing+=1
	for unit in foes:
		if unit.hp==0: continue
		var old:=unit.mode
		unit.tick(self,dt,preparing<2 and next_attack<=0)
		if old!=unit.mode and unit.mode==Foe.Mode.WARN:
			preparing+=1
			next_attack=.44
		if unit.mode==Foe.Mode.SEEK:
			var push:=Vector3.ZERO
			for other in foes:
				if other==unit or other.hp==0: continue
				var diff:=unit.position-other.position
				push+=diff.normalized()*maxf(0.,unit.radius+other.radius+.22-diff.length())
			var gap:=unit.position-body.position
			push+=gap.normalized()*maxf(0.,unit.radius+.49-gap.length())
			unit.position=limit_point(unit.position+push*minf(1.,dt*10.),unit.radius)
	for i in range(foes.size()-1,-1,-1):
		if foes[i].hp==0: foes.remove_at(i)
	if foes.is_empty() and wave==WAVES.size()-1: finish(true)
	elif hp<=0: finish(false)
	elif foes.is_empty(): clear_wave()
