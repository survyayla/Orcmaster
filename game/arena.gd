extends Node3D

const COMBO = ["Sword_Regular_A", "Sword_Regular_B", "Sword_Regular_C"]
var equipment:=preload("res://gear.gd").new()
var attributes:Dictionary

func scaled_damage(amount:int)->int:
	return roundi(amount*attributes.attack/30.)

var expedition:=true
var run
var room
var lead:=Vector3.ZERO
var sparks:=CPUParticles3D.new()
var body := CharacterBody3D.new()
var hero := preload("res://art/Male.glb").instantiate()
var player := AnimationPlayer.new()
var camera := Camera3D.new()
var yaw := 0.0
var pitch := 25.0
var desired_distance := 5.
var follow_distance := 5.
var orbit_contacts := {}
var busy := 0.0
var cooldown := 0.0
var chain := 0
var window := 0.0
var queued := false
var rolling := false
var stick := Vector2.ZERO
var fingers := {}
var origin := Vector2.ZERO
var hud := CanvasLayer.new()
var status := Label.new()
var return_button := Button.new()
var pads: Array[Control] = []

func _ready():
	add_child(body)
	body.add_child(hero)
	hero.rotation.y = PI
	attributes=equipment.current()
	var rig := preload("res://warrior.gd").equip(hero,player,equipment.worn)
	var trail := preload("res://slash.gd").new()
	add_child(trail)
	trail.setup(rig,player,equipment.worn[preload("res://gear.gd").Slot.SWORD])
	var shadow := preload("res://contact.gd").new()
	add_child(shadow)
	shadow.setup(rig)
	player.advance(0)
	add_child(camera)
	camera.fov = 55
	camera.current = true
	build_room()
	add_child(hud)
	hud.add_child(return_button)
	return_button.text = "‹  Kampa dön"
	return_button.add_theme_font_size_override("font_size",20)
	return_button.add_theme_color_override("font_color",Color("ffe2a7"))
	return_button.size = Vector2(178,54)
	return_button.pressed.connect(return_to_camp)
	hud.add_child(status)
	status.position = Vector2(27,22)
	status.add_theme_font_override("font",preload("res://ui/cinzel.ttf"))
	status.add_theme_font_size_override("font_size",21)
	status.add_theme_color_override("font_color",Color("ffdfa0"))
	status.text = "1–1    ·    Kırık Kapı"
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("090f1eda")
	panel.border_color = Color("a67b48")
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(8)
	panel.content_margin_left = 20
	panel.content_margin_right = 20
	panel.content_margin_top = 9
	panel.content_margin_bottom = 9
	status.add_theme_stylebox_override("normal",panel)
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return_button.add_theme_stylebox_override("normal",panel)
	var selected := panel.duplicate()
	selected.bg_color = Color("552535f0")
	return_button.add_theme_stylebox_override("hover",selected)
	return_button.add_theme_stylebox_override("pressed",selected)
	for i in 3:
		var pad := preload("res://combat_pad.gd").new(i)
		hud.add_child(pad)
		pads.append(pad)
	get_viewport().size_changed.connect(layout)
	layout()
	if expedition:
		status.hide()
		pitch=30.
		camera.fov=58.
		desired_distance=7.03
		follow_distance=desired_distance
		run=preload("res://expedition.gd").new()
		add_child(run)
		run.setup(self,room)
	update_camera()

func layout():
	var size := get_viewport().get_visible_rect().size
	return_button.position = Vector2(size.x-204,18)
	pads[0].position = Vector2(70,size.y-215)
	pads[1].position = size - Vector2(190,212)
	pads[2].position = size - Vector2(345,166)

func build_scenery():
	room=preload("res://foundry.gd").new() if expedition else preload("res://citadel.gd").new()
	add_child(room)

func build_room():
	build_scenery()
	sparks.amount = 400
	sparks.lifetime = 6
	sparks.preprocess = 6
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	sparks.emission_box_extents = Vector3(8,1,8)
	sparks.gravity = Vector3(.035,.11,0)
	sparks.direction = Vector3.UP
	sparks.initial_velocity_min = .23
	sparks.initial_velocity_max = .6
	sparks.scale_amount_min = .28
	sparks.scale_amount_max = 1
	var mote := QuadMesh.new()
	mote.size = Vector2(.075,.12)
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://embers.gdshader")
	mote.material = glow
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sparks.mesh = mote
	add_child(sparks)

