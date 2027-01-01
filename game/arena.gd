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
	player.play("Sword_Idle")
	var hand := BoneAttachment3D.new()
	hero.get_node("Armature/Skeleton3D").add_child(hand)
	hand.bone_name = "hand_r"
	var grip := Vector3(0,0.09,-0.035)
	block(hand,grip,Vector3(0.04,0.04,0.31),"482525")
	block(hand,grip+Vector3.BACK*0.13,Vector3(0.05,0.30,0.05),"d19551")
	block(hand,grip+Vector3.BACK*0.59,Vector3(0.028,0.082,0.9),"bfd6e8")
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
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("273047")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("abbfe5")
	world.environment.ambient_light_energy = 0.65
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-32,0)
	sun.shadow_enabled = true
	add_child(sun)
	for x in range(-5,5):
		for z in range(-5,5):
			block(self,Vector3(2*x+1,-0.11,2*z+1),Vector3(1.99,0.2,1.99),"475063" if (x+z)%2 else "41495a")
	for i in range(4):
		var side := Node3D.new()
		add_child(side)
		side.rotation.y = i*PI/2
		for x in [-9,-3,3,9]:
			block(side,Vector3(x,2,-10),Vector3(0.9,4,1),"313244")
			for sign_x in [-1,1]:
				block(side,Vector3(x+sign_x*1.5,4.3,-10),Vector3(3.7,0.45,0.75),"474155").rotation.z = sign_x*0.58
			if abs(x)==3:
				block(side,Vector3(x,2,-9.4),Vector3(0.24,0.48,0.24),"ffb954")
				var flame := OmniLight3D.new()
				side.add_child(flame)
				flame.position = Vector3(x,2,-9)
				flame.light_color = Color("ff853b")
				flame.light_energy = 4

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
	busy = player.current_animation_length
	chain = (chain+1)%3
	window = 0.8

func roll():
	if cooldown>0 or busy>0:
		return
	face(direction())
	player.play("Roll",0.05,player.get_animation("Roll").length/0.6)
	rolling = true
	busy = 0.6
	cooldown = 1.2
	chain = 0

func _physics_process(dt):
	var v := direction()
	cooldown = maxf(0,cooldown-dt)
	if busy>0:
		if rolling:
			body.position += hero.basis.z*5*minf(dt,busy)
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
		face(v)
		body.position += v*4*dt
		var clip := "Jog_Fwd" if v.length()>0.1 else "Sword_Idle"
		if player.current_animation!=clip:
			player.play(clip,0.12)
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
