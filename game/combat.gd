extends "res://arena.gd"
## Both campaigns share the same input, casts, cooldowns, FX and results.
const Progress = preload("res://bridge/progress.gd")
const Overlay = preload("res://bridge/overlay.gd")
const SKILLS := ["Yarma","Geniş Kesik","Delici Hamle","Son Kesik"]
var recovery:Array
const DAMAGE := [30,33,45]
const STRIKE_AT := [.38,.39,.40]
const CAST_TIME := [.50,.65,.58,.55]
const TRAVEL := [4.,0.,6.,0.]
enum Phase { BATTLE, BREATHER, CROSS, WON, LOST }

var overlay:Overlay
var progress:=Progress.new()
var wave:=0
var hp:=500
var max_hp:=500
var multi:=false
var elapsed:=0.
var phase:=Phase.BATTLE
var foes:Array=[]
var skill_wait: Array[float]=[0.,0.,0.,0.]
var skill_hits: Array=[]
var kill_target
var last_source:=""
var prize:={}
var total_kills:=0
var hero_flash:=0.
var finish_time:=0.
var effects_enabled:=true
var skill_fx:Node3D
var routed_touches:={}

func _ready():
	super._ready()
	recovery=attributes.recovery
	max_hp=attributes.hp
	hp=max_hp
	if not expedition and not is_bridge(): return
	player.add_animation_library("bridge",preload("res://bridge/abilities.res"))
	status.hide()
	return_button.z_index=1
	overlay=Overlay.new()
	hud.add_child(overlay)
	overlay.setup(self)

func is_bridge()->bool:
	return false

func stage_name()->String:
	return "1-2    Kül Köprüsü" if is_bridge() else "1-1    Kırık Kapı"

func ended()->bool:
	return phase==Phase.WON or phase==Phase.LOST

func next_level():
	if not is_bridge() and phase==Phase.WON:
		get_tree().change_scene_to_file("res://bridge/bridge.tscn")

func focus_threat():
	face(run.aim(direction()))
	yaw=hero.rotation.y-PI

func clear_path(a:Vector3,b:Vector3)->bool:
	return not run.obstructed(a,b)

func hit_radius(enemy)->float:
	return .42*enemy.size_factor

func deal(enemy,amount:int,stun:=0.):
	if enemy.hp<=0: return
	var hit:=mini(amount,enemy.hp)
	enemy.hurt(hit,enemy.position-body.position)
	if not enemy.hp:
		run.total+=1
	elif stun>0. and not enemy.leader:
		enemy.recover(stun)
	var point:Vector3=enemy.position+Vector3.UP*enemy.size_factor
	run.burst(point,false)
	run.hits.back().damage=hit

func limit_point(point:Vector3,margin:=.37)->Vector3:
	return run.confine(point,body.position) if run else super.limit_point(point,margin)

func retry():
	if ended() and finish_time>.35:
		run.attempt_again()

func reset_skills():
	if is_instance_valid(skill_fx): skill_fx.queue_free()
	phase=Phase.BATTLE
	finish_time=0.
	skill_wait.fill(0.)
	skill_hits.clear()
	kill_target=null
	routed_touches.clear()
	overlay.message=""
	prize={}
	return_button.show()
	camera.fov=58.
	if run.wave==0: multi=false

func _physics_process(dt):
	if run and run.ended and not ended(): return
	if not is_bridge() and ended():
		finish_time+=dt
		player.advance(dt)
		return
	for i in skill_wait.size(): skill_wait[i]=maxf(0.,skill_wait[i]-dt)
	super._physics_process(dt)
	if not run: return
	if run.ended and run.health>0:
		phase=Phase.WON
		total_kills=run.total
		wave=run.wave
		elapsed=run.time
		hp=run.health
		prize=progress.award(multi,hp*2>=max_hp,randf(),Progress.GATE)
		return_button.hide()
		player.play("Sword_Idle",.21)
		if is_instance_valid(skill_fx): skill_fx.queue_free()
		camera.fov=58.

func _input(e):
	if not is_bridge() and (not run or (run.ended and not ended())):
		super._input(e)
		return
	if e.is_action_pressed("ui_cancel"):
		return_to_camp()
		return
	if e is InputEventScreenTouch:
		if not ended() and e.pressed and e.double_tap and not return_button.get_rect().has_point(e.position) and e.position.y<get_viewport().get_visible_rect().size.y*.45:
			focus_threat()
			return
		if e.pressed and overlay.tap(e.position):
			if not ended(): routed_touches[e.index]=true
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