func return_to_camp():
	get_tree().change_scene_to_file("res://lobby.tscn")

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		stick = Vector2.ZERO
		fingers.clear()
		orbit_contacts.clear()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		return_to_camp()

func _input(e):
	if e.is_action_pressed("ui_cancel"):
		return_to_camp()
		return
	if (e.is_action_pressed("ui_accept") and not return_button.has_focus()) or (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_J):
		strike()
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_K:
		roll()
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:
			zoom(-.35)
		elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			zoom(.35)
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		orbit(e.relative)
	if e is InputEventScreenTouch:
		if not e.pressed:
			if fingers.get(e.index)==0:
				stick = Vector2.ZERO
			fingers.erase(e.index)
			orbit_contacts.erase(e.index)
			return
		if return_button.get_rect().has_point(e.position):
			return
		var role := 3
		for i in pads.size():
			if pads[i].get_rect().has_point(e.position):
				role = i
		fingers[e.index] = role
		match role:
			0: origin = e.position
			1: strike()
			2: roll()
			3: orbit_contacts[e.index] = e.position
	if e is InputEventScreenDrag:
		match fingers.get(e.index,-1):
			0: stick = ((e.position-origin)/55).limit_length()
			3:
				# Ignore fingers on movement and action buttons during a pinch.
				if orbit_contacts.size()==2:
					var ids := orbit_contacts.keys()
					var other: Vector2 = orbit_contacts[ids[1] if ids[0]==e.index else ids[0]]
					var before: Vector2 = orbit_contacts[e.index]
					zoom((before.distance_to(other)-e.position.distance_to(other))*.009)
				elif orbit_contacts.size()==1:
					orbit(e.relative)
				orbit_contacts[e.index] = e.position

func zoom(delta:float):
	desired_distance = clampf(desired_distance+delta,2.1,7.65 if run else 6.5)

func orbit(delta: Vector2):
	yaw -= delta.x*0.005
	pitch = clampf(pitch+delta.y*0.15,15,40)

func direction() -> Vector3:
	var axis := stick + Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	return Vector3(axis.x,0,axis.y).limit_length().rotated(Vector3.UP,yaw)

func face(v: Vector3):
	if v.length_squared()>0.01:
		hero.rotation.y = atan2(v.x,v.z)

# Normalized move time -> clip position. Allocate more frames to the
# cutting arc and shorten the static end of the third clip.
const DURATIONS := [.55, .61, 1.42]
const CURVES := [
	[Vector2(0,0),Vector2(.31,.39),Vector2(.66,.693),Vector2(1,1)],
	[Vector2(0,0),Vector2(.32,.34),Vector2(.64,.605),Vector2(1,1)],
	[Vector2(0,0),Vector2(.24,.135),Vector2(.40,.27),Vector2(.66,.438),Vector2(1,.763)],
	[Vector2(0,0),Vector2(.17,.12),Vector2(.78,.56),Vector2(1,.74)]
]
var action := -1
var duration := 0.

func normalized_clip(phase: float) -> float:
	var curve: Array = CURVES[action]
	for i in range(1,curve.size()):
		var a: Vector2 = curve[i-1]
		var b: Vector2 = curve[i]
		if phase<=b.x:
			return lerpf(a.y,b.y,inverse_lerp(a.x,b.x,phase))
	return curve.back().y

func strike():
	if run and run.ended: return
	if busy>0:
		queued = not rolling and chain!=0
		return
	face(run.aim(direction()) if run else direction())
	action = chain
	player.play(COMBO[chain],.081 if chain==0 else .058)
	duration = DURATIONS[chain]
	busy = duration
	chain = (chain+1)%3
	window = .8

func roll():
	if run and run.ended: return
	if cooldown>0 or rolling:
		return
	if busy>0 and (chain==0 or busy>.125):
		return
	face(direction())
	queued = false
	action = 3
	player.play("Roll",.073)
	rolling = true
	duration = .6
	busy = duration
	cooldown = 1.2
	chain = 0

