extends RefCounted
## The camp portrait and the arena use the same skeleton, equipment and posture.
static func equip(hero: Node3D, player: AnimationPlayer) -> Skeleton3D:
	hero.add_child(player)
	player.add_animation_library("", preload("res://art/warrior.res"))
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.play("Sword_Idle")
	var rig: Skeleton3D = hero.get_node("Armature/Skeleton3D")
	preload("res://armor.gd").new().build(rig)
	var stance := preload("res://guard.gd").new()
	stance.player = player
	rig.add_child(stance)
	var mantle := preload("res://mantle.gd").new()
	hero.add_child(mantle)
	mantle.setup(rig,player)
	hero.position.y = .034
	return rig
