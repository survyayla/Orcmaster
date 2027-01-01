extends RefCounted
## Plates are modelled in skeleton rest space and batched as one skinned surface.
const STEEL = "485876"
const SILVER = "859bb5"
const EDGE = "dbe9ef"
const STEEL_DARK = "202d45"
const GOLD = "e4b26c"
const BRASS = "986237"
const JOINT = "171926"
const LEATHER = "47262a"
const CLOTH = "7c1328"
const FOLD = "400f22"
const FIRE = "ff8a27"
var palette:Dictionary={}
var sk: Skeleton3D
var bone: int
var st := SurfaceTool.new()
var frame := Transform3D.IDENTITY

func bind(key: String):
	bone = sk.find_bone(key)
	assert(bone >= 0, key)

func tri(a: Vector3, b: Vector3, c: Vector3, color: String):
	var normal := (c-a).cross(b-a).normalized()
	if normal.length_squared()<0.1:
		return
	var metal := color in [STEEL, EDGE, STEEL_DARK, GOLD, BRASS, SILVER]
	st.set_color(Color(palette.get(color,color)))
	st.set_uv(Vector2(0.64 if metal else 0.04, 0.26 if metal else 0.8))
	st.set_uv2(Vector2(1 if color==FIRE else 0, 1 if color in [CLOTH,FOLD] else 0))
	st.set_normal(frame.basis*normal)
	st.set_bones(PackedInt32Array([bone, 0, 0, 0]))
	st.set_weights(PackedFloat32Array([1, 0, 0, 0]))
	for p in [a, b, c]:
		st.add_vertex(frame*p)

func quad(a, b, c, d, col):
	tri(a, b, c, col)
	tri(a, c, d, col)

# Each row is height, half width, half depth, forward offset, chevron drop.
func shell(rows: Array, colors: Array, n:=20, span:=PI, phase:=0.0):
	var last := []
	for i in rows.size():
		var r = rows[i]
		var ring = []
		for j in n+1:
			var angle := phase+span*(2.0*j/n-1.0)
			var z := cos(angle)
			var p := Vector3(sin(angle)*r[1], r[0], z*r[2])
			if r.size()>3:
				p.z+=r[3]
			if r.size()>4:
				p.y-=r[4]*pow(maxf(z, 0.0), 4)
			ring.append(p)
			if i>0 and j>0:
				quad(last[j-1], ring[j-1], p, last[j], colors[(i-1)%colors.size()])
		last = ring

func stud(pos:Vector3, radius:float, col:=GOLD):
	var old:=frame
	frame = frame.translated_local(pos)
	shell([[-radius, 0, 0], [0, radius, radius], [radius, 0, 0]], [col], 6)
	frame = old

func build(skeleton:Skeleton3D):
	sk = skeleton
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	forge()
	st.index()
	var mesh:=MeshInstance3D.new()
	mesh.name = "EmberGuard"
	mesh.mesh = st.commit()
	mesh.skin = sk.create_skin_from_rest_transforms()
	mesh.skeleton = NodePath("..")
	var material:=ShaderMaterial.new()
	material.shader = preload("res://armor.gdshader")
	mesh.material_override = material
	sk.add_child(mesh)

func at(pos: Vector3, rotation:=Basis.IDENTITY):
	frame = Transform3D(rotation, pos)

func forge():
	portrait()
	torso()
	helm()
	for side in [-1, 1]:
		shoulder(side, "_l" if side>0 else "_r")
		arm(side, "_l" if side>0 else "_r")
		leg(side, "_l" if side>0 else "_r")
		boot(side, "_l" if side>0 else "_r")
	blade()

