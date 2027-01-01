extends MeshInstance3D
## A short ribbon traced by the actual hand socket, independent of frame rate.
var history: Array[Dictionary] = []
var ribbon := ImmediateMesh.new()
var time := 0.0
var player: AnimationPlayer
var sk: Skeleton3D
var hand: int
var last_cut := ""

var glow:=Color(1,.54,.12)

func setup(skeleton: Skeleton3D, animator: AnimationPlayer, sword:int=-1):
	if sword>=0: glow=preload("res://gear.gd").TINT[sword]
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
	if not is_inside_tree() or not sk.is_inside_tree():
		return
	var dt := minf(get_process_delta_time(),.1)
	time += dt
	while history.size() and history[0].t < time-.135:
		history.pop_front()
	var active := false
	var f := player.current_animation_position/maxf(.01,player.current_animation_length)
	match player.current_animation:
		"Sword_Regular_A": active = f>.38 and f<.72
		"Sword_Regular_B": active = f>.32 and f<.63
		"Sword_Regular_C": active = f<.16 or (f>.24 and f<.45)
	if active:
		if last_cut != player.current_animation or (history.size() and time-history.back().t>.085):
			history.clear()
		last_cut = player.current_animation
		var h := sk.global_transform*sk.get_bone_global_pose(hand)
		history.append({"t":time,"base":h*Vector3(-.036,.085,.27),"tip":h*Vector3(-.036,.085,1.164)})
	ribbon.clear_surfaces()
	if history.size()<2:
		return
	ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	# Follow the rotation of the blade between samples, keeping its length
	# even when two frames span a large angle.
	for i in range(1,history.size()):
		var a: Dictionary = history[i-1]
		var b: Dictionary = history[i]
		var begin: Vector3 = a.tip-a.base
		var end: Vector3 = b.tip-b.base
		var slices := clampi(ceili(begin.angle_to(end)*9.),1,18)
		for j in range(0 if i==1 else 1,slices+1):
			var u := float(j)/slices
			var origin: Vector3 = a.base.lerp(b.base,u)
			var edge := origin + begin.slerp(end,u)
			var fade := pow(maxf(0.,1.-(time-lerpf(a.t,b.t,u))/.135),1.6)
			ribbon.surface_set_color(Color(glow,0))
			ribbon.surface_add_vertex(origin)
			ribbon.surface_set_color(Color(glow,.68*fade))
			ribbon.surface_add_vertex(edge)
	ribbon.surface_end()
