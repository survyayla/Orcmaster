extends MeshInstance3D
## A short ribbon traced by the actual hand socket, independent of frame rate.
var history: Array[Dictionary] = []
var ribbon := ImmediateMesh.new()
var time := 0.0
var player: AnimationPlayer
var sk: Skeleton3D
var hand: int

func setup(skeleton: Skeleton3D, animator: AnimationPlayer):
	sk = skeleton
	player = animator
	hand = sk.find_bone("hand_r")
	mesh = ribbon
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = material
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	sk.skeleton_updated.connect(sample)

func sample():
	var dt := get_process_delta_time()
	time += dt
	while history.size() and history[0].t < time-.123:
		history.pop_front()
	var active := false
	var f := player.current_animation_position/maxf(.01,player.current_animation_length)
	match player.current_animation:
		"Sword_Regular_A": active = f>.38 and f<.72
		"Sword_Regular_B": active = f>.32 and f<.63
		"Sword_Regular_C": active = f<.16 or (f>.24 and f<.45)
	if active:
		var h := sk.global_transform*sk.get_bone_global_pose(hand)
		history.append({"t":time,"base":h*Vector3(-.036,.085,.27),"tip":h*Vector3(-.036,.085,1.164)})
	ribbon.clear_surfaces()
	if history.size()<2:
		return
	ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for point in history:
		var fade := pow(1.0-(time-point.t)/.123,2.0)
		ribbon.surface_set_color(Color(1,.23,.04,0))
		ribbon.surface_add_vertex(point.base)
		ribbon.surface_set_color(Color(1,.57,.14,.8*fade))
		ribbon.surface_add_vertex(point.tip)
	ribbon.surface_end()