func target_in_range(reach:float,axis:Vector3,min_dot:float,finisher:=false):
	var result
	for enemy in foes:
		if enemy.hp==0 or (finisher and (enemy.leader or enemy.hp*5>enemy.maximum)): continue
		var diff:Vector3=enemy.position-body.position
		if diff.length()>reach or axis.dot(diff.normalized())<min_dot: continue
		if not clear_path(body.position,enemy.position): continue
		result=enemy
		reach=diff.length()
	return result

func finisher_target():
	return target_in_range(2.,Vector3.ZERO,-1.,true)

func assist(reach:=2.55):
	var input:=direction()
	var axis:Vector3=input.normalized() if input.length()>.1 else hero.basis.z
	var enemy=target_in_range(reach,axis,.819 if input.length()>.1 else .35)
	face(enemy.position-body.position if enemy else axis)

func strike():
	if ended() or action>=4: return
	var free:=busy<=0.
	super.strike()
	if free and is_bridge(): assist()

func roll():
	if ended() or action>=4: return
	super.roll()

func cast(index:int):
	if (run and run.ended) or ended() or busy>0 or skill_wait[index]>0: return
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
	if index!=3: skill_wait[index]=recovery[index]
	player.play("bridge/Sword_Dash" if TRAVEL[index]>0 else "bridge/Sword_Attack",.052)
	if effects_enabled:
		skill_fx=preload("res://bridge/ability_fx.gd").new()
		add_child(skill_fx)
		skill_fx.setup(index,body.position,hero.rotation.y)
		skill_fx.sample(0.,body.position)
	overlay.notice(SKILLS[index],.54)

func sweep(reach:float,cosine:float,damage:int):
	for enemy in foes:
		var diff:Vector3=enemy.position-body.position
		if diff.length()>reach or hero.basis.z.dot(diff.normalized())<cosine: continue
		if enemy.hp>0 and clear_path(body.position,enemy.position):
			deal(enemy,scaled_damage(damage))
			if action>=4: skill_hits.append(enemy)

func advance_action(dt:float):
	var f:=1.-busy/duration
	var next:=minf(1.,f+dt/duration)
	if action<4:
		if is_bridge() and action>=0 and action<3 and f<STRIKE_AT[action] and next>=STRIKE_AT[action]:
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
			if enemy.position.distance_to(nearest)<=.63+hit_radius(enemy) and clear_path(nearest,enemy.position):
				skill_hits.append(enemy)
				deal(enemy,scaled_damage(48 if slot==0 else 42),1.5 if slot==2 else 0.)
		if travel_step>0 and int(f*14.)!=int(next*14.):
			burst(start+Vector3.UP*.28,Color("8fefff"),.48)
	elif f<.43 and next>=.43:
		if slot==1:
			sweep(2.5,cos(deg_to_rad(75)),63)
			burst(body.position+hero.basis.z*1.8,Color("ffc961"),1.)
		elif is_instance_valid(kill_target) and kill_target.hp>0 and kill_target.position.distance_to(body.position)<=2. and clear_path(body.position,kill_target.position):
			deal(kill_target,kill_target.hp)
			skill_wait[3]=recovery[3]
	if skill_hits.size()>=2 and not multi:
		multi=true
		overlay.notice("İki hedef, tek hamle!",1.6)
	if is_instance_valid(skill_fx):
		var aim:Vector3=kill_target.position if slot==3 and is_instance_valid(kill_target) else body.position
		skill_fx.sample(next,aim)
		camera.fov=(55. if is_bridge() else 58.)+(4. if TRAVEL[slot]>0. else -2.5)*sin(next*PI)
		if next>=.99999:
			skill_fx.queue_free()
			camera.fov=(55. if is_bridge() else 58.)
	player.advance((next-f)*player.current_animation_length*.96)
	busy=maxf(0.,busy-dt)
	if busy==0.: action=-1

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
	mat.shader=preload("res://bridge/spark.gdshader")
	mat.set_shader_parameter("tint",tint)
	quad.material=mat
	fx.mesh=quad
	fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fx)
	fx.position=pos
	fx.finished.connect(fx.queue_free)
	fx.emitting=true
