extends Node3D
## Soft ambient contact shadows follow the soles, including in the shadow of
## the arcades. Fade during jumps and never project the full body onto a boot.
var rig: Skeleton3D
var boots: Array[MeshInstance3D] = []
var bones: Array[int] = []

func setup(sk:Skeleton3D):
	rig = sk
	for key in ["foot_l","foot_r"]:
		var footprint := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(.52,.68)
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://contact.gdshader")
		footprint.material_override = mat
		footprint.mesh = plane
		footprint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(footprint)
		boots.append(footprint)
		bones.append(sk.find_bone(key))
	rig.skeleton_updated.connect(project_soles)

func project_soles():
	if not is_inside_tree() or not rig.is_inside_tree():
		return
	for i in boots.size():
		var foot := rig.global_transform*rig.get_bone_global_pose(bones[i])
		var forward := (foot*rig.get_bone_global_rest(bones[i]).affine_inverse()).basis.z
		var pos := foot.origin + forward*.075
		boots[i].rotation.y = atan2(forward.x,forward.z)
		boots[i].position = Vector3(pos.x,.003,pos.z)
		boots[i].material_override.set_shader_parameter("pressure",1.-smoothstep(.075,.45,pos.y))
