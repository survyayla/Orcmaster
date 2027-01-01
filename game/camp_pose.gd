extends "res://guard.gd"
## A relaxed free hand and a raised blade for the camp portrait only.
func _ready():
	super._ready()
	for key in ["thigh_l","thigh_r","calf_l","calf_r"]:
		joints[key]=get_skeleton().find_bone(key)

func _process_modification_with_delta(_dt:float):
	var breath:=sin(player.current_animation_position*TAU/1.66667)
	for side in [-1,1]:
		var suffix:="_l" if side>0 else "_r"
		var thigh:="thigh"+suffix
		var calf:="calf"+suffix
		aim(thigh,pose(calf).origin-pose(thigh).origin,Vector3(.25*side,-1.,.1*side),.95)
		aim(calf,pose("foot"+suffix).origin-pose(calf).origin,Vector3(.12*side,-1.,-.078),.96)
	aim("upperarm_l",pose("lowerarm_l").origin-pose("upperarm_l").origin,Vector3(.36,-.95,-.18),.95)
	aim("lowerarm_l",pose("hand_l").origin-pose("lowerarm_l").origin,Vector3(.045,-.94,.28),.96)
	aim("upperarm_r",pose("lowerarm_r").origin-pose("upperarm_r").origin,Vector3(-.62,-.82,-.21),.86)
	aim("lowerarm_r",pose("hand_r").origin-pose("lowerarm_r").origin,Vector3(-.22,-.8,.75),.91)
	aim("hand_r",pose("hand_r").basis.z,Vector3(-.415,.83+.025*breath,-.24),.998)
	twist("Head",Basis(Vector3.RIGHT,-.082)*Basis(Vector3.UP,.14))
