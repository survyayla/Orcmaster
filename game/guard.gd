extends SkeletonModifier3D
## Layered over Quaternius clips. Work in skeleton space so the guard
## remains aligned with the character through turns.
var guard := 1.0
var sprint := 0.0
var player: AnimationPlayer
var joints := {}

func _ready():
	for key in ["spine_02","Head","upperarm_l","lowerarm_l","hand_l","upperarm_r","lowerarm_r","hand_r","foot_l","foot_r"]:
		joints[key] = get_skeleton().find_bone(key)

func pose(key: String) -> Transform3D:
	return get_skeleton().get_bone_global_pose(joints[key])

func twist(key: String, rotation: Basis):
	var t := pose(key)
	t.basis = rotation * t.basis
	get_skeleton().set_bone_global_pose(joints[key], t)

func aim(key: String, axis: Vector3, target: Vector3, weight: float):
	var q := Quaternion(axis.normalized(), target.normalized())
	twist(key, Basis(Quaternion.IDENTITY.slerp(q,weight)))

func _process_modification_with_delta(delta: float):
	var clip := player.current_animation
	var dt := minf(0.05,delta)
	guard = move_toward(guard, float(clip=="Sword_Idle"),dt*(4.5 if clip=="Sword_Idle" else 12.0))
	sprint = move_toward(sprint,float(clip=="Jog_Fwd"),dt*9.0)
	if guard>0.001:
		var breath := sin(player.current_animation_position*TAU/1.66667)
		twist("spine_02",Basis(Vector3.RIGHT,deg_to_rad(-19+breath*1.6)*guard))
		twist("Head",Basis(Vector3.RIGHT,-.18*guard)*Basis(Vector3.UP,.21*guard))
		aim("lowerarm_l",pose("hand_l").origin-pose("lowerarm_l").origin,Vector3(-.33,.16,.87),guard*.77)
		aim("upperarm_r",pose("lowerarm_r").origin-pose("upperarm_r").origin,Vector3(-.39,-.87,-.21),guard)
		aim("lowerarm_r",pose("hand_r").origin-pose("lowerarm_r").origin,Vector3(-.38,-.65,.67),guard)
		aim("hand_r",pose("hand_r").basis.z,Vector3(-.52,.48+breath*.05,.89),guard)
		for foot in ["foot_l","foot_r"]:
			var rest := get_skeleton().get_bone_global_rest(joints[foot])
			aim(foot,(pose(foot)*rest.affine_inverse()).basis.y,Vector3.UP,guard)
	if sprint>0.001:
		aim("hand_r",pose("hand_r").basis.z,Vector3(-.76,.35,-.5),sprint*.85)
	if clip=="Roll":
		# Keep the edge to the outside while the shoulder is on the floor.
		var f := player.current_animation_position/player.current_animation_length
		var tuck := smoothstep(.08,.26,f)*(1.0-smoothstep(.54,.8,f))
		aim("hand_r",pose("hand_r").basis.z,Vector3(-1,.15,-.23),tuck)
		twist("Head",Basis(Vector3.RIGHT,-.24*tuck))
	# Resolve sole penetration after retargeting, preserving the airborne part
	# of a stride. During the roll the shoulder carries the weight instead.
	if clip!="Roll":
		var ground := 1.
		for side in [-1,1]:
			var key := "foot_l" if side==1 else "foot_r"
			var boot := pose(key)*get_skeleton().get_bone_global_rest(joints[key]).affine_inverse()
			for z in [-.112,.17]:
				var point: Vector3 = boot*Vector3(.082*side,.005,z)
				ground = minf(ground,point.y+.034)
		var pelvis := get_skeleton().find_bone("pelvis")
		var pelvis_pose := get_skeleton().get_bone_global_pose(pelvis)
		var lift := clampf(-ground, -.038 if sprint<.2 else 0.,.069)
		pelvis_pose.origin.y += lift
		get_skeleton().set_bone_global_pose(pelvis,pelvis_pose)
