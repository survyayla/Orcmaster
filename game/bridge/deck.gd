extends "res://citadel.gd"
## The stone guardians and the gameplay obstacles use the same coordinates.
const POSTS: Array[Vector3] = [
	Vector3(-2.25,0,1.25), Vector3(2.25,0,-1.25),
	Vector3(-2.75,0,-18), Vector3(1.85,0,-14),
	Vector3(-1.8,0,-32), Vector3(1.8,0,-32),
	Vector3(-2.2,0,-45), Vector3(2.2,0,-50.5)
]
const SPAN := 16.
var air:Environment
var standard:ShaderMaterial
var firelight:Array[OmniLight3D]=[]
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
	shell.material_override=stonework()
	fire_material.shader=preload("ember.gdshader")
	fire_material.set_shader_parameter("smoke",texture)
	for node in get_children():
		if node is WorldEnvironment:
			air=node.environment
			node.environment.ambient_light_energy=.45
			node.environment.fog_depth_end=35.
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
	mat.set_shader_parameter("slabs",preload("materials/stone_floor_Diffuse.jpg"))
	mat.set_shader_parameter("relief",preload("materials/stone_floor_nor_gl.jpg"))
	mat.set_shader_parameter("finish",preload("materials/stone_floor_arm.jpg"))
	var anchors:=PackedVector2Array()
	for post in POSTS:
		anchors.append(Vector2(post.x,post.z-surface.position.z))
	mat.set_shader_parameter("posts",anchors)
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
		basis_local=Transform3D(Basis(Vector3.UP,.42 if index==1 else -.42),POSTS[id])
		guardian()
		batch=saved
		if statues.is_empty(): statues.resize(POSTS.size())
		statues[id]=piece(statue)
	basis_local=original

func piece(part:SurfaceTool) -> MeshInstance3D:
	part.index()
	var obj:=MeshInstance3D.new()
	obj.mesh=part.commit()
	obj.material_override=stonework()
	add_child(obj)
	return obj

func stonework() -> ShaderMaterial:
	var material:=ShaderMaterial.new()
	material.shader=preload("basalt.gdshader")
	material.set_shader_parameter("grain",texture)
	material.set_shader_parameter("masonry",preload("materials/medieval_blocks_05_Diffuse.jpg"))
	material.set_shader_parameter("stone_bump",preload("materials/medieval_blocks_05_nor_gl.jpg"))
	material.set_shader_parameter("oxide",preload("materials/rusty_metal_02_Diffuse.jpg"))
	material.set_shader_parameter("iron_bump",preload("materials/rusty_metal_02_nor_gl.jpg"))
	return material

func arch(z:float,stage:int):
	# Gold-tipped iron grate slides into the arch after each pair of waves.
	var c:=Vector3(0,0,z)
	for side in [-1.,1.]:
		var p:Vector3=c+Vector3.RIGHT*4.85*side
		lathe(p,[[-4.,1.1],[0.,1.],[.31,1.],[.47,.8],[.65,.67],[4.4,.61],[4.59,.78],[4.86,.81],[5.01,.6],[6.7,.56],[7.,.78],[9.7,0.]],[WALL,RIM,TRIM,RIM,WALL,TRIM,PILLAR,RIM,WALL,TRIM,SHADOW],8)
		for k in range(3):
			var ledge:=p+Vector3(0,1.1+k*1.1,.64)
			box(ledge,Vector3(.085,.75,.15),GLASS)
		banner(p+Vector3(-.96*side,4.33,.51))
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
	seal(c+Vector3(0,2.32,.174),stage)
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
	if stage==1:
		chains()
	elif stage==2:
		for x in [-3.5,3.5]:
			foundry(x)
	elif stage==3:
		for i in range(-10,11):
			var k:=i*.8
			var p:=Vector3(k,2.4+.059*k*k,-8.6)
			box(p,Vector3(.89,.13,.1),METAL,Basis(Vector3.BACK,atan(.118*k)))
			if i%5==0:
				lathe(p,[[0,.087],[.25,.13],[.34,.21],[.79,.13],[1.,0]],[METAL,TRIM,GLASS,TRIM],6)

func brazier(p:Vector3):
	super.brazier(p)
	halo_at(p+Vector3.UP*1.76,5.1,.6)

