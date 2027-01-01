extends "res://test_lobby.gd"
## Exercise the real hit regions without touching a player's inventory.
const Gear=preload("res://gear.gd")
var path:="user://gear_test_%d.cfg"%Time.get_ticks_usec()

func check_stats():
	var gear:=Gear.new(path)
	assert(gear.current().cp==800 and gear.worn==Gear.BASE)
	assert(not gear.equip([0]) and not gear.equip([0,0,0,0,0,3]))
	assert(not gear.equip([1.,2,0,0,0,0]))
	assert(Gear.stats([0,0,-1,-1,-1,-1]).hp==552)
	assert(Gear.stats([0,0,0,0,-1,-1]).attack==34)
	assert(Gear.stats([1,1,2,2,0,0]).hp==627)
	var ash:=[0,0,0,0,0,0]
	assert(gear.equip(ash))
	assert(gear.current().recovery[0]==5.)
	assert(gear.equip([0,0,0,0,0,1]))
	assert(gear.current().recovery[0]==6. and gear.current().hp==575 and gear.current().attack==36)
	assert(gear.equip(ash))
	assert(Gear.new(path).current().cp==960 and Gear.new(path).current().recovery[0]==5.)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	for i in 3:
		var slots:=Gear.BASE.duplicate()
		slots.fill(i)
		var stats:=Gear.stats(slots)
		assert(stats.hp==[575,653,525][i] and stats.attack==[37,33,43][i])
		assert(stats.recovery[i]==[5.,6.,10.][i])
		slots[5]=-1
		assert(Gear.stats(slots).recovery==[6.,8.,12.,8.])

func check_mesh(rig:Skeleton3D):
	var mesh:Mesh=rig.get_node("EmberGuard").mesh
	var data:=mesh.surface_get_arrays(0)
	var hand:=rig.find_bone("hand_r")
	var inverse:=rig.get_bone_global_rest(hand).affine_inverse()
	var length:=0.
	# The tip must be weighted to the same hand as the grip and slash.
	for i in data[Mesh.ARRAY_VERTEX].size():
		if data[Mesh.ARRAY_BONES][4*i]!=hand: continue
		var local:Vector3=inverse*data[Mesh.ARRAY_VERTEX][i]
		length=maxf(length,local.z)
	assert(is_equal_approx(length,1.171))

func run():
	check_stats()
	var lobby=load("res://lobby.tscn").instantiate()
	lobby.champion.gear=Gear.new(path)
	root.add_child(lobby)
	await process_frame
	await process_frame
	await click(lobby,"Menü")
	await click(lobby,"Envanter")
	rotate_guard(lobby)
	for i in 3:
		for j in 6:
			await click(lobby,"Parça/%d/%d"%[i,j])
			assert(lobby.armory.draft[j]==i and lobby.armory.draft.count(-1)==5)
			assert(lobby.champion.gear.worn==Gear.BASE)
			if j==5: check_mesh(lobby.champion.rig)
		await click(lobby,"Set/%d"%i)
		assert(lobby.armory.draft.count(i)==6)
		await click(lobby,"Vazgeç")
	assert(not FileAccess.file_exists(path))
	await click(lobby,"Set/2")
	await click(lobby,"Kuşan")
	assert(Gear.new(path).worn.count(2)==6)
	await click(lobby,"Çıkar/Set")
	assert(lobby.armory.draft==Gear.BASE and lobby.armory.lost_bonuses()==Gear.TRAITS[2])
	await click(lobby,"Vazgeç")
	await click(lobby,"Yuva/5")
	await click(lobby,"Parça/1/5")
	assert(lobby.armory.lost_bonuses()==[Gear.TRAITS[2][2]])
	await click(lobby,"Envanter")
	await click(lobby,"Kuşan")
	assert(Gear.new(path).worn==[2,2,2,2,2,1])
	await click(lobby,"Çıkar")
	await click(lobby,"Kuşan")
	assert(Gear.new(path).worn==[2,2,2,2,2,-1])
	await click(lobby,"Set/0")
	await click(lobby,"Geri")
	assert(lobby.armory==null and not lobby.champion.fitting)
	await click(lobby,"Ekipman")
	assert(lobby.armory.by_slot and lobby.armory.draft==[2,2,2,2,2,-1])
	await click(lobby,"Geri")
	await click(lobby,"Karakter")
	assert(lobby.preview.gear.worn==Gear.new(path).worn)
	lobby.queue_free()
	await process_frame
	print("PASS 18 pieces, hand sockets, 3 sets, compare, preview, cancel, remove, reload, profile")
	for i in 3:
		var slots:=Gear.BASE.duplicate()
		slots.fill(i)
		assert(Gear.new(path).equip(slots))
		var scene=load("res://bridge/bridge.tscn" if i==1 else "res://arena.tscn").instantiate()
		scene.equipment=Gear.new(path)
		root.add_child(scene)
		scene.set_physics_process(false)
		scene.effects_enabled=false
		var stats:=Gear.stats(slots)
		assert(scene.max_hp==stats.hp and scene.hp==stats.hp)
		if scene.run: assert(scene.run.health==stats.hp and scene.run.max_hp==stats.hp)
		var target=scene.foes[0]
		target.position=scene.body.position+scene.hero.basis.z
		var old:int=target.hp
		scene.sweep(1.5,.5,30)
		assert(target.hp==old-stats.attack)
		scene.cast(i)
		assert(scene.skill_wait[i]==stats.recovery[i])
		scene.queue_free()
		await process_frame
	var bad:=ConfigFile.new()
	bad.set_value("gear","version",1)
	bad.set_value("gear","slots",[42])
	assert(bad.save(path)==OK)
	assert(not Gear.new(path).equip(Gear.BASE))
	assert(not Gear.new(path).readable)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PASS live HP, damage and cooldowns across both stages, corrupt save protected")
	quit()
