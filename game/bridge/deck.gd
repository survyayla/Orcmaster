extends "res://citadel.gd"
## The stone guardians and the gameplay obstacles use the same coordinates.
const POSTS: Array[Vector3] = [
	Vector3(-2.25,0,1.25), Vector3(2.25,0,-1.25),
	Vector3(-2.75,0,-18), Vector3(1.85,0,-14),
	Vector3(-1.8,0,-32), Vector3(1.8,0,-32),
	Vector3(-2.2,0,-45), Vector3(2.2,0,-50.5)
]
const SPAN := 16.
var gates: Array[MeshInstance3D] = []
var statues: Array[MeshInstance3D] = []
const RADIUS := .83
const EDGE := 5.15

static func clear_path(a: Vector3, b: Vector3, margin:=0.) -> bool:
	if a.is_equal_approx(b): return true
	for post in POSTS:
		var closest := Geometry3D.get_closest_point_to_segment(post,a,b)
		if closest.distance_to(post)<RADIUS+margin:
			return false
	return true

static func on_deck(point: Vector3, margin:=.37) -> Vector3:
	var v := point.clamp(Vector3(-EDGE+margin,0,-56),Vector3(EDGE-margin,0,8))
	for post in POSTS:
		if v.distance_to(post)<RADIUS+margin:
			var normal: Vector3 = post.direction_to(v) if v!=post else Vector3.BACK
			v = post+normal*(RADIUS+margin)
	return v

func _ready():
	super._ready()
	# The last batched mesh is the static bridge and skyline.
	var shell:=get_child(-1) as MeshInstance3D
	shell.material_override.shader=preload("basalt.gdshader")
	for node in get_children():
		if node is WorldEnvironment:
			node.environment.fog_light_color=Color("41446a")
			node.environment.ambient_light_energy=.38
			node.environment.fog_depth_end=39.
		elif node is DirectionalLight3D and node.shadow_enabled:
			node.light_color=Color("ffe7cc")

func build_floor():
	var surface := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(10.6,68)
	surface.position.z=-24.
	surface.mesh = plane
	var mat := ShaderMaterial.new()
	mat.shader = preload("deck.gdshader")
	mat.set_shader_parameter("grain",texture)
	surface.material_override = mat
	add_child(surface)
	var ash := MeshInstance3D.new()
	var under := PlaneMesh.new()
	under.size = Vector2(76,112)
	ash.position.z=-24.
	ash.mesh = under
	ash.position.y = -4.6
	var haze := ShaderMaterial.new()
	haze.shader = preload("ash.gdshader")
	haze.set_shader_parameter("grain",texture)
	ash.material_override = haze
	add_child(ash)

func distant_roofs():
	# In the square courtyard the northern skyline was 22–43 metres away.
	# Here the forward vanishing point belongs beyond the fourth span.
	var saved:=basis_local
	var forward:=basis_local.basis*Vector3.FORWARD
	basis_local.origin.z=-24.+24.*forward.z
	super.distant_roofs()
	basis_local=saved

func arcade(index:int):
	var original := basis_local
	if index%2==0:
		if index==0:
			basis_local.origin.z=-48.
		super.arcade(index)
		basis_local=original
		if index==0:
			for i in 3:
				arch(-8.-i*SPAN,i)
		return
	for i in 4:
		basis_local=original
		basis_local.origin.z=-SPAN*i
		rail(i)
		var id := 2*i+(0 if index==1 else 1)
		var statue := SurfaceTool.new()
		statue.begin(Mesh.PRIMITIVE_TRIANGLES)
		var saved := batch
		batch=statue
		basis_local=Transform3D(Basis(Vector3.UP,PI-.42 if index==1 else .42),POSTS[id])
		guardian()
		batch=saved
		if statues.is_empty(): statues.resize(POSTS.size())
		statues[id]=piece(statue)
	basis_local=original

func piece(part:SurfaceTool) -> MeshInstance3D:
	part.index()
	var obj:=MeshInstance3D.new()
	obj.mesh=part.commit()
	var material:=ShaderMaterial.new()
	material.shader=preload("basalt.gdshader")
	material.set_shader_parameter("grain",texture)
	obj.material_override=material
	add_child(obj)
	return obj

func arch(z:float,stage:int):
	# Gold-tipped iron grate slides into the arch after each pair of waves.
	var c:=Vector3(0,0,z)
	for side in [-1.,1.]:
		var p:Vector3=c+Vector3.RIGHT*4.85*side
		lathe(p,[[-4.,1.1],[0.,1.],[.31,1.],[.47,.8],[.65,.67],[4.4,.61],[4.59,.78],[4.86,.81],[5.01,.6],[6.7,.56],[7.,.78],[9.7,0.]],[WALL,RIM,TRIM,RIM,WALL,TRIM,PILLAR,RIM,WALL,TRIM,SHADOW],8)
		for k in range(3):
			var ledge:=p+Vector3(0,1.1+k*1.1,.64)
			box(ledge,Vector3(.085,.75,.15),GLASS)
		banner(p+Vector3(-.86*side,4.8,.38))
		for j in 2:
			var q:=p+Vector3(side*(1.6+j*2.4),0,0)
			lathe(q,[[-6,1.6],[2+j*2,1.4],[2.4+j*2,1.2],[4.2+j*2,1.1],[4.6+j*2,1.3],[4.8+j*2,0]],[WALL,TRIM,PILLAR,TRIM,GLASS],8)
	for i in 3:
		ogive(0,z+i*.22,4.31,4.83-i*.11,3.4-i*.18,.64-i*.23,.74-i*.21,[WALL,RIM,TRIM][i])
	for i in range(-6,7):
		var top:=7.26-absf(i)*.41
		box(c+Vector3(.68*i,(top+4.33)/2.,0),Vector3(.067,top-4.33,.09),METAL)
	box(c+Vector3.UP*4.4,Vector3(9.6,.2,.5),TRIM)
	for i in stage+1:
		var p:=c+Vector3((i-stage*.5)*.75,4.89,.44)
		box(p,Vector3(.59,.59,.24),METAL,Basis(Vector3.BACK,PI/4))
		box(p+Vector3.BACK*.15,Vector3(.39,.39,.09),GLASS,Basis(Vector3.BACK,PI/4))
	var saved:=batch
	batch=SurfaceTool.new()
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(-12,13):
		var p:=c+Vector3.RIGHT*i*.36
		box(p+Vector3.UP*2.38,Vector3(.11,4.3,.16),METAL)
		lathe(p,[[0,0],[.36,.144],[.48,.068]],[TRIM,SHADOW],5)
	for y in [.75,2.7,4.]:
		box(c+Vector3.UP*y,Vector3(9.,.16,.19),PILLAR)
		for j in range(-6,7):
			box(c+Vector3(j*.72,y,.1),Vector3(.095,.095,.06),TRIM,Basis(Vector3.BACK,PI/4))
	gates.append(piece(batch))
	batch=saved

