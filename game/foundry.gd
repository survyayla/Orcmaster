extends "res://citadel.gd"
## Continuous route, facing -Z. Obstacles and the camera use the same layout.
const THRESHOLDS := [-10.5,-35.,-63.,-91.]
const GUARDS := [Vector3(-2.54,0,-22.),Vector3(2.54,0,-22.)]
const BOSS_Z := -102.5
const HOT := "ff9949"
const IRON := "201d2c"
var building_arch:=false
var gates: Array[Node3D] = []
var frames: Array[Node3D] = []
var islands: Array[Node3D] = []
var wheels: Array[Node3D] = []
var statues: Array[Node3D] = []
var bell: Node3D
var elapsed := 0.
var lifts := [0.,0.,0.,0.]
var unlocked := 0
var beacons: Array[Node3D] = []
var sky: Environment
var bounce:=OmniLight3D.new()

func _init():
	has_route=true

func build_bays():
	sky = get_node("Sky").environment
	bounce.omni_range=8.
	bounce.omni_attenuation=1.3
	add_child(bounce)
	# Separate foreground arches so that passing under a gate cannot hide the hero.
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	basis_local=Transform3D.IDENTITY
	building_arch=true
	arcade(0)
	building_arch=false
	for s in [-1.,1.]:
		box(Vector3(s*1.59,2.7,-10.58),Vector3(.25,5.7,.5),METAL)
		beam(Vector3(s*1.68,4.97,-10.1),Vector3(0,6.63,-10.1),.19,.17,TRIM)
	box(Vector3(0,5.89,-10.17),Vector3(3.35,.19,.35),METAL)
	frames.append(finish_mesh())
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	lathe(Vector3.ZERO,[[-1.38,.69],[-1.32,.72],[-1.26,.6],[-1.09,.46],[-.51,.34],[-.37,.25],[-.28,0]], [TRIM,METAL,TRIM,METAL,TRIM,METAL],20)
	lathe(Vector3.ZERO,[[-1.58,0],[-1.48,.126],[-1.37,.09],[-.04,.045],[0,0]],[TRIM,METAL,TRIM,METAL])
	beam(Vector3(.141,-1.36,.7),Vector3(-.05,-1.14,.51),.06,.044,SHADOW)
	beam(Vector3(-.05,-1.14,.51),Vector3(.037,-.79,.42),.039,.04,SHADOW)
	bell=finish_mesh()
	bell.position=Vector3(0,5.86,-10.18)
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in [1,2,3]:
		basis_local=Transform3D(Basis(Vector3.UP,i*PI/2),Vector3.ZERO)
		arcade(i)
		distant_roofs()
	islands.append(finish_mesh())
	basis_local=Transform3D.IDENTITY
	build_bridge()
	gallery(-49.,true)
	gallery(-77.,false)
	build_smelter()
	for i in THRESHOLDS.size():
		build_gate(i)

func build_gate(idx:int):
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	basis_local=Transform3D.IDENTITY
	var width:float=1.52 if idx==0 else 2.27
	for i in range(-6,7):
		var x:float=i*width/6.
		box(Vector3(x,2.,0),Vector3(.102,3.97,.16),IRON)
		lathe(Vector3(x,0,0),[[-.1,.0],[.38,.16],[.57,.061]],[TRIM,METAL],5)
	for y in [.55,1.98,3.56]:
		box(Vector3(0,y,0),Vector3(width*2.,.173,.198),METAL)
		for i in range(-5,6):
			box(Vector3(i*width/6.,y,.117),Vector3(.068,.068,.049),TRIM,Basis(Vector3.BACK,PI/4))
	for s in [-1.,1.]:
		beam(Vector3(s*width,.54,.1),Vector3(0,1.98,.1),.105,.15,TRIM)
		beam(Vector3(s*width,3.56,.1),Vector3(0,1.98,.1),.105,.15,TRIM)
	for k in 3:
		var w:=.92-.22*k
		box(Vector3(0,1.98,.18+.067*k),Vector3(w,w,.12),[TRIM,IRON,HOT][k],Basis(Vector3.BACK,PI/4))
	var gate:=finish_mesh()
	gate.position.z=THRESHOLDS[idx]
	gates.append(gate)

