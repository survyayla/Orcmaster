extends "res://combat.gd"
const Deck = preload("deck.gd")
const Foe = preload("foe.gd")
const WAVES := ["II","PII","PPI","III","PPII","PIII","PPPI","KIPI"]
const PLACES := ["Kül Eşiği","Zincir Geçidi","İkiz Ocaklar","Son Nöbet"]
var deck:=Deck.new()
var section:=0
var rest:=0.
var next_attack:=0.
var next_gate:=0.
var focus_time:=0.
var focus_angle:=0.
var sparks_node:CPUParticles3D

func build_scenery():
	add_child(deck)

func _ready():
	expedition=false
	body.position=Vector3(0,0,4.6)
	desired_distance=5.9
	follow_distance=5.9
	pitch=22.
	super._ready()
	for part in hero.get_children():
		if part.get_script()==preload("res://mantle.gd"):
			Deck.brocade(part.silk)
			part.silk.set_shader_parameter("embroidered",true)
	status.hide()
	return_button.z_index=1
	for node in get_children():
		if node is CPUParticles3D: sparks_node=node
	spawn_wave()

func is_bridge()->bool:
	return true

func clear_path(a:Vector3,b:Vector3)->bool:
	return Deck.clear_path(a,b)

func hit_radius(enemy)->float:
	return enemy.radius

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

func deal(enemy,amount:int,stun:=0.):
	if enemy.hp<=0:return
	var hit:=mini(amount,enemy.hp)
	enemy.take_damage(hit,stun)
	var p:Vector3=enemy.position+Vector3.UP*enemy.height*.62
	burst(p,Color("ffd799"),.62)
	overlay.number(str(hit),p,Color("fff0ad") if action>=4 else Color.WHITE)
	if enemy.hp==0: total_kills+=1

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
		var old:int=unit.mode
		unit.tick(self,dt,preparing<2 and next_attack<=0)
		if old!=unit.mode and unit.mode==Foe.Mode.WARN:
			preparing+=1
			next_attack=.44
		if unit.mode==Foe.Mode.SEEK:
			var push:=Vector3.ZERO
			for other in foes:
				if other==unit or other.hp==0: continue
				var diff:Vector3=unit.position-other.position
				push+=diff.normalized()*maxf(0.,unit.radius+other.radius+.22-diff.length())
			var gap:Vector3=unit.position-body.position
			push+=gap.normalized()*maxf(0.,unit.radius+.49-gap.length())
			unit.position=limit_point(unit.position+push*minf(1.,dt*10.),unit.radius)
	for i in range(foes.size()-1,-1,-1):
		if foes[i].hp==0: foes.remove_at(i)
	if foes.is_empty() and wave==WAVES.size()-1: finish(true)
	elif hp<=0: finish(false)
	elif foes.is_empty(): clear_wave()