func travel(phase:float) -> float:
	match action:
		0: return .74*smoothstep(.03,.73,phase)
		1: return .108*smoothstep(.26,.68,phase)
		2: return .67*smoothstep(.03,.45,phase)+.17*smoothstep(.48,.71,phase)
		3: return 3.*smoothstep(.0,.964,phase)
	return 0.

func advance_action(dt:float):
	var start := clampf(1.-busy/duration,0.,1.)
	busy = maxf(0.,busy-dt)
	var finish := clampf(1.-busy/duration,0.,1.)
	body.position += hero.basis.z*(travel(finish)-travel(start))
	if run and action<3:
		var impact:float=[.51,.49,.54][action]
		if start<impact and finish>=impact:
			run.cut(action)
	var seconds := (normalized_clip(finish)-normalized_clip(start))*player.current_animation_length
	player.advance(seconds)
	if busy==0.:
		rolling = false
		action = -1
		if queued:
			queued = false
			strike()

func advance_stride(v:Vector3,dt:float):
	window -= dt
	if window<=0:
		chain = 0
	if v.length_squared()>.01:
		hero.rotation.y = rotate_toward(hero.rotation.y,atan2(v.x,v.z),dt*14.)
	body.position += v*4.*dt
	var running := v.length()>.1
	var clip := "Jog_Fwd" if running else "Sword_Idle"
	if player.current_animation!=clip:
		player.play(clip,.18 if not running else .118)
	# Feet cover about 6.35 m/s during the contact portion of the imported jog.
	player.advance(dt*(maxf(.36,v.length()*4./6.35) if running else .75))

func _physics_process(dt):
	if run:
		if run.ended: return
		if busy<=0. and (Input.is_key_pressed(KEY_J) or fingers.values().has(1)):
			strike()
	var previous:=body.position
	cooldown = maxf(0,cooldown-dt)
	if busy>0:
		advance_action(dt)
	else:
		advance_stride(direction(),dt)
	if run:
		body.position=run.confine(body.position,previous)
		run.tick(dt)
		sparks.position.z=body.position.z
	else:
		body.position=limit_point(body.position)
	update_camera(dt)
	if run:
		room.move_gates(dt,body.position,camera.position)
	pads[0].refresh(stick,0.,false)
	pads[1].refresh(Vector2.ZERO,0.,action in [0,1,2])
	pads[2].refresh(Vector2.ZERO,cooldown,rolling)

func update_camera(dt:=1./60.):
	var height := lerpf(.915,1.,smoothstep(2.1,4.,desired_distance))
	var target := body.position+Vector3.UP*height
	var offset := Vector3.BACK.rotated(Vector3.RIGHT,-deg_to_rad(pitch)).rotated(Vector3.UP,yaw)
	if run:
		var focus:=Vector3.FORWARD.rotated(Vector3.UP,yaw)*.87
		var nearest:=4.4
		for foe in run.enemies:
			var v:Vector3=foe.position-body.position
			if foe.hp and v.length()<nearest:
				nearest=v.length()
				focus=focus.lerp(v.limit_length(1.35)*.55,1.-smoothstep(2.3,4.4,nearest))
		lead=lead.lerp(focus,1.-exp(-dt*5.))
		target+=lead
	var distance := desired_distance
	for axis in [0,2]:
		if abs(offset[axis])>0.001:
			var bound:=9.25
			if run:
				if axis==2 and offset.z<0: bound=111.74
				if axis==0:
					bound=[8.65,4.46,4.46,6.78,6.78,5.33,5.33,8.49][run.wave]
			distance=minf(distance,(bound-signf(offset[axis])*target[axis])/absf(offset[axis]))
	# Never pass through a wall; smoothly ease out of the obstruction.
	follow_distance = move_toward(follow_distance,distance,dt*14.)
	follow_distance = minf(follow_distance,distance if distance<desired_distance else 7.65)
	if run:
		# Keep the player in frame even when a wall limits horizontal travel.
		follow_distance=maxf(follow_distance,.48)
	camera.position = target+offset*follow_distance
	if run:
		camera.position.y+=maxf(0.,minf(desired_distance,5.45)-follow_distance)*.67
		camera.position+=Vector3(sin(run.time*156.),cos(run.time*127.),0)*run.trauma
	camera.look_at(target)

func limit_point(point:Vector3, _margin:=.37) -> Vector3:
	return point.clamp(Vector3(-8,0,-8),Vector3(8,0,8))
