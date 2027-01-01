extends Node3D

const COMBO = ["Sword_Regular_A", "Sword_Regular_B", "Sword_Regular_C"]
var body := CharacterBody3D.new()
var hero := preload("res://art/Male.glb").instantiate()
var player := AnimationPlayer.new()
var camera := Camera3D.new()
var yaw := 0.0
var pitch := 25.0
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
var pads: Array[Label] = []

func block(parent: Node, pos: Vector3, size: Vector3, tint: String) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	part.mesh = shape
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tint)
	part.material_override = mat
	parent.add_child(part)
	part.position = pos
	return part

func _ready():
	add_child(body)
	body.add_child(hero)
	hero.rotation.y = PI
	hero.add_child(player)
	player.add_animation_library("", preload("res://art/warrior.res"))
	player.play("Sword_Idle",0,.76)
	preload("res://armor.gd").new().build(hero.get_node("Armature/Skeleton3D"))
	var stance := preload("res://guard.gd").new()
	stance.player = player
	hero.get_node("Armature/Skeleton3D").add_child(stance)
	hero.position.y = 0.034
	var trail := preload("res://slash.gd").new()
	add_child(trail)
	trail.setup(hero.get_node("Armature/Skeleton3D"),player)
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
	status.position = Vector2(28,22)
	status.add_theme_font_size_override("font_size",24)
	for title in ["YÖN","KILIÇ","TAKLA"]:
		var pad := Label.new()
		pad.text = title
		pad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pad.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pad.size = Vector2(136,136)
		var style := StyleBoxFlat.new()
		style.bg_color = Color("141b30cc")
		style.border_color = Color("d7ad71")
		style.set_border_width_all(2)
		style.set_corner_radius_all(68)
		pad.add_theme_stylebox_override("normal",style)
		pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(pad)
		pads.append(pad)
	get_viewport().size_changed.connect(layout)
	layout()
	update_camera()

func layout():
	var size := get_viewport().get_visible_rect().size
	return_button.position = Vector2(size.x-204,18)
	pads[0].position = Vector2(70,size.y-215)
	pads[1].position = size - Vector2(190,212)
	pads[2].position = size - Vector2(345,166)

func build_room():
	var world := WorldEnvironment.new()
	var env := Environment.new()
	world.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("101426")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b3c4da")
	env.ambient_light_energy = 0.51
	env.fog_enabled = true
	env.fog_density = .023
	env.fog_light_color = Color("364060")
	env.fog_light_energy = .46
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46,146,0)
	sun.light_color = Color("fff0d6")
	sun.light_energy = 1.22
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 16
	add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-21,-38,0)
	rim.light_color = Color("97cfff")
	rim.light_energy = 1.21
	add_child(rim)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(32,32)
	floor_mesh.mesh = plane
	var stone := ShaderMaterial.new()
	stone.shader = preload("res://floor.gdshader")
	floor_mesh.material_override = stone
	add_child(floor_mesh)
	for i in 4:
		var side := Node3D.new()
		add_child(side)
		side.rotation.y = i*PI/2
		block(side,Vector3(0,.21,-10),Vector3(20,.42,1),"242032")
		block(side,Vector3(0,.43,-10),Vector3(20,.08,1.15),"514147")
		for x in [-8,-4,0,4,8]:
			block(side,Vector3(x,3,-10),Vector3(.92,6,1),"201f31")
			for y in [.56,3.27,3.5]:
				block(side,Vector3(x,y,-10),Vector3(1.11,.18,1.16),"433648")
			block(side,Vector3(x,1.79,-9.43),Vector3(.56,2.72,.04),"541329")
			block(side,Vector3(x,2.39,-9.39),Vector3(.27,.27,.05),"d59a55").rotation.z=PI/4
			for sign_x in [-1,1]:
				block(side,Vector3(x+sign_x,4.29,-10),Vector3(2.84,.42,.9),"323044").rotation.z = sign_x*.78
				block(side,Vector3(x+sign_x,4.04,-10),Vector3(2.84,.082,.96),"70503c").rotation.z = sign_x*.78
			if abs(x)==4:
				block(side,Vector3(x,1.03,-9.11),Vector3(.56,.32,.67),"553333")
				var coal := block(side,Vector3(x,1.31,-9.11),Vector3(.26,.32,.26),"ffb954")
				coal.rotation.z=.78
				coal.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
				var flame := OmniLight3D.new()
				side.add_child(flame)
				flame.position = Vector3(x,1.62,-8.84)
				flame.light_color = Color("ff702e")
				flame.omni_range = 4.5
				flame.light_energy = 7
	var sparks := CPUParticles3D.new()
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
	var mote := BoxMesh.new()
	mote.size = Vector3(.014,.029,.014)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color("ffa64f")
	mote.material = glow
	sparks.mesh = mote
	add_child(sparks)

