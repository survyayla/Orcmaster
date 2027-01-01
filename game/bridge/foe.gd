extends Node3D
## Imp and Puglin animations have already been retargeted to their own rests.
const Deck = preload("deck.gd")
const IMP = preload("Imp.scn")
const PUGLIN = preload("Puglin.scn")
enum Mode { SEEK, WARN, RUSH, REST, STUN, DEAD }
var mode := Mode.SEEK
var ranged := false
var leader := false
var maximum := 180
var hp := 180
var timer := 0.
var wait := 0.
var target := Vector3.ZERO
var heading := Vector3.FORWARD
var hit_player := false
var model: Node3D
var animator: AnimationPlayer
var launch:=Vector3.ZERO
var flying:=false
var flash := StandardMaterial3D.new()
var flash_time := 0.
var turn_side := 1.
var windup := 1.
var radius := .45
var label := "Akıncı"
var height := 1.84
var charge_count := 0
var smash := false
var spell: MeshInstance3D

func setup(type:String, delay:float):
	ranged=type=="I"
	leader=type=="K"
	label="Imp" if ranged else ("Köprü Beyi" if leader else "Puglin")
	maximum=90 if ranged else (460 if leader else 180)
	hp=maximum
	wait=delay
	radius=.35 if ranged else (.71 if leader else .5)
	turn_side=1. if position.x<0 else -1.
	model=(IMP if ranged else PUGLIN).instantiate()
	add_child(model)
	animator=model.get_node("Animator")
	height=1.83 if ranged else (2.49 if leader else 1.86)
	model.scale *= 1.04 if ranged else (2.48 if leader else 1.85)
	var rig=model.get_node("Armature/Skeleton3D")
	if leader:
		crown(rig)
	if ranged:
		# A furnace spark follows the actual casting hand.
		var socket=BoneAttachment3D.new()
		rig.add_child(socket)
		socket.bone_name="hand_l"
		spell=MeshInstance3D.new()
		var ember:=SphereMesh.new()
		ember.radius=.125
		ember.height=.25
		ember.radial_segments=12
		ember.rings=6
		spell.mesh=ember
		var mat:=ShaderMaterial.new()
		mat.shader=preload("orb.gdshader")
		spell.material_override=mat
		socket.add_child(spell)
		spell.position=Vector3(0,.18,.02)
		spell.visible=false
		var flame:=MeshInstance3D.new()
		var plane:=QuadMesh.new()
		plane.size=Vector2.ONE*1.31
		flame.mesh=plane
		var glow:=ShaderMaterial.new()
		glow.shader=preload("glow.gdshader")
		glow.set_shader_parameter("energy",1.42)
		flame.material_override=glow
		flame.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spell.add_child(flame)
	var contact:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2.ONE*radius*3.8
	contact.mesh=plane
	contact.position.y=.008
	var shadow:=ShaderMaterial.new()
	shadow.shader=preload("res://contact.gdshader")
	shadow.set_shader_parameter("pressure",1.)
	contact.material_override=shadow
	contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(contact)
	flash.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	flash.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	flash.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	flash.albedo_color=Color(1.,.62,.25,0)
	for mesh in rig.get_children():
		if mesh is MeshInstance3D:
			mesh.material_overlay=flash
	play("Idle")
	animator.seek(delay*.47,true)

func mount_at(rig:Skeleton3D,bone:String,point:Vector3) -> Node3D:
	var joint:=BoneAttachment3D.new()
	rig.add_child(joint)
	joint.bone_name=bone
	var pivot:=Node3D.new()
	joint.add_child(pivot)
	pivot.transform=rig.get_bone_global_rest(rig.find_bone(bone)).affine_inverse()*Transform3D(Basis.IDENTITY,point)
	return pivot

func plate(parent:Node3D,p:Vector3,top:float,bottom:float,h:float,material:Material) -> MeshInstance3D:
	var part:=MeshInstance3D.new()
	var mesh:=CylinderMesh.new()
	mesh.radial_segments=12
	mesh.top_radius=top
	mesh.bottom_radius=bottom
	mesh.height=h
	part.mesh=mesh
	part.material_override=material
	part.position=p
	parent.add_child(part)
	return part

func crown(rig:Skeleton3D):
	var mount:=mount_at(rig,"Head",Vector3(0,.889,.177))
	var metal:=StandardMaterial3D.new()
	metal.albedo_color=Color("e6a451")
	metal.metallic=.58
	metal.roughness=.33
	var iron:=StandardMaterial3D.new()
	iron.albedo_color=Color("462c45")
	iron.metallic=.73
	var gem:=StandardMaterial3D.new()
	gem.albedo_color=Color("bb1819")
	gem.emission_enabled=true
	gem.emission=Color("fb4315")
	plate(mount,Vector3.ZERO,.209,.225,.072,iron)
	for y in [-.028,.028]:
		plate(mount,Vector3(0,y,0),.22,.23,.014,metal)
	for i in 10:
		var a:float=i*TAU/10.
		var h:=.15 if i%2==0 else .09
		var axis:=Vector3(sin(a),0,cos(a))
		plate(mount,axis*.199+Vector3.UP*(.03+h*.5),.005,.064,h,metal)
		plate(mount,axis*.224,.022,.022,.042,gem)
	for side in [-1.,1.]:
		var pad:=mount_at(rig,"upperarm_l" if side>0 else "upperarm_r",Vector3(.249*side,.652,.009))
		plate(pad,Vector3.ZERO,.136,.149,.111,iron)
		plate(pad,Vector3.UP*.049,.129,.143,.026,metal)
		plate(pad,Vector3.DOWN*.049,.146,.151,.022,metal)
		plate(pad,Vector3.UP*.085,.045,.134,.065,iron)
		plate(pad,Vector3.UP*.158,.0,.042,.112,metal)