func torso():
	bind("pelvis")
	at(Vector3.ZERO)
	shell([[.825, .182, .138], [.96, .196, .144], [1.08, .159, .133]], [JOINT, LEATHER])
	shell([[.978, .2, .156], [.99, .202, .157], [1.056, .187, .15], [1.066, .182, .144]], [BRASS, LEATHER, GOLD], 16)
	for i in range(16):
		stud(Vector3(.2*sin(i*PI/8), 1.02, .156*cos(i*PI/8)), .009)
	at(Vector3(0, 1.02, .177))
	jewel(.058)
	for i in range(3):
		bind(["spine_01", "spine_01", "spine_02"][i])
		var w = .17+i*.012
		at(Vector3(0, 1.086+i*.076, 0))
		shell([[-.028, w, .15, 0, .025], [-.018, w+.002, .151, 0, .025], [.066, w-.008, .14]], [BRASS, STEEL_DARK])
	bind("spine_03")
	at(Vector3.ZERO)
	shell([
		[1.24, .20, .16, 0, .043],
		[1.254, .203, .165, 0, .043],
		[1.27, .207, .167, 0, .043],
		[1.389, .242, .186, 0, .021],
		[1.46, .214, .15],
		[1.514, .112, .112, -.02]
	], [GOLD, BRASS, STEEL_DARK, STEEL, STEEL_DARK], 32)
	# Swept metal vanes inset into the chest, framing the sunstone.
	for s in [-1,1]:
		for i in 4:
			var p:=Vector3(s*(.019+.008*i),1.36-i*.026,.194-i*.004)
			var q:=Vector3(s*(.199-.02*i),1.442-i*.043,.097+i*.018)
			var elbow:=Vector3(s*(.095+.002*i),p.y+.017,.181-i*.006)
			leaf(p,elbow,.012,.005,Vector3.BACK,GOLD,BRASS)
			leaf(elbow-Vector3(.022*s,.006,-.004),q,.016,.009,Vector3.BACK,GOLD,BRASS)
		for i in 7:
			var a := (i+1)*.168
			stud(Vector3(s*.205*sin(a),1.27-.043*pow(cos(a),4),.17*cos(a)),.005)
		leaf(Vector3(.057*s,1.238,.173),Vector3(.198*s,1.345,.121),.008,.006,Vector3.BACK,STEEL,GOLD)
	at(Vector3(0,1.346,.196))
	jewel(.059)
	at(Vector3(0, 1.51, -.02))
	shell([[-.012,.155,.15],[.049,.098,.098],[.04,.059,.066]],[FOLD,CLOTH],28)
	shell([
		[-.079, .174, .194, 0, .023],
		[-.052, .196, .193, 0, .028],
		[.028, .143, .136],
		[.055, .122, .119]
	], [FOLD, CLOTH, FOLD], 16)
	shell([
		[-.061, .195, .208, 0, .028],
		[-.028, .183, .191, 0, .03],
		[.021, .168, .164],
		[.041, .137, .142]
	], [CLOTH, FOLD, CLOTH], 16)
func jewel(size:float):
	var top := Vector3.UP*size*1.28
	var p := Vector3.BACK*size
	leaf(-top,top,size*.76,size*.36,Vector3.BACK,GOLD,BRASS)
	leaf(p*.32-top*.75,p*.32+top*.75,size*.53,size*.14,Vector3.BACK,STEEL_DARK,JOINT)
	leaf(p*.43-top*.60,p*.43+top*.60,size*.39,size*.15,Vector3.BACK,CLOTH,FIRE)
	for i in 8:
		var a := TAU*i/8
		var ray := Vector3(sin(a),cos(a),0)
		leaf(p*.13+ray*size*.68,p*.08+ray*size*(1.36 if i%2==0 else 1.13),size*.094,size*.12,Vector3.BACK,GOLD,BRASS)

