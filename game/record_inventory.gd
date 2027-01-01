extends SceneTree
## godot --audio-driver Dummy --write-movie ../Envanter.avi --fixed-fps 24 -s record_inventory.gd
var menu
var frame:=-1
func _initialize():
	start.call_deferred()

func start():
	menu=load("res://lobby.tscn").instantiate()
	menu.champion.gear=preload("res://gear.gd").new("user://demo_gear_%d.cfg"%Time.get_ticks_usec())
	menu.bridge_save=menu.Progress.new("user://demo_wallet_%d.cfg"%Time.get_ticks_usec())
	root.add_child(menu)
	frame=0

func _process(_dt):
	if frame<0: return false
	if frame%48==0: print("frame ",frame)
	match frame:
		2: menu.act("Menü")
		24: menu.act("Envanter")
		52: menu.act("Set/0")
		108: menu.act("Set/1")
		192: menu.act("Set/2")
		232: menu.act("Kuşan")
		256: menu.act("Yuva/5")
		283: menu.act("Parça/1/5")
		325: menu.act("Kuşan")
		352: menu.back()
		357: menu.back()
		408:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(menu.champion.gear.path))
			quit()
	if frame>=60 and frame<=103:
		menu.champion.facing=menu.champion.REST-.56*sin(PI*(frame-60)/43.)
	if frame>=115 and frame<=181:
		menu.champion.facing=menu.champion.REST-TAU*smoothstep(115.,181.,frame)
	if frame>365:
		menu.champion.facing=menu.champion.REST-.41*smoothstep(365.,401.,frame)
	frame+=1
	return false