func foundry(x:float):
	# Two pouring channels in a bastion beyond the rail. Nothing enters the walkable lane.
	var p:=Vector3(x,0,-10.7)
	lathe(p,[[-7.,2.16],[1.92,2.16],[2.14,2.34],[2.36,2.34],[2.61,2.07],[5.4,1.93],[5.55,2.28],[5.88,2.28],[6.27,1.71],[9.13,1.68],[9.38,1.86],[9.55,0]],[WALL,TRIM,METAL,RIM,WALL,TRIM,PILLAR,METAL,WALL,TRIM,GLASS],16)
	for k in range(-3,4):
		var a:=k*PI/8.
		var axis:=Vector3(sin(a),0,cos(a))
		var rot:=Basis(Vector3.UP,a)
		box(p+axis*2.02+Vector3.UP*4.,Vector3(.66,2.35,.18),METAL,rot)
		box(p+axis*2.13+Vector3.UP*4.,Vector3(.39,2.14,.09),GLASS,rot)
		box(p+axis*2.16+Vector3.UP*4.,Vector3(.069,2.19,.11),SHADOW,rot)
	for side in [-1.,1.]:
		var outlet:=p+Vector3(.789*side,2.11,2.32)
		box(outlet,Vector3(1.35,.55,1.03),METAL)
		box(outlet+Vector3.BACK*.486,Vector3(1.13,.45,.142),TRIM)
		box(outlet+Vector3.BACK*.578,Vector3(.989,.354,.13),SHADOW)
		var lava:=MeshInstance3D.new()
		var sheet:=QuadMesh.new()
		sheet.size=Vector2(.895,7.43)
		lava.mesh=sheet
		lava.transform=basis_local*Transform3D(Basis.IDENTITY,outlet+Vector3(0,-3.584,.663))
		var heat:=ShaderMaterial.new()
		heat.shader=preload("molten.gdshader")
		heat.set_shader_parameter("grain",texture)
		lava.material_override=heat
		lava.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(lava)
		halo_at(outlet+Vector3(0,-1.64,1.),6.6,1.16)
		halo_at(outlet+Vector3(0,1.62,.31),5.,.79)

func chains():
	# Interleaved links slope along a pair of catenary-like curves.
	for row in 2:
		for i in range(-20,21):
			var x:=i*.39
			var q:=Vector3(x,1.92+row*1.16+.056*x*x,-7.32-row*1.06)
			if i%2==0:
				bezel(q,.247,.11,METAL,8)
			else:
				box(q,Vector3(.55,.088,.117),TRIM if row==0 else METAL,Basis(Vector3.BACK,atan(.112*x)))
			if i%10==0 and row==0:
				lathe(q,[[-1.064,0],[-.73,.253],[-.62,.218],[-.28,.218],[-.184,.276],[0.,.057]],[METAL,TRIM,GLASS,TRIM,METAL],8)
				halo_at(q-Vector3.UP*.44,2.57,.77)

func halo_at(point:Vector3,width:float,energy:float):
	var lamp:=MeshInstance3D.new()
	var halo:=QuadMesh.new()
	halo.size=Vector2.ONE*width
	lamp.mesh=halo
	var mat:=ShaderMaterial.new()
	mat.shader=preload("glow.gdshader")
	mat.set_shader_parameter("energy",energy)
	lamp.material_override=mat
	lamp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp.position=basis_local*point
	add_child(lamp)

# A polygonal nimbus with a bright inner bevel. Built into the parent batch.
func bezel(p:Vector3, radius:float, width:float, col:String, sides:=20):
	for i in sides:
		var dir:=Vector2.from_angle(TAU*i/sides)
		var step_dir:=Vector2.from_angle(TAU*(i+1)/sides)
		var a:=Vector3(dir.x,dir.y,0)
		var b:=Vector3(step_dir.x,step_dir.y,0)
		var inner:=radius-width
		var lip:=Vector3.BACK*width*.56
		quad(p+a*radius,p+b*radius,p+b*inner+lip,p+a*inner+lip,col)
		quad(p+a*inner+lip,p+b*inner+lip,p+b*inner,p+a*inner,METAL)

func seal(c:Vector3,stage:int):
	# A different set of lit stones counts the gates.
	var count:=6+stage*2
	for i in count:
		var a:=TAU*i/count
		var axis:=Vector3(sin(a),cos(a),0)
		var crossbar:=Vector3(axis.y,-axis.x,0)
		var hub:=c+axis*.68
		var peak:=c+axis*(1.39 if i%2==0 else 1.13)
		tri(hub-crossbar*.126,peak,hub+Vector3.BACK*.155,TRIM)
		tri(hub+Vector3.BACK*.155,peak,hub+crossbar*.126,METAL)
		box(hub,Vector3(.135,.135,.08),GLASS if i%2==0 else TRIM,Basis(Vector3.BACK,PI/4.))
	bezel(c,.858,.058,TRIM,32)
	bezel(c,.776,.08,METAL,32)
	bezel(c,.633,.032,TRIM,32)
	for i in 8:
		var axis:=Vector3(sin(i*PI/4),cos(i*PI/4),0)
		beam(c,c+axis*.64,.06,.078,TRIM)
	box(c,Vector3(.662,.662,.103),METAL,Basis(Vector3.BACK,PI/4))
	box(c+Vector3.BACK*.064,Vector3(.526,.526,.08),TRIM,Basis(Vector3.BACK,PI/4))
	box(c+Vector3.BACK*.126,Vector3(.424,.424,.071),SHADOW,Basis(Vector3.BACK,PI/4))
	for j in stage+1:
		box(c+Vector3((j-stage*.5)*.114,0,.18),Vector3(.042,.226,.05),GLASS)