func plane(pos:Vector3, span:Vector2, material:Material, tilt:=0.) -> MeshInstance3D:
	var node:=MeshInstance3D.new()
	var surface:=PlaneMesh.new()
	surface.size=span
	node.mesh=surface
	node.material_override=material
	node.position=pos
	node.rotation.x=tilt
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

func lava(pos:Vector3,span:Vector2,heat:=1.,tilt:=0.):
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://molten.gdshader")
	mat.set_shader_parameter("grain",texture)
	mat.set_shader_parameter("repeat",span*.16)
	mat.set_shader_parameter("heat",heat)
	if tilt!=0.:
		mat.set_shader_parameter("flow",Vector2(.0,-.47))
	return plane(pos,span,mat,tilt)

func floor_section(z:float, span:Vector2, kiln:bool):
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://road.gdshader")
	mat.set_shader_parameter("grain",texture)
	mat.set_shader_parameter("kiln",kiln)
	plane(Vector3(0,0,z),span,mat)

func chain(a:Vector3,b:Vector3,sag:float):
	var count:=maxi(3,roundi(a.distance_to(b)*3.3))
	for j in count:
		var t:float=(j+.5)/count
		var c:=a.lerp(b,t)-Vector3.UP*(sag*4*t*(1-t))
		var along:Vector3=(b-a-Vector3.UP*(4*sag*(1-2*t))).normalized()
		var right:Vector3=along.cross(Vector3.RIGHT if abs(along.x)<.7 else Vector3.UP).normalized()
		if j%2: right=right.cross(along)
		var rot:=Basis(right,along,right.cross(along))
		for s in [-1.,1.]:
			box(c+right*.09*s,Vector3(.048,.4,.055),IRON,rot)
			box(c+along*.196*s,Vector3(.205,.057,.055),METAL,rot)

func build_bridge():
	floor_section(-22.75,Vector2(10.2,24.5),false)
	lava(Vector3(0,-6.,-23),Vector2(66,64),.93)
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.,1.]:
		box(Vector3(4.96*side,-.8,-22.75),Vector3(.62,1.68,24.5),PILLAR)
		box(Vector3(4.94*side,.13,-22.75),Vector3(.45,.22,24.5),TRIM)
		for k in 6:
			var z := -12.6-4.14*k
			var p:=Vector3(4.87*side,0,z)
			lathe(p,[[-6,.86],[-.3,.53],[.1,.48],[.26,.35],[.73,.28],[.97,.43],[1.13,.395],[1.19,0]],[SHADOW,METAL,PILLAR,TRIM,WALL,TRIM,METAL],8)
			if k<5:
				box(p+Vector3(0,.75,-2.07),Vector3(.196,.163,4.14),METAL)
				for j in range(1,9):
					box(p+Vector3(0,.414,-j*.46),Vector3(.053,.78,.053),IRON)
			if k in [0,2,5]:
				brazier(p+Vector3.UP*.97)
			else:
				lathe(p,[[1.15,.19],[1.7,0]],[TRIM],6)
		for k in 4:
			var z := -12.-k*7.
			var p:=Vector3(8.45*side,0,z)
			lathe(p,[[-7.,1.48],[1.,1.29],[1.36,1.54],[1.64,1.32],[6.84,.86],[7.2,1.2],[7.43,1.17],[11.6,0]],[WALL,METAL,TRIM,SHADOW,PILLAR,TRIM,IRON],8)
			if k<3:
				chain(p+Vector3.UP*5.97,p+Vector3(0,5.97,-7.),1.8)
			chain(p+Vector3.UP*5.7,Vector3(side*4.9,.5,z),.41)
		for k in 9:
			var p:=Vector3((15.+rng.randf_range(0,4))*side,0,-8.-4.38*k)
			var height:=rng.randf_range(2.4,9.)
			lathe(p,[[-6.,2.6],[height,1.33],[height+.65,1.72],[height+5.,0.]],[SHADOW,METAL,IRON],9)
			for s in [-1.,1.]:
				box(p+Vector3(-side*1.41,height-1.21,s*.38),Vector3(.23,1.22,.22),HOT)
		var old:=basis_local
		basis_local=Transform3D(Basis(Vector3.UP,side*PI/2),Vector3(0,0,-30))
		distant_roofs()
		basis_local=old
	islands.append(finish_mesh())
	for p in GUARDS:
		sentinel(p)
	kiln_entrance(-35.)

