extends SubViewport
## Shared setup for the in-camp character and the profile close-up.
var gear:=preload("res://gear.gd").new()
var model := preload("res://art/Male.glb").instantiate()
var rig:Skeleton3D
var camera := Camera3D.new()
var player := AnimationPlayer.new()
var angle := 3.24
var close_up := false
var zoom := 0.

func _ready():
	size = Vector2i(600,600)
	transparent_bg = true
	own_world_3d = true
	msaa_3d = Viewport.MSAA_2X
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(model)
	model.rotation.y = PI
	rig=preload("res://warrior.gd").equip(model,player,gear.worn)
	player.advance(0)
	var ambience := WorldEnvironment.new()
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("cedeff")
	env.ambient_light_energy = .5
	ambience.environment = env
	add_child(ambience)
	for i in 2:
		var key := DirectionalLight3D.new()
		key.rotation_degrees = Vector3(-37,149,0) if i==0 else Vector3(-23,-48,0)
		key.light_color = Color("ffe5c5") if i==0 else Color("86b9f9")
		key.light_energy = 1.21
		add_child(key)
	add_child(camera)
	camera.fov = 29
	position_camera()

func position_camera():
	var mid := Vector3(0,lerpf(.87,1.377,zoom),0)
	var distance := lerpf(4.17,1.59,zoom)
	camera.position = mid + Vector3(sin(angle)*distance,.14,cos(angle)*distance)
	camera.look_at(mid)

func _process(dt):
	zoom = move_toward(zoom,float(close_up),dt*3.6)
	position_camera()
	player.advance(dt*.75)