func play(clip:String, speed:=1.):
	if animator.current_animation!=clip:
		animator.play(clip,.12)
	animator.speed_scale=speed

func take_damage(amount:int,stun:=0.):
	if hp<=0: return
	hp=maxi(0,hp-amount)
	flash_time=.13
	if hp==0:
		mode=Mode.DEAD
		if spell: spell.hide()
		play("Death01",1.4)
		var fade:=create_tween()
		fade.tween_interval(.78)
		fade.tween_property(self,"position:y",-height,.55)
		fade.tween_callback(queue_free)
	elif stun>0 and not leader:
		daze(stun)
	elif mode==Mode.SEEK:
		play("Hit_Chest")
		mode=Mode.REST
		timer=.18

func daze(seconds:float):
	mode=Mode.STUN
	timer=seconds
	if spell: spell.hide()
	play("Crouch_Idle")

func warn(point:Vector3):
	mode=Mode.WARN
	target=point
	heading=position.direction_to(point)
	if heading==Vector3.ZERO: heading=model.basis.z.normalized()
	model.rotation.y=atan2(heading.x,heading.z)
	smash=leader and charge_count%2==1
	windup=.9 if ranged else (1.2 if smash else 1.)
	timer=windup
	wait=3. if ranged else 4.
	# The wind-up is readable on the model, without ground decals.
	if ranged:
		play("Spell_Simple_Idle")
		spell.top_level=false
		spell.position=Vector3(0,.18,.02)
		spell.scale=Vector3.ONE*.38
		spell.show()
		flying=false
	elif smash:
		play("Sword_Attack",.48)
	else:
		play("Crouch_Idle")

func cast_fireball():
	if timer>.32:
		spell.scale=Vector3.ONE*lerpf(.38,1.45,smoothstep(0.,.58,.9-timer))
		return
	if not flying:
		launch=spell.global_position
		flying=true
		spell.top_level=true
		play("Spell_Simple_Shoot",1.75)
	var t:=clampf(1.-timer/.32,0.,1.)
	spell.global_position=launch.lerp(target+Vector3.UP*.18,t)+Vector3.UP*sin(t*PI)*.55
	spell.scale=Vector3.ONE*(1.45-.35*t)

func impact(game):
	mode=Mode.REST
	timer=.55
	if ranged:
		spell.hide()
		game.burst(target+Vector3.UP*.12,Color("ff6e29"),1.25)
		if target.distance_to(game.body.position)<=1.23:
			game.hurt(35,self)
	else:
		charge_count+=1
		if smash:
			game.burst(position,Color("ff68d6"),2.3)
			if position.distance_to(game.body.position)<=3. and Deck.clear_path(position,game.body.position):
				game.hurt(65,self)
		else:
			mode=Mode.RUSH
			hit_player=false
			timer=5.
			play("Sprint",1.52)

func rush(game,dt:float):
	var delta:=minf(timer,dt*10.)
	timer-=delta
	var next:=position+heading*delta
	var constrained:Vector3=game.limit_point(next,radius)
	var blocked:=not next.is_equal_approx(constrained)
	position=constrained
	if not hit_player and position.distance_to(game.body.position)<radius+.33:
		hit_player=true
		game.hurt(80 if leader else 55,self)
	if blocked:
		daze(2.)
		game.burst(position+Vector3.UP*.42,Color("ffd587"),.9)
	elif timer<=.001:
		timer=.62
		mode=Mode.REST
		play("Idle")

func steer(game,dir:Vector3,dt:float):
	# Probe around the nearest obstacle. Keep the same side until sight returns.
	var speed:=1.75 if ranged else 2.45
	for angle in [0.,.68*turn_side,1.27*turn_side,1.76*turn_side,-.85*turn_side,-1.5*turn_side]:
		var d:=dir.rotated(Vector3.UP,angle)
		var probe:=position+d*.22
		if probe.distance_to(game.limit_point(probe,radius))>.013: continue
		position+=d*dt*speed
		model.rotation.y=rotate_toward(model.rotation.y,atan2(d.x,d.z),dt*8.)
		play("Jog_Fwd",.7)
		return
	play("Idle")

func tick(game,dt:float,can_attack:bool):
	flash_time=maxf(0.,flash_time-dt)
	if flash.albedo_color.a>0 or flash_time>0:
		flash.albedo_color.a=flash_time*5.
	wait=maxf(0.,wait-dt)
	if mode==Mode.RUSH:
		rush(game,dt)
		return
	if mode!=Mode.SEEK:
		timer-=dt
		if mode==Mode.WARN:
			if ranged:
				cast_fireball()
			elif smash and timer<.32:
				animator.speed_scale=2.6
			if timer<=0.: impact(game)
		elif timer<=0.:
			mode=Mode.SEEK
		return
	var point:Vector3=game.body.position
	var dist:=position.distance_to(point)
	var aim:=position.direction_to(point)
	var clear:=Deck.clear_path(position,point,.06)
	if not clear or dist>(7. if ranged else 5.):
		steer(game,aim,dt)
	elif can_attack and wait<=0 and (not leader or charge_count%2==0 or dist<2.8):
		warn(point)
	elif leader and charge_count%2 and dist>=2.8:
		steer(game,aim,dt)
	elif ranged and dist<3.65 and wait>.55:
		steer(game,-aim.rotated(Vector3.UP,.36*turn_side),dt)
	else:
		model.rotation.y=rotate_toward(model.rotation.y,atan2(aim.x,aim.z),dt*7.)
		play("Idle")