func sentinel(p:Vector3):
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stone:="555367"
	var bronze:="937452"
	lathe(Vector3.ZERO,[[0,.91],[.16,.91],[.24,.8],[.51,.79],[.58,.84],[.72,.66],[1.2,.56],[2.,.38],[2.39,.61],[2.58,.47],[2.62,0]],[WALL,bronze,PILLAR,bronze,stone,PILLAR,stone,WALL,PILLAR,bronze],10)
	lathe(Vector3(0,0,.12),[[2.26,.284],[2.48,.349],[2.82,.319],[3.15,.22],[3.43,.0]],[WALL,stone,stone,RIM],8)
	for s in [-1.,1.]:
		var joint:=Vector3(s*.51,2.31,0)
		lathe(joint,[[-.41,.26],[.0,.311],[.16,.24],[.22,0]],[WALL,stone,bronze],8)
		beam(joint+Vector3(0,-.33,.18),Vector3(0,1.786,.684),.232,.31,stone)
		beam(Vector3(s*.286,2.82,.26),Vector3(0,2.5,.46),.09,.102,bronze)
		beam(Vector3(s*.165,2.678,.382),Vector3(s*.04,2.59,.432),.046,.06,HOT)
		beam(Vector3(s*.47,1.661,.712),Vector3(0,1.779,.712),.081,.073,bronze)
	box(Vector3(0,1.16,.714),Vector3(.153,1.057,.079),RIM)
	box(Vector3(0,1.978,.714),Vector3(.078,.47,.08),bronze)
	var statue:=finish_mesh()
	statue.position=p
	statue.rotation.y=-sign(p.x)*1.1
	statues.append(statue)

func kiln_entrance(z:float):
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.,1.]:
		var p:=Vector3(s*3.05,0,z)
		lathe(p,[[-5.,1.2],[0.,1.1],[.39,1.12],[.61,.91],[4.08,.91],[4.4,1.1],[4.77,.9],[7.47,.54],[9.,0]],[SHADOW,METAL,TRIM,IRON,METAL,TRIM,PILLAR,IRON],8)
		box(Vector3(6.8*s,2.,z),Vector3(6.9,8.,1.25),WALL)
		banner(p+Vector3(0,3.711,1.))
		building_arch=true
		brazier(Vector3(4.16*s,.0,z+1.1))
		building_arch=false
	box(Vector3(0,4.23,z),Vector3(6.51,.778,.88),METAL)
	box(Vector3(0,3.97,z+0.51),Vector3(4.86,.118,.33),TRIM)
	ogive(0,z,3.99,2.74,3.535,.62,1.27,PILLAR)
	ogive(0,z+0.62,3.99,2.74,3.535,.089,.11,TRIM)
	frames.append(finish_mesh())

