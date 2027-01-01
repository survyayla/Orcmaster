extends SceneTree
## Render the actual armor at rest into a 6 x 4 transparent icon atlas.
## Run with a graphics display: godot -s bake_gear.gd
const Kit=preload("res://equipment_mesh.gd")
const Gear=preload("res://gear.gd")

func _init():
	bake.call_deferred()

func piece(rig:Skeleton3D,style:int,slot:int)->MeshInstance3D:
	var kit:=Kit.new([style,style,style,style,style,style])
	kit.sk=rig
	kit.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	kit.select(slot)
	var tilt:=Basis.IDENTITY
	match slot:
		0:
			kit.helm()
			if style>=0: kit.crown()
			tilt=Basis(Vector3.RIGHT,.23)*Basis(Vector3.UP,-.38)
		1:
			kit.torso()
			if style>=0: kit.breast()
			tilt=Basis(Vector3.RIGHT,.16)*Basis(Vector3.UP,.18)
		2:
			kit.arm(1,"_l")
			if style>=0: kit.vambrace(1,"_l")
			tilt=Basis(Vector3.BACK,-.96)
		3:
			for s in [-1,1]:
				var suffix:="_l" if s==1 else "_r"
				kit.leg(s,suffix)
				if style>=0: kit.tasset(s,suffix)
			tilt=Basis(Vector3.RIGHT,.16)*Basis(Vector3.UP,-.27)
		4:
			kit.boot(1,"_l")
			if style>=0: kit.greave(1,"_l")
			tilt=Basis(Vector3.RIGHT,.23)*Basis(Vector3.UP,.96)
		5:
			if style<0: kit.blade()
			else: kit.sword()
			tilt=Basis(Vector3.BACK,-PI/4.)*kit.frame.basis.inverse()
	var node:=MeshInstance3D.new()
	node.mesh=kit.st.commit()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://armor.gdshader")
	node.material_override=mat
	var points:PackedVector3Array=node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var bounds:=AABB(tilt*points[0],Vector3.ZERO)
	for p in points: bounds=bounds.expand(tilt*p)
	var ratio:=.94/maxf(bounds.size.x,bounds.size.y)
	node.basis=tilt.scaled(Vector3.ONE*ratio)
	node.position=Vector3(slot-2.5,.5-style,0)-bounds.get_center()*ratio
	return node

func bake():
	var view:=SubViewport.new()
	view.size=Vector2i(1536,1024)
	view.transparent_bg=true
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var hero=preload("res://art/Male.glb").instantiate()
	var rig=hero.get_node("Armature/Skeleton3D")
	for i in range(-1,3):
		for j in 6:
			view.add_child(piece(rig,i,j))
	hero.free()
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=4.
	camera.position.z=5.
	view.add_child(camera)
	for i in 2:
		var sun:=DirectionalLight3D.new()
		sun.rotation_degrees=Vector3(-30,-36,0) if i==0 else Vector3(12,53,0)
		sun.light_energy=1.62 if i==0 else 1.05
		sun.light_color=Color("fff2d7" if i==0 else "93afff")
		view.add_child(sun)
	await process_frame
	await RenderingServer.frame_post_draw
	var error:=view.get_texture().get_image().save_png("res://ui/gear.png")
	quit(error)