func guardian():
	lathe(Vector3.ZERO,[[0,.84],[.12,.84],[.16,.79],[.19,.73],[.32,.73],[.358,.79],[.39,.78],[.45,.655],[.55,.635],[1.48,.45],[1.93,.584],[2.16,.53],[2.3,.32],[2.32,0]],[WALL,TRIM,SHADOW,METAL,TRIM,RIM,METAL,PILLAR,WALL,RIM,PILLAR,WALL,RIM],12)
	for i in 12:
		var a:=i*TAU/12.
		var axis:=Vector3(sin(a),0,cos(a))
		var rot:=Basis(Vector3.UP,a)
		box(axis*.72+Vector3.UP*.254,Vector3(.074,.074,.048),TRIM,rot*Basis(Vector3.BACK,PI/4))
		# Long folded stone tassets, cinched under the breastplate.
		var edge:=Vector3(axis.z,0,-axis.x)
		var hem:=axis*.614+Vector3.UP*.485
		var belt:=axis*.44+Vector3.UP*1.38
		quad(hem-edge*.144,belt-edge*.114,belt+axis*.06,hem+axis*.085,PILLAR)
		quad(hem+axis*.085,belt+axis*.06,belt+edge*.114,hem+edge*.144,WALL)
		tri(hem-edge*.144,hem+axis*.089,hem+edge*.144+Vector3.UP*.085,TRIM)
	lathe(Vector3.ZERO,[[1.28,.524],[1.324,.526],[1.39,.529],[1.43,.536]],[TRIM,METAL,TRIM],12)
	# Sun blades rise behind the helmet.
	var crest:=Vector3(0,2.21,.104)
	bezel(crest,.681,.066,TRIM,24)
	bezel(crest,.574,.026,METAL,24)
	for i in range(-4,5):
		var a:=i*PI/9.
		var axis:=Vector3(sin(a),cos(a),0)
		var edge:=Vector3(axis.y,-axis.x,0)*.098
		var root:=crest+axis*.611
		var tip:=crest+axis*(.906 if i%2==0 else .742)
		tri(root-edge,tip,root+Vector3.BACK*.094,TRIM)
		tri(root+Vector3.BACK*.094,tip,root+edge,METAL)
	lathe(Vector3(0,0,.32),[[1.92,.22],[2.02,.392],[2.14,.388],[2.45,.394],[2.596,.318],[2.71,.167],[2.769,0]],[METAL,PILLAR,SHADOW,WALL,RIM,TRIM],12)
	for side in [-1.,1.]:
		var s:float=side
		var chin:=Vector3(0,1.977,.721)
		var cheek:=Vector3(s*.31,2.207,.689)
		var nose:=Vector3(0,2.191,.823)
		tri(chin,cheek,nose,METAL if s>0 else TRIM)
		tri(cheek,Vector3(.35*s,2.013,.486),chin,WALL)
		tri(nose,Vector3(.3*s,2.438,.686),cheek,SHADOW)
		tri(nose,Vector3(0,2.384,.811),Vector3(.3*s,2.438,.686),SHADOW)
		tri(Vector3(.041*s,2.274,.817),Vector3(.052*s,2.222,.817),Vector3(.221*s,2.341,.757),GLASS)
		tri(Vector3(0,2.292,.856),Vector3(0,2.496,.802),Vector3(.373*s,2.482,.632),TRIM)
		tri(Vector3(0,2.496,.802),Vector3(0,2.817,.46),Vector3(.373*s,2.482,.632),PILLAR)
		beam(Vector3(.36*s,2.47,.628),Vector3(.32*s,2.087,.648),.052,.088,TRIM)
		# Layered pauldrons, gorget and articulated fingers.
		var p:=Vector3(.552*s,0,.177)
		lathe(p,[[.97,.109],[1.39,.198],[1.56,.235],[1.61,.285],[1.754,.26],[1.79,.32],[1.942,.312],[1.968,.352],[2.017,.347],[2.211,.234],[2.294,.095],[2.46,0]],[WALL,PILLAR,TRIM,METAL,TRIM,WALL,TRIM,METAL,RIM,PILLAR,TRIM],10)
		for j in range(3):
			box(p+Vector3((j-1)*.143,1.863,.302-.039*absf(j-1)),Vector3(.057,.057,.049),TRIM,Basis(Vector3.BACK,PI/4))
		beam(Vector3(.57*s,1.42,.499),Vector3(.105*s,1.705,.622),.263,.296,PILLAR)
		beam(Vector3(.442*s,1.328,.655),Vector3(.227*s,1.675,.655),.056,.092,TRIM)
		for i in 3:
			box(Vector3(.135*s,1.609+.082*i,.757),Vector3(.178,.073,.175),METAL,Basis(Vector3.BACK,.124*s))
		beam(Vector3(.22*s,1.466,.796),Vector3(.44*s,1.376,.796),.069,.098,TRIM)
		# Faceted double-edged blade, tapering to the plinth.
		tri(Vector3(0,.31,.799),Vector3(0,1.479,.889),Vector3(.13*s,1.47,.799),TRIM if s>0 else RIM)
	box(Vector3(0,1.46,.799),Vector3(.536,.078,.101),TRIM)
	box(Vector3(0,1.46,.891),Vector3(.137,.137,.074),METAL,Basis(Vector3.BACK,PI/4))
	box(Vector3(0,1.46,.939),Vector3(.084,.084,.045),GLASS,Basis(Vector3.BACK,PI/4))
	lathe(Vector3(0,0,.788),[[1.47,.062],[1.796,.063],[1.857,.109],[1.977,0]],[METAL,TRIM,TRIM],8)
	# Matching gilt relief on the reverse, visible when the camera turns.
	for s in [-1.,1.]:
		for i in 3:
			beam(Vector3(0,1.48+.17*i,-.556),Vector3(s*(.25+i*.085),1.68+.17*i,-.556),.063,.14,TRIM)
	box(Vector3(0,1.925,-.62),Vector3(.244,.244,.083),METAL,Basis(Vector3.BACK,PI/4))
	box(Vector3(0,1.925,-.685),Vector3(.126,.126,.05),TRIM,Basis(Vector3.BACK,PI/4))