func build_smelter():
	floor_section(BOSS_Z,Vector2(18.8,23.),true)
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.,1.]:
		var x:float=side*9.55
		box(Vector3(x,-.47,BOSS_Z),Vector3(.52,.983,23.),METAL)
		box(Vector3(side*11.68,4.,BOSS_Z),Vector3(1.2,18.,23.),IRON)
		lava(Vector3(side*10.17,-.183,BOSS_Z),Vector2(2.,23.),1.07)
		for k in 5:
			var p:=Vector3(side*9.54,0,-93.0-k*4.5)
			lathe(p,[[-.36,1.04],[.43,1.07],[.6,.99],[1.3,.91],[1.57,.74],[6.84,.76],[7.22,1.29],[7.73,1.14],[13.,.93]],[IRON,TRIM,METAL,IRON,PILLAR,METAL,TRIM,WALL],8)
			box(p+Vector3(-side*.69,3.1,0),Vector3(.2,3.93,.199),TRIM)
			box(p+Vector3(-side*.78,3.11,0),Vector3(.094,3.93,.058),HOT)
			if k<4:
				chain(p+Vector3.UP*6.74,p+Vector3(0,6.74,-4.5),1.1)
				lava(p+Vector3(side*1.4,1.55,-2.21),Vector2(1.01,4.),1.02,PI/2).rotation.y=side*-PI/2
				for m in 6:
					box(p+Vector3(0,.37,-.82-m*.6),Vector3(.18,.89,.083),METAL)
			if k%2==0:
				beam(p+Vector3.UP*7.3,Vector3(0,13.47,p.z),.71,.91,METAL)
				chain(p+Vector3(-1.42*side,8.,0.),p+Vector3(-1.42*side,3.95,0.),0.)
				brazier(p+Vector3(-1.42*side,3.55,0.))
	box(Vector3(0,13.91,BOSS_Z),Vector3(26.,1.,26.),SHADOW)
	box(Vector3(0,4.4,-114.6),Vector3(25,21.,1.5),WALL)
	box(Vector3(0,.27,-112.95),Vector3(19.,.55,2.17),METAL)
	box(Vector3(0,.65,-113.4),Vector3(19.,.29,1.48),TRIM)
	lava(Vector3(0,2.6,-113.63),Vector2(5.02,4.38),1.31,PI/2)
	halo(Vector3(0,2.8,-112.36),Color("ff4b0c"),Vector2(16.,10.))
	for i in range(-6,7):
		box(Vector3(i*.397,2.55,-113.42),Vector3(.122,4.9,.18),IRON)
	for y in [1.32,3.8]:
		box(Vector3(0,y,-113.22),Vector3(5.,.14,.28),METAL)
	for s in [-1.,1.]:
		brazier(Vector3(s*3.6,.6,-112.33))
		for i in 4:
			var p:=Vector3(s*(3.2+i*1.54),0,-113.0)
			lathe(p,[[.54,.87],[1.44,.79],[1.63,.65],[7.68,.65],[7.95,.78],[8.21,.71],[11.,.63]],[IRON,TRIM,METAL,IRON,TRIM,WALL],12)
			for y in [1.8,3.28,6.68]:
				lathe(p+Vector3.UP*y,[[0,.69],[.22,.7]],[IRON],12)
			box(p+Vector3(0,4.3,.661),Vector3(.15,4.57,.08),HOT)
		chain(Vector3(s*7.76,9.34,-110.8),Vector3(0,5.44,-111.12),1.81)
	ogive(0.,-112.59,3.77,2.96,3.71,.77,1.35,METAL)
	ogive(0.,-111.91,3.77,2.94,3.6,.096,.13,HOT)
	islands.append(finish_mesh())
	for idx in 3:
		var radius:=1.48 if idx==0 else 1.11
		batch.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 24:
			var rot:=Basis(Vector3.BACK,j*TAU/24.)
			var v:=rot.y
			box(v*radius,Vector3(.3,.21,.25)*radius,TRIM,rot)
			box(v*radius*1.18,Vector3(.146,.24,.23)*radius,METAL,rot)
			if j%3==0:
				box(v*radius*.5,Vector3(.14,1.,.112)*radius,METAL,rot)
				box(v*radius*.5+Vector3.BACK*.065,Vector3(.049,.91,.039)*radius,HOT,rot)
		box(Vector3.ZERO,Vector3(.432,.432,.42)*radius,TRIM,Basis(Vector3.BACK,PI/4))
		var wheel:=finish_mesh()
		wheel.position=Vector3([0.,-5.84,5.84][idx],5.29,-111.63)
		wheels.append(wheel)