func lift(id:int):
	create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).tween_property(gates[id],"position:y",5.1,1.1)

func rail(stage:int):
	# In the rotated local frame each railing runs along X.
	box(Vector3(0,-.58,-4.8),Vector3(16,1.,1.2),WALL)
	for i in range(-4,4):
		var x := 2.*i+1.
		box(Vector3(x,-.14,-5.43),Vector3(1.94,.26,.62),GLASS)
		box(Vector3(x,.082,-5.18),Vector3(2,.17,.32),PILLAR)
		box(Vector3(x,.92,-5.18),Vector3(2,.09,.13),TRIM)
		for j in 7:
			var p := Vector3(x+(j-3)*.26,0,-5.18)
			lathe(p,[[.12,.052],[.81,.039],[.91,.074],[1.01,.062],[1.17,0]],[METAL,TRIM,METAL],6)
			box(p+Vector3(0,-.02,-.37),Vector3(.09,.08,1.),METAL)
		lathe(Vector3(x-1,0,-5.18),[[-2,.39],[0,.28],[.2,.24],[1.16,.18],[1.24,.26],[1.5,0]],[PILLAR,RIM,WALL,TRIM,PILLAR],8)
		if i in [-2,2]:
			brazier(Vector3(x-1,.14,-5.8))
		ogive(x,-13.4,-2.7,1.,4.8,.35,1.2,WALL)
		box(Vector3(x,0,-14),Vector3(.12,5,.28),GLASS)
		if i%2==0:
			lathe(Vector3(x,-5,-16),[[0,1.6],[10,1.],[10.4,1.15],[10.7,1.],[12,1.],[12.2,0]],[WALL,TRIM,SHADOW,WALL,GLASS],9)
	if stage%2:
		# Drooping chains along the outer blast furnaces.
		for i in range(-10,11):
			var k:=i*.8
			var p:=Vector3(k,2.4+.059*k*k,-8.6)
			box(p,Vector3(.89,.13,.1),METAL,Basis(Vector3.BACK,atan(.118*k)))
			if i%5==0:
				lathe(p,[[0,.087],[.25,.13],[.34,.21],[.79,.13],[1.,0]],[METAL,TRIM,GLASS,TRIM],6)

func brazier(p:Vector3):
	super.brazier(p)
	var lamp:=MeshInstance3D.new()
	var halo:=QuadMesh.new()
	halo.size=Vector2.ONE*5.1
	lamp.mesh=halo
	var mat:=ShaderMaterial.new()
	mat.shader=preload("glow.gdshader")
	lamp.material_override=mat
	lamp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp.position=basis_local*(p+Vector3.UP*1.76)
	add_child(lamp)

func guardian():
	lathe(Vector3.ZERO,[[0,.84],[.17,.84],[.23,.75],[.3,.73],[.44,.79],[.52,.61],[1.48,.48],[1.91,.66],[2.23,.58],[2.52,.28],[2.58,0]],[WALL,TRIM,RIM,METAL,PILLAR,WALL,RIM,PILLAR,WALL,RIM],8)
	# Hood, recessed face, crossed stone gauntlets and a long bronze sword.
	lathe(Vector3(0,0,.39),[[1.78,0],[1.91,.35],[2.37,.41],[2.62,.31],[2.81,0]],[SHADOW,PILLAR,RIM,PILLAR],8)
	box(Vector3(0,2.17,.743),Vector3(.38,.38,.11),SHADOW)
	for side in [-1.,1.]:
		box(Vector3(.082*side,2.21,.802),Vector3(.10,.034,.018),GLASS,Basis(Vector3.BACK,side*.23))
		var p := Vector3(.5*side,0,.2)
		lathe(p,[[.55,.13],[1.52,.23],[1.72,.32],[1.84,.33],[2.09,.3],[2.26,0]],[WALL,METAL,TRIM,RIM,PILLAR],7)
		beam(Vector3(.54*side,1.42,.48),Vector3(.08*side,1.68,.62),.27,.33,PILLAR)
		box(Vector3(.13*side,1.67,.73),Vector3(.22,.27,.23),RIM)
		beam(Vector3(.14*side,2.39,.74),Vector3(.4*side,2.03,.66),.09,.14,TRIM)
	lathe(Vector3(0,0,.79),[[.24,0],[1.39,.105],[1.47,.15],[1.57,.034],[1.82,.049],[1.91,.091],[2.,0]],[RIM,TRIM,METAL,TRIM,METAL,TRIM],5)
	box(Vector3(0,1.44,.8),Vector3(.71,.071,.1),TRIM)