func return_to_camp():
	get_tree().change_scene_to_file("res://lobby.tscn")

func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		return_to_camp()

func _input(e):
	if e.is_action_pressed("ui_cancel"):
		return_to_camp()
		return
	if e.is_action_pressed("ui_accept") or (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_J):
		strike()
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_K:
		roll()
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		orbit(e.relative)
	if e is InputEventScreenTouch:
		if not e.pressed:
			if fingers.get(e.index)==0:
				stick = Vector2.ZERO
			fingers.erase(e.index)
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
	if e is InputEventScreenDrag:
		match fingers.get(e.index,-1):
			0: stick = ((e.position-origin)/55).limit_length()
			3: orbit(e.relative)

func orbit(delta: Vector2):
	yaw -= delta.x*0.005
	pitch = clampf(pitch+delta.y*0.15,15,40)

func direction() -> Vector3:
	var axis := stick + Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	return Vector3(axis.x,0,axis.y).limit_length().rotated(Vector3.UP,yaw)

func face(v: Vector3):
	if v.length_squared()>0.01:
		hero.rotation.y = atan2(v.x,v.z)

func strike():
	if busy>0:
		queued = not rolling and chain!=0
		return
	face(direction())
	player.play(COMBO[chain],0.06)
	busy = player.current_animation_length * (.76 if chain==2 else 1.0)
	chain = (chain+1)%3
	window = 0.8

func roll():
	if cooldown>0 or rolling:
		return
	if busy>0 and (chain==0 or busy>.125):
		return
	face(direction())
	queued = false
	player.play("Roll",0.07,player.get_animation("Roll").length/0.6)
	rolling = true
	busy = 0.6
	cooldown = 1.2
	chain = 0

func _physics_process(dt):
	var v := direction()
	cooldown = maxf(0,cooldown-dt)
	if busy>0:
		if rolling:
			var start := clampf(1.0-busy/.6,0,1)
			var end := clampf(start+dt/.6,0,1)
			body.position += hero.basis.z*3*(smoothstep(0,1,end)-smoothstep(0,1,start))
		busy = maxf(0,busy-dt)
		if busy==0:
			rolling = false
			if queued:
				queued = false
				strike()
	else:
		window -= dt
		if window<=0:
			chain = 0
		if v.length_squared()>.01:
			hero.rotation.y = rotate_toward(hero.rotation.y,atan2(v.x,v.z),dt*15.0)
		body.position += v*4*dt
		var clip := "Jog_Fwd" if v.length()>0.1 else "Sword_Idle"
		if player.current_animation!=clip:
			player.play(clip,0.18 if clip=="Sword_Idle" else 0.13,0.76 if clip=="Sword_Idle" else 1.08)
	body.position = body.position.clamp(Vector3(-8,0,-8),Vector3(8,0,8))
	update_camera()
	status.text = "ORCMASTER   /   KIRIK KAPI"
	pads[2].text = "%.1f" % cooldown if cooldown>0 else "TAKLA"

func update_camera():
	var target := body.position+Vector3.UP
	var offset := Vector3.BACK.rotated(Vector3.RIGHT,-deg_to_rad(pitch)).rotated(Vector3.UP,yaw)
	var distance := 5.0
	for axis in [0,2]:
		if abs(offset[axis])>0.001:
			distance = minf(distance,(9.25-signf(offset[axis])*target[axis])/absf(offset[axis]))
	camera.position = target+offset*distance
	camera.look_at(target)