func move_gates(dt:float,who:Vector3,eye:Vector3):
	elapsed+=dt
	bell.rotation.z=sin(elapsed*1.94)*.061
	for i in THRESHOLDS.size():
		var z:float=THRESHOLDS[i]
		lifts[i]=move_toward(lifts[i],float(unlocked>i),dt*.85)
		gates[i].position.y=4.08*smoothstep(.0,1.,lifts[i])
		var crossing:bool=(lifts[i]>.9 and abs(who.z-z)<1.4) or (who.z-z)*(eye.z-z)<0
		frames[i].visible=not crossing
		gates[i].visible=not crossing
	bell.visible=frames[0].visible
	for i in wheels.size():
		wheels[i].rotation.z=elapsed*(.27 if i==0 else -.36)
	for statue in statues:
		statue.visible=Geometry3D.get_closest_point_to_segment(statue.position,who,Vector3(eye.x,0.,eye.z)).distance_to(statue.position)>.91
	var d:=-who.z
	var ice:=smoothstep(26.,42.,d)*(1.-smoothstep(54.,70.,d))
	var fire:=smoothstep(54.,76.,d)
	bounce.light_color=Color("ffd799").lerp(Color("68e9ff"),ice).lerp(Color("ff823a"),fire)
	bounce.position=who+Vector3(1.8,3.5,-2.95)
	bounce.light_energy=.54+ice*.89+fire*(1.18+.12*sin(elapsed*6.2))
	sky.fog_light_color=Color("566c94").lerp(Color("258799"),ice).lerp(Color("ad4330"),fire)
	sky.ambient_light_color=Color("afbedd").lerp(Color("68bde8"),ice).lerp(Color("f9946a"),fire)
	for i in islands.size():
		islands[i].visible=absf(d-[0.,23.,49.,77.,102.][i])<43.
	for i in beacons.size():
		var relic:=beacons[i]
		relic.rotation.y=elapsed*.56+i
		relic.position.y=2.28+.18*sin(elapsed*1.3+i)

