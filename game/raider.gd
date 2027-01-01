extends Node3D
## The projected attack and its collision use the same locked target.
enum Kind { AXE, MAGE, FOREMAN }
enum State { CHASE, WINDUP, RUSH, RECOVER, FALL }
var kind:Kind
var leader:bool:
	get: return kind==Kind.FOREMAN
var state:=State.CHASE
var hp:int
var maximum:int
var size_factor:float
var cooldown:=0.
var timer:=0.
var warning:=0.
var flash:=0.
var stagger:=0.
var smash:=false
var sequence:=0
var aim:=Vector3.ZERO
var radius:=0.
var target:=Vector3.ZERO
var marker:MeshInstance3D
var model:=preload("res://art/Male.glb").instantiate()
var anim:=AnimationPlayer.new()
var overlay:=StandardMaterial3D.new()
var shade:=MeshInstance3D.new()

func setup(role:Kind,slot:int,seal:MeshInstance3D):
	kind=role
	marker=seal
	maximum=[108,78,660][kind]
	hp=maximum
	size_factor=[1.05,.97,1.58][kind]
	cooldown=.65+slot*.31
	add_child(model)
	model.scale=Vector3(1.24 if kind!=Kind.MAGE else 1.,1.,1.09)*size_factor
	model.position.y=.034
	var rig:Skeleton3D=model.get_node("Armature/Skeleton3D")
	var kit:=preload("res://ash_armor.gd").new()
	kit.caster=kind==Kind.MAGE
	kit.captain=kind==Kind.FOREMAN
	kit.build(rig)
	overlay.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	overlay.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	overlay.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	overlay.albedo_color=Color(1.,.58,.19,0.)
	rig.get_node("EmberGuard").material_overlay=overlay
	model.add_child(anim)
	anim.add_animation_library("",preload("res://art/warrior.res"))
	anim.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	anim.play("Sword_Idle")
	anim.advance(0.)
	var base:=PlaneMesh.new()
	base.size=Vector2(1.65,1.1)*size_factor
	shade.mesh=base
	var shadow:=ShaderMaterial.new()
	shadow.shader=preload("res://contact.gdshader")
	shade.material_override=shadow
	shade.position.y=.008
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shade)

func hurt(damage:int,push:Vector3):
	hp=maxi(0,hp-damage)
	flash=.16
	if hp==0:
		marker.visible=false
		state=State.FALL
		timer=.72
		rotation.y=atan2(-push.x,-push.z)
	elif state==State.CHASE:
		stagger=.2

func windup(game,delta:Vector3):
	state=State.WINDUP
	smash=kind==Kind.FOREMAN and sequence%2==1
	sequence+=1
	aim=delta.normalized() if not delta.is_zero_approx() else Vector3.BACK
	rotation.y=atan2(aim.x,aim.z)
	warning=1.2 if smash else .9 if kind==Kind.MAGE else 1.
	timer=warning
	var area:=smash or kind==Kind.MAGE
	radius=3.35 if smash else 1.43 if area else .91*size_factor
	target=position if smash else position+delta if area else position+aim*(6. if kind==Kind.FOREMAN else 4.6)
	if not area:
		target=game.clip_rush(position,target)
	marker.position=(target if area else (position+target)*.5)+Vector3.UP*.025
	marker.rotation.y=rotation.y
	marker.scale=Vector3(2.*radius,1.,2.*radius if area else target.distance_to(position))
	marker.material_override.set_shader_parameter("shape",0 if area else 1)
	marker.visible=true
	anim.play("Sword_Regular_C" if smash else "Sword_Regular_A",.17)
	game.spacing=.44

func recover(pause:float):
	state=State.RECOVER
	timer=pause
	cooldown=1.85 if kind==Kind.MAGE else 1.3
	marker.visible=false

func stride(moving:bool,dt:float):
	var clip:="Jog_Fwd" if moving else "Sword_Idle"
	if anim.current_animation!=clip:
		anim.play(clip,.17)
	anim.advance(dt*(.43 if moving else .81))

func step(game,dt:float):
	var hero:Vector3=game.arena.body.position
	var delta:=hero-position
	var dist:=delta.length()
	cooldown=maxf(0.,cooldown-dt)
	stagger=maxf(0.,stagger-dt)
	timer=maxf(0.,timer-dt)
	flash=maxf(0.,flash-dt)
	overlay.albedo_color.a=flash*3.7
	model.rotation.x=-flash*.74
	match state:
		State.FALL:
			model.rotation.x=-1.49*smoothstep(.0,.46,.72-timer)
			model.position.y=.15-.8*(1.-smoothstep(.0,.27,timer))
			if timer<.27:
				model.scale.y=size_factor*timer/.27
			if timer<=0.:
				marker.queue_free()
				queue_free()
		State.CHASE:
			var range_limit:=7.3 if kind==Kind.MAGE else 2.78 if kind==Kind.FOREMAN and sequence%2 else 4.2
			var blocked:bool=game.obstructed(position,hero)
			if dist<range_limit and not blocked and cooldown<=0. and game.can_attack():
				windup(game,delta)
				return
			var path:Vector3=game.steer(position,hero) if blocked else delta.normalized()
			var walking:bool=(dist>(4.7 if kind==Kind.MAGE else 1.56) or blocked) and stagger<=0.
			if walking:
				position=game.confine(position+path*dt*(2.66 if kind==Kind.AXE else 2.18))
			rotation.y=rotate_toward(rotation.y,atan2(path.x,path.z),7.5*dt)
			stride(walking,dt)
		State.WINDUP:
			var f:=1.-timer/warning
			marker.material_override.set_shader_parameter("progress",f)
			anim.advance(dt*anim.current_animation_length*(.24 if smash else .36)/warning)
			if timer<=0.:
				if kind==Kind.MAGE or smash:
					if hero.distance_to(target)<=radius:
						game.damage(65 if smash else 35)
					game.burst(target+Vector3.UP*.28,true)
					recover(.84)
				else:
					state=State.RUSH
		State.RUSH:
			var next:=position.move_toward(target,dt*11.4)
			var contact:=Geometry3D.get_closest_point_to_segment(hero,position,next)
			position=next
			anim.advance(dt*anim.current_animation_length*.92)
			if hero.distance_to(contact)<radius and not game.invulnerable():
				game.damage(80 if kind==Kind.FOREMAN else 48)
				recover(.89)
			elif position.is_equal_approx(target):
				recover(1.75)
		State.RECOVER:
			if anim.is_playing() and anim.current_animation!="Sword_Idle":
				anim.advance(dt*anim.current_animation_length*1.13)
			else:
				stride(false,dt)
			if timer<=0.: state=State.CHASE