# Preserve the face and the source UVs. A rest-space mask follows the skin
# through every pose and leaves a padded dark underlayer beneath the plates.
func portrait():
	var model: MeshInstance3D = sk.get_node("M_Human_Body")
	var source: StandardMaterial3D = model.mesh.surface_get_material(0)
	var arr := model.mesh.surface_get_arrays(0)
	var colors := PackedColorArray()
	for v: Vector3 in arr[Mesh.ARRAY_VERTEX]:
		var exposed := smoothstep(1.49,1.54,v.y)
		var line := 1.596 + .045*smoothstep(.022,.058,absf(v.x))
		var beard := (1.0-smoothstep(line-.01,line+.009,v.y))*smoothstep(.017,.058,v.z)
		var moustache := (1.-smoothstep(.001,.007,absf(v.y-1.626)))*(1.-smoothstep(.019,.029,absf(v.x)))
		beard = maxf(beard,moustache*smoothstep(.079,.087,v.z)*.8)
		colors.append(Color(exposed,beard,.0))
	arr[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	model.mesh = mesh
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://face.gdshader")
	mat.set_shader_parameter("skin",source.albedo_texture)
	mat.set_shader_parameter("detail",source.normal_texture)
	model.material_override = mat
	var hair: MeshInstance3D = sk.get_node("M_Hair_SimpleParted")
	var locks: StandardMaterial3D = hair.mesh.surface_get_material(0).duplicate()
	locks.albedo_color = Color("6e615a")
	locks.roughness = .77
	hair.material_override = locks

# A repoussé blade or leaf with a raised spine and two different bevels.
func leaf(a:Vector3, b:Vector3, width:float, height:float, normal:Vector3, light:String, dark:String):
	var lateral := (b-a).cross(normal).normalized()*width
	var m := a.lerp(b,.40)
	var ridge := m+normal*height
	tri(a,m-lateral,ridge,dark)
	tri(m-lateral,b,ridge,light)
	tri(a,ridge,m+lateral,light)
	tri(m+lateral,ridge,b,dark)

func helm():
	bind("Head")
	at(Vector3(0,1.725,-.001))
	shell([
		[-.009,.082,.1,0,.007],
		[-.006,.084,.102,0,.007],
		[.007,.085,.102,0,.005],
		[.01,.084,.101,0,.004],
		[.011,.071,.09,0,.004]
	],[GOLD,STEEL_DARK,GOLD,BRASS],32)
	for s in [-1,1]:
		var temple := Vector3(s*.076,0,.052)
		var normal := Vector3(.9*s,0,.43)
		for k in 3:
			var root := temple+Vector3(.003*s,-.009*k,.003)
			leaf(root,root+Vector3(.021*s,.078-.014*k,-.068-.009*k),.011,.005,normal,GOLD,BRASS)
		stud(temple+normal*.005,.012,GOLD)
		stud(temple+normal*.013,.008,FIRE)
		for k in 3:
			var p := Vector3(.013*s,.001-.002*k,.103)
			leaf(p,Vector3((.063-k*.012)*s,.017-.007*k,.071+k*.009),.004,.002,Vector3.BACK,GOLD,BRASS)
	leaf(Vector3(0,-.02,.102),Vector3(0,.028,.099),.015,.009,Vector3.BACK,GOLD,BRASS)
	leaf(Vector3(0,-.012,.110),Vector3(0,.013,.109),.007,.004,Vector3.BACK,CLOTH,FIRE)

func shoulder(s:int, suffix:String):
	bind("upperarm"+suffix)
	var rot = Basis(Vector3.FORWARD, s*PI/2)
	at(Vector3(s*.184, 1.425, -.055), rot)
	shell([[0, .091, .1], [.17, .08, .087], [.25, .065, .07]], [JOINT, LEATHER])
	# Rounded overlapping pauldrons with scalloped borders.
	for i in 3:
		var r := .158-.021*i
		var y := .104+i*.056
		shell([
			[y-.143,.062,.056],[y-.119,r*.71,r*.7],
			[y-.081,r*.94,r*.94],[y-.046,r,r],
			[y-.024,r*.986,r*.986],[y-.019,r*1.014,r*1.014],
			[y-.009,r*1.017,r*1.017],[y,r*.98,r*.98],[y+.003,r*.76,r*.76]
		],[STEEL_DARK,STEEL,STEEL_DARK,STEEL_DARK,BRASS,GOLD,BRASS,JOINT],24)
		for index in 16:
			var angle := TAU*index/16.0
			var axis := Vector3(sin(angle),0,cos(angle))
			var c := axis*r + Vector3.UP*(y-.034)
			if i==0:
				leaf(c,axis*r*.84+Vector3.UP*(y-.107),.016,.009,axis,STEEL,STEEL_DARK)
			if index%2==0:
				stud(c,.007,GOLD)
	for z in [-1,1]:
		var save := frame
		frame = frame*Transform3D(Basis(Vector3.RIGHT,PI if z<0 else 0.),Vector3(0,.03,.151*z))
		jewel(.042)
		frame = save

func arm(s:int, suffix:String):
	var rot:=Basis(Vector3.FORWARD,s*PI/2)
	bind("lowerarm"+suffix)
	at(Vector3(s*.466, 1.425, -.067), rot)
	shell([
		[-.044, .05, .05],
		[0, .092, .092],
		[.039, .082, .083],
		[.062, .066, .078],
		[.09, .091, .097],
		[.106, .092, .098],
		[.231, .068, .067, .026],
		[.248, .069, .068, .028],
		[.26, .058, .061, .03]
	], [STEEL, STEEL_DARK, LEATHER, JOINT, GOLD, STEEL_DARK, GOLD, BRASS])
	for i in 3:
		stud(Vector3(0, .128+i*.037, .097), .008)
	bind("hand"+suffix)
	at(Vector3(s*.735, 1.425, -.038), rot)
	shell([
		[-.024, .057, .061],
		[.036, .043, .069, .009],
		[.078, .038, .065, .013],
		[.092, .027, .058, .014]
	], [LEATHER, STEEL_DARK, BRASS])
	for finger in ["index", "middle", "ring", "pinky"]:
		bind(finger+"_01"+suffix)
		at(sk.get_bone_global_rest(bone).origin, rot)
		shell([[0, .017, .015], [.011, .019, .016], [.033, .015, .013]], [STEEL, LEATHER], 8)

func leg(s:int, suffix:String):
	bind("thigh"+suffix)
	at(Vector3(.082*s, 0, 0))
	shell([
		[.48, .084, .094, -.028],
		[.62, .094, .099, -.028],
		[.82, .113, .115],
		[.92, .105, .114]
	], [JOINT, STEEL_DARK, FOLD])
	for i in 3:
		var y = .692+.072*i
		var w = .118+.006*i
		shell([
			[y, w, .146, 0, .034],
			[y+.013, w+.002, .15, 0, .034],
			[y+.111, w-.016, .127, 0, .021]
		], [GOLD if i==0 else BRASS, STEEL_DARK], 12, 1.95, .28*s)
		stud(Vector3(.054*s, y+.017, .135), .009)
	shell([
		[.595, .058, .171, 0, .055],
		[.607, .06, .174, 0, .055],
		[.739, .084, .177, 0, .038],
		[.962, .081, .167]
	], [GOLD, FOLD, CLOTH], 8, .83, -.26*s)
	shell([[.609, .081, .146, 0, .103], [.625, .083, .148, 0, .103], [.933, .11, .158]], [BRASS, FOLD], 8, 1.16, PI)

func boot(s:int,suffix:String):
	bind("calf"+suffix)
	at(Vector3(.082*s, 0, -.038))
	shell([
		[.075, .068, .073, -.016],
		[.137, .079, .077, -.013],
		[.15, .079, .077, -.013],
		[.36, .091, .096],
		[.413, .093, .092],
		[.431, .091, .091],
		[.51, .06, .075]
	], [LEATHER, BRASS, STEEL, STEEL_DARK, GOLD, JOINT])
	shell([
		[.445, .061, .081, 0, .038],
		[.459, .079, .098, 0, .038],
		[.512, .094, .129],
		[.578, .072, .092, 0, -.013],
		[.588, .069, .09, 0, -.013],
		[.551, .044, .034]
	], [BRASS, STEEL_DARK, STEEL, GOLD, JOINT], 10, 2.35)
	for k in [-1, 1]:
		stud(Vector3(.085*k, .502, .024), .021, BRASS)
		stud(Vector3(.098*k, .502, .024), .012, GOLD)
	tri(Vector3(0, .302, .091), Vector3(.022, .395, .098), Vector3(0, .43, .097), GOLD)
	tri(Vector3(0, .302, .091), Vector3(-.022, .395, .098), Vector3(0, .43, .097), BRASS)
	for j in 2:
		var y = .2+.14*j
		shell([[y, .094, .098], [y+.023, .094, .098]], [LEATHER])
		stud(Vector3(s*.063, y+.011, .072), .012)
	bind("foot"+suffix)
	at(Vector3(.082*s, 0, 0))
	shell([
		[.004, 0, 0],
		[.005, .085, .164, .024],
		[.034, .085, .164, .024],
		[.046, .083, .165, .024],
		[.082, .081, .144, .008],
		[.122, .073, .085, -.043]
	], [JOINT, JOINT, BRASS, STEEL_DARK, STEEL])
	shell([
		[.045, .079, .086, .107],
		[.076, .075, .08, .107],
		[.097, .06, .061, .092]
	], [STEEL, STEEL_DARK], 12, 1.65)

# The root and the fullered blade share one local Y axis. The side bevels
# taper into a true point so the edge flashes as the hand turns.
func blade():
	bind("hand_r")
	frame = sk.get_bone_global_rest(bone)*Transform3D(Basis(Vector3.BACK,.54)*Basis(Vector3.RIGHT,PI/2),Vector3(-.036,.085,-.003))
	shell([
		[-.216,0,0],[-.176,.038,.038],[-.154,.041,.041],
		[-.128,.023,.023],[-.116,.025,.025],[.119,.022,.022],
		[.128,.04,.036],[.157,.034,.028]
	],[GOLD,STEEL_DARK,BRASS,GOLD,LEATHER,GOLD,BRASS],12)
	for i in 10:
		var y := -.102+.022*i
		shell([[y,.023,.023],[y+.004,.023,.023]],[BRASS],10)
	for j in [-1,1]:
		var n: Vector3 = Vector3.BACK*j
		leaf(Vector3(0,-.208,.02*j),Vector3(0,-.13,.03*j),.018,.016,n,GOLD,BRASS)
		stud(Vector3(0,-.165,.042*j),.01,FIRE)
		for s in [-1,1]:
			var prof = [
				[.147,.05,.021],[.247,.078,.022],[.311,.06,.019],
				[.356,.065,.018],[.485,.054,.017],[.922,.042,.012],
				[1.012,.036,.01],[1.174,0.,.0]
			]
			var prev = []
			for row in prof:
				var ring = []
				for facet in [[0.,.55],[.125,.58],[.19,1.0],[.24,1.0],[.72,.63],[1.,0.]]:
					ring.append(Vector3(s*row[1]*facet[0],row[0],j*row[2]*facet[1]))
				if prev:
					for k in 5:
						quad(prev[k],prev[k+1],ring[k+1],ring[k],[FIRE,STEEL_DARK,EDGE,SILVER,EDGE][k])
				prev=ring
			# Swept quillons in two layers with side guards flowing into the blade.
			var base := Vector3(0,.16,.022*j)
			var end := Vector3(.221*s,.225,0)
			var elbow := Vector3(.153*s,.14,.021*j)
			quad(Vector3(0,.102,0),Vector3(.149*s,.112,0),elbow,base,BRASS)
			tri(Vector3(.149*s,.112,0),end,elbow,GOLD)
			tri(elbow,end,Vector3(.114*s,.183,0),BRASS)
			quad(base,elbow,Vector3(.114*s,.183,0),Vector3(0,.215,0),GOLD)
			leaf(base,elbow,.027,.013,n,GOLD,STEEL_DARK)
			leaf(elbow,end,.013,.01,n,EDGE,GOLD)
			leaf(Vector3(.045*s,.143,.03*j),Vector3(.115*s,.265,.003*j),.018,.011,n,GOLD,BRASS)
			leaf(Vector3(0,.168,.04*j),Vector3(.054*s,.342,.018*j),.02,.012,n,BRASS,GOLD)
			leaf(Vector3(.012*s,.268,.028*j),Vector3(.031*s,.455,.015*j),.008,.005,n,BRASS,GOLD)
			for i in 3:
				stud(Vector3(s*(.074+.024*i),.154-.002*i,.033*j),.005,GOLD)
		leaf(Vector3(0,.075,.03*j),Vector3(0,.35,.023*j),.063,.032,n,GOLD,BRASS)
		leaf(Vector3(0,.117,.052*j),Vector3(0,.27,.049*j),.042,.016,n,JOINT,STEEL_DARK)
		leaf(Vector3(0,.132,.062*j),Vector3(0,.249,.061*j),.031,.018,n,CLOTH,FIRE)
		for i in 3:
			var y := .45+i*.091
			leaf(Vector3(0,y,.018*j),Vector3(0,y+.069,.018*j),.017-i*.002,.004,n,BRASS,GOLD)
			leaf(Vector3(0,y+.013,.022*j),Vector3(0,y+.052,.022*j),.007,.004,n,FIRE,FIRE)