# Two galleries between the exposed bridge and the blast furnace. Each
# gallery spans two encounters, separated by a break in the side colonnade.
func gallery(center:float,ice:bool):
	var width:=7.8 if ice else 6.3
	var paving:=ShaderMaterial.new()
	paving.shader=preload("res://road.gdshader")
	paving.set_shader_parameter("grain",texture)
	paving.set_shader_parameter("gallery",true)
	paving.set_shader_parameter("ice",ice)
	plane(Vector3(0,0,center),Vector2(width*2.,28.),paving)
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.,1.]:
		var x:float=s*width
		box(Vector3(x,-.1,center),Vector3(.56,.43,28.),TRIM)
		if ice:
			box(Vector3(x+s*3.7,4.,center),Vector3(.84,16.,28.),WALL)
			box(Vector3(x+s*1.78,-.86,center),Vector3(4.,1.,28.),PILLAR)
		else:
			lava(Vector3(x+s*4.,-1.8,center),Vector2(10.,28.),1.13)
			box(Vector3(x+s*9.,3.4,center),Vector3(.87,14.,28.),SHADOW)
		for j in range(-3,4):
			var pos:=Vector3(x,0,center+j*4.4)
			lathe(pos,[[-2.,.99],[.17,.98],[.35,.91],[.49,.73],[.67,.81],[.78,.67],[4.94,.51],[5.18,.8],[5.36,.8],[6.07,.66],[9.5,.86],[10.,.0]],[WALL,METAL,RIM,TRIM,METAL,PILLAR,METAL,TRIM,WALL,IRON,TRIM],8)
			if j%2==0:
				chain(pos+Vector3(-s*1.6,7.5,0),pos+Vector3(-s*1.6,4.8,0),0.)
				beam(pos+Vector3.UP*7.,Vector3(0,11.1,pos.z),.69,.71,PILLAR)
				if not ice: brazier(pos+Vector3(-s*1.6,4.42,0))
			if j==3: continue
			var bay:=pos+Vector3(0,0,2.2)
			var rot:=Basis(Vector3.UP,-s*PI/2.)
			basis_local=Transform3D(rot,bay)
			ogive(0.,0.,3.38,2.17,3.34,.42,.78,PILLAR)
			ogive(0.,.411,3.38,2.17,3.34,.083,.108,TRIM)
			if ice:
				for k in range(-1,2):
					var h:=4.33-absf(k)*.9
					var t:=k*.91
					ogive(t,-2.69,h,.413,.81,.119,.16,TRIM)
					box(Vector3(t,.55+h*.5,-2.75),Vector3(.139,h+1.68,.12),METAL)
					for side in [-1.,1.]:
						box(Vector3(t+side*.411,h*.5,-2.68),Vector3(.131,h*1.1,.14),TRIM)
				for k in 12:
					var spin:=Basis(Vector3.BACK,k*TAU/12.)
					box(Vector3(0,3.46,.032)+spin.y*1.13,Vector3(.103,.81,.123),TRIM,spin)
					box(Vector3(0,3.46,.032)+spin.y*1.51,Vector3(.829,.11,.124),METAL,spin)
				lathe(Vector3.ZERO,[[.1,.75],[.47,.69],[.61,.5],[.75,.37],[1.29,.61],[1.43,.66],[1.49,.0]],[WALL,TRIM,METAL,PILLAR,TRIM,METAL],8)
			else:
				for k in 7:
					box(Vector3(k*.51-1.53,.49,0),Vector3(.106,1.,.12),METAL)
				box(Vector3(0,1.,0),Vector3(4.4,.135,.15),TRIM)
				for k in 3:
					var p:=Vector3(1.12*k-1.1,0,-3.7-k*.23)
					lathe(p,[[-2.1,.51],[.8,.49],[1.17,.61],[1.41,.59],[1.47,.51],[5.37,.51],[5.68,.64],[6.04,.56],[10.,.56]],[IRON,METAL,TRIM,IRON,WALL,TRIM,METAL,IRON],10)
				chain(Vector3(-2.2,4.,.2),Vector3(2.2,4.,.2),1.67)
			basis_local=Transform3D.IDENTITY
			if ice:
				var mat:=ShaderMaterial.new()
				mat.shader=preload("res://prism.gdshader")
				mat.set_shader_parameter("grain",texture)
				plane(bay+Vector3(2.89*s,2.71,0),Vector2(3.7,6.47),mat,PI/2).rotation.y=-s*PI/2.
				var prism:=MeshInstance3D.new()
				var crystal:=CylinderMesh.new()
				crystal.radial_segments=6
				crystal.rings=0
				crystal.top_radius=.063
				crystal.bottom_radius=.445
				crystal.height=1.23
				prism.mesh=crystal
				prism.position=bay
				var glow:=mat.duplicate()
				glow.set_shader_parameter("crystal",true)
				prism.material_override=glow
				halo(bay+Vector3.UP*2.36,Color("2fcfff"),Vector2(4.,4.))
				halo(bay+Vector3(-s*2.32,2.86,0),Color("3baeff"),Vector2(3.9,11.8),-s*.92)
				beacons.append(prism)
				add_child(prism)
			else:
				if j%2==0: brazier(bay)
				lava(bay+Vector3(6.9*s,1.85,0),Vector2(3.,8.),1.07,PI/2).rotation.y=-s*PI/2.
	if ice:
		box(Vector3(0,11.94,center),Vector3(21,1.,28.),WALL)
	islands.append(finish_mesh())
	kiln_entrance(center-14.)

func halo(p:Vector3,tint:Color,size:Vector2,lean:=0.):
	var glow:=MeshInstance3D.new()
	var billboard:=QuadMesh.new()
	billboard.size=size
	glow.mesh=billboard
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://radiance.gdshader")
	mat.set_shader_parameter("tint",tint)
	mat.set_shader_parameter("beam",lean!=0.)
	mat.set_shader_parameter("grain",texture)
	glow.material_override=mat
	glow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.rotation.z=lean
	glow.position=p
	add_child(glow)

func brazier(p:Vector3):
	# The gate may be culled during a crossing. Keep the fire and bowl together.
	var arch_batch:=batch
	if building_arch:
		batch=SurfaceTool.new()
		batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	super.brazier(p)
	if building_arch:
		finish_mesh()
		batch=arch_batch
	halo(basis_local*(p+Vector3.UP*2.),Color("ff7219"),Vector2(4.2,4.5))
