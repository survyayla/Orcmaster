extends MeshInstance3D
## Simulate the trailing hem as a spring. The shoulders follow the cuirass,
## while the lower cloth lags behind changes in heading and speed.
var rig: Skeleton3D
var animator: AnimationPlayer
var silk := ShaderMaterial.new()
var chest: int
var hips: int
var trailing := Vector3.ZERO
var velocity := Vector3.ZERO
var previous := Vector3.ZERO
var stride := 0.0
var tuck := 0.0
var elapsed := 0.0

func setup(sk: Skeleton3D, player: AnimationPlayer):
	rig = sk
	animator = player
	chest = sk.find_bone("spine_03")
	hips = sk.find_bone("pelvis")
	var cloth := PlaneMesh.new()
	cloth.size = Vector2(1,1)
	cloth.subdivide_depth = 23
	cloth.subdivide_width = 22
	mesh = cloth
	silk.shader = preload("res://mantle.gdshader")
	material_override = silk
	custom_aabb = AABB(Vector3(-1.5,-.6,-1.8),Vector3(3,3,3.6))
	rig.skeleton_updated.connect(drape)
	previous = global_position
	trailing = -global_basis.z*.45

func drape():
	if not is_inside_tree() or not rig.is_inside_tree():
		return
	var dt := clampf(get_process_delta_time(),.001,.04)
	if animator.speed_scale>0:
		dt *= animator.speed_scale
	elapsed += dt
	var running := animator.current_animation=="Jog_Fwd"
	stride = move_toward(stride,1. if running else 0.,dt*4.)
	var roll := animator.current_animation=="Roll"
	tuck = move_toward(tuck,1. if roll else 0.,dt*(9. if roll else 4.))
	var upper := rig.get_bone_global_pose(chest)*rig.get_bone_global_rest(chest).affine_inverse()
	var start := upper*Vector3(0,1.451,-.115)
	var center := rig.get_bone_global_pose(hips).origin
	var drift := (global_position-previous).limit_length(.18)/dt
	previous = global_position
	var desired := -global_basis.z*(.42+.25*stride) - drift.limit_length(5)*.047
	velocity += ((desired-trailing)*92.-velocity*14.)*dt
	trailing += velocity*dt
	var tail := global_basis.inverse()*trailing
	tail.z = minf(tail.z,-.32)
	tail.x = clampf(tail.x,-.48,.48)
	silk.set_shader_parameter("pin",start)
	silk.set_shader_parameter("across",upper.basis.x)
	silk.set_shader_parameter("back",-upper.basis.z)
	silk.set_shader_parameter("belt",center)
	silk.set_shader_parameter("trail",tail)
	silk.set_shader_parameter("flight",Vector3(stride,tuck,elapsed))
