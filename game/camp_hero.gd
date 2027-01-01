extends "res://fitting_room.gd"
## Same rig as the character sheet. The camera turns around the idle pose.
const REST:=3.32
var facing:=REST
var badge:=SubViewport.new()
var fire:=OmniLight3D.new()
var elapsed:=0.
var fitting:=false
var frames:=0

func _ready():
	angle=REST
	super._ready()
	size=Vector2i(1152,900)
	camera.fov=26
	var plates:ShaderMaterial=rig.get_node("EmberGuard").material_override
	plates.shader=preload("res://camp_steel.gdshader")
	plates.set_shader_parameter("patina",preload("res://bridge/materials/rusty_metal_02_Diffuse.jpg"))
	plates.set_shader_parameter("damask",preload("res://bridge/materials/quatrefoil_jacquard_fabric_Diffuse.jpg"))
	for part in model.get_children():
		if part.get_script()==preload("res://mantle.gd"):
			preload("res://bridge/deck.gd").brocade(part.silk)
			part.silk.set_shader_parameter("embroidered",true)
	var pose:=preload("res://camp_pose.gd").new()
	pose.player=player
	rig.add_child(pose)
	var rim:=DirectionalLight3D.new()
	rim.rotation_degrees=Vector3(-19,25,0)
	rim.light_color=Color("9be9ff")
	rim.light_energy=1.45
	add_child(rim)
	fire.position=Vector3(-1.08,.92,.38)
	fire.light_color=Color("ff8e49")
	fire.omni_range=3.1
	add_child(fire)
	# A second camera in the same world captures the crest once per visit.
	badge.size=Vector2i(192,192)
	badge.transparent_bg=true
	badge.msaa_3d=Viewport.MSAA_2X
	badge.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(badge)
	var portrait:=Camera3D.new()
	badge.add_child(portrait)
	portrait.fov=19.
	portrait.position=Vector3(-.12,1.535,-1.09)
	portrait.look_at(Vector3(.04,1.462,0))
	portrait.current=true

func position_camera():
	if fitting:
		var mid:=Vector3(0,.967,0)
		camera.position=mid+Vector3(sin(angle)*4.94,.04,cos(angle)*4.94)
		camera.look_at(mid)
		return
	var target:=Vector3(0,1.026,0)
	camera.position=target+Vector3(sin(angle)*3.5,-.16,cos(angle)*3.5)
	camera.look_at(target)

func _process(dt):
	elapsed+=dt
	frames+=1
	if frames==4: badge.render_target_update_mode=SubViewport.UPDATE_DISABLED
	fire.light_energy=.64+.073*sin(elapsed*4.6)+.054*cos(elapsed*9.)
	angle=lerp_angle(angle,facing,1.-exp(-dt*16.))
	super._process(dt)

func dress(slots:Array):
	preload("res://equipment_mesh.gd").new(slots).refit(rig)
	for part in model.get_children():
		if part.get_script()==preload("res://mantle.gd"):
			part.silk.set_shader_parameter("livery",slots[1])
	frames=0
	badge.render_target_update_mode=SubViewport.UPDATE_ALWAYS
