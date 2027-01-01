extends SceneTree
## godot --write-movie ../Kamp.avi --fixed-fps 24 -s record_camp.gd
var menu
var frame:=-1
func _initialize():
	start.call_deferred()
func start():
	menu=load("res://lobby.tscn").instantiate()
	root.add_child(menu)
	frame=0
func _process(_dt):
	if frame<0: return false
	if frame%48==0: print("frame ",frame)
	if frame>32 and frame<=156:
		menu.champion.facing=menu.champion.REST-TAU*smoothstep(32.,156.,frame)
	match frame:
		171: menu.act("Menü")
		221: menu.act("Karakter")
		247: menu.act("Odak")
		285: menu.back()
		290: menu.back()
		314: quit()
	if frame>=259 and frame<=284:
		menu.preview.angle+=.013
	frame+=1
	return false