static func brocade(mat:ShaderMaterial):
	mat.set_shader_parameter("damask",preload("materials/quatrefoil_jacquard_fabric_Diffuse.jpg"))
	mat.set_shader_parameter("threads",preload("materials/quatrefoil_jacquard_fabric_nor_gl.jpg"))

func banner(p:Vector3):
	if not standard:
		standard=ShaderMaterial.new()
		standard.shader=preload("pennant.gdshader")
		brocade(standard)
	box(p,Vector3(1.46,.064,.062),TRIM)
	for side in [-1.,1.]:
		box(p+Vector3.RIGHT*.726*side,Vector3(.166,.166,.156),TRIM,Basis(Vector3.BACK,PI/4))
	var flag:=MeshInstance3D.new()
	var cloth:=QuadMesh.new()
	cloth.size=Vector2(1.18,2.56)
	cloth.subdivide_width=19
	cloth.subdivide_depth=11
	flag.mesh=cloth
	flag.material_override=standard
	flag.transform=basis_local*Transform3D(Basis.IDENTITY,p+Vector3(0,-1.28,.061))
	flag.extra_cull_margin=.6
	add_child(flag)

# Recycle two pairs of lights. Each switch happens outside both lights' range.
func light_span(z:float):
	if not air: return
	var cold:=1.-smoothstep(5.,11.,absf(z+16.))
	var hot:=1.-smoothstep(5.,11.,absf(z+32.))
	var dusk:=smoothstep(39.,46.,-z)
	air.fog_light_color=Color("3f4867").lerp(Color("24566d"),cold).lerp(Color("955040"),hot).lerp(Color("55436b"),dusk)
	if firelight.is_empty():
		for i in 4:
			var light:=OmniLight3D.new()
			light.light_color=Color("ff8339")
			light.omni_range=6.45
			light.omni_attenuation=.82
			light.shadow_enabled=false
			add_child(light)
			firelight.append(light)
	for i in 4:
		var shift:=4. if i<2 else -4.
		var lamp_z:=clampf(snappedf(z-shift,SPAN)+shift,shift-3.*SPAN,shift)
		var falloff:=1.-smoothstep(5.8,8.,absf(lamp_z-z))
		firelight[i].light_energy=(2.74+hot*.66)*falloff
		firelight[i].position=Vector3(5.28 if i%2 else -5.28,2.06,lamp_z)
