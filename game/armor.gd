extends RefCounted
## Plates are modelled in skeleton rest space and batched as one skinned surface.
const STEEL = "58687a"
const EDGE = "b1c4cf"
const STEEL_DARK = "29374b"
const GOLD = "df9d4b"
const BRASS = "93502b"
const JOINT = "171926"
const LEATHER = "47262a"
const CLOTH = "991f33"
const FOLD = "590f24"
const FIRE = "ff8a27"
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
	var metal := color in [STEEL, EDGE, STEEL_DARK, GOLD, BRASS]
	st.set_color(Color(color))
	st.set_uv(Vector2(0.49 if metal else 0.04, 0.31 if metal else 0.8))
	st.set_uv2(Vector2(1 if color==FIRE else 0, 0))
	st.set_normal(frame.basis*normal)
	st.set_bones(PackedInt32Array([bone, 0, 0, 0]))
	st.set_weights(PackedFloat32Array([1, 0, 0, 0]))
	for p in [a, b, c]:
		st.add_vertex(frame*p)

func quad(a, b, c, d, col):
	tri(a, b, c, col)
	tri(a, c, d, col)

# Each row is height, half width, half depth, forward offset, chevron drop.
func shell(rows: Array, colors: Array, n:=12, span:=PI, phase:=0.0):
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
	for node in sk.get_children():
		if node.name=="M_Human_Body":
			var liner:=StandardMaterial3D.new()
			liner.albedo_color = Color(JOINT)
			node.material_override = liner
		elif node is MeshInstance3D:
			node.hide()
	torso()
	helm()
	for side in [-1, 1]:
		arm(side, "_l" if side>0 else "_r")
		leg(side, "_l" if side>0 else "_r")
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
	], [GOLD, BRASS, STEEL_DARK, STEEL, STEEL_DARK], 16)
	# Raised breastplate flutes and the guard's winged ember insignia.
	for s in [-1, 1]:
		var a = Vector3(s*.028, 1.36, .189)
		var b = Vector3(s*.183, 1.455, .093)
		var c = Vector3(s*.11, 1.351, .165)
		var d = Vector3(s*.04, 1.29, .173)
		tri(a, b, c, GOLD)
		tri(a, c, d, BRASS)
		tri(c, Vector3(s*.159, 1.354, .141), d, GOLD)
	at(Vector3(0, 1.355, .202))
	jewel(.064)
	at(Vector3(0, 1.51, -.02))
	shell([
		[-.088, .174, .168, 0, .04],
		[-.052, .196, .173, 0, .036],
		[.028, .143, .136],
		[.055, .122, .119]
	], [FOLD, CLOTH, FOLD], 16)
	shell([
		[-.061, .185, .192, 0, .028],
		[-.028, .183, .174, 0, .03],
		[.021, .168, .164],
		[.041, .137, .142]
	], [CLOTH, FOLD, CLOTH], 16)
	# Mantle across the back, with a brass border.
	at(Vector3(0, 0, -.01), Basis(Vector3.UP, PI))
	shell([
		[1.175, .182, .167, 0, .074],
		[1.188, .184, .169, 0, .074],
		[1.36, .247, .204],
		[1.471, .218, .17],
		[1.523, .146, .153]
	], [GOLD, FOLD, CLOTH, FOLD], 12, 1.24)
	at(Vector3(0, 1.323, -.222), Basis(Vector3.UP, PI))
	jewel(.062)

func jewel(size:float):
	var top = Vector3.UP*size*1.28
	var right = Vector3.RIGHT*size*.72
	for s in [-1, 1]:
		tri(-top, right*s, Vector3.BACK*.025, BRASS)
		tri(top, right*s, Vector3.BACK*.025, GOLD)
	var p = Vector3.BACK*.018
	for s in [-1, 1]:
		tri(p-top*.54, p+right*s*.51, Vector3.BACK*.039, CLOTH)
		tri(p+top*.54, p+right*s*.51, Vector3.BACK*.039, FIRE)

func helm():
	bind("Head")
	at(Vector3(0, 1.668, -.012))
	shell([
		[-.119, .085, .119],
		[-.035, .121, .137],
		[.045, .12, .145],
		[.103, .094, .109],
		[.14, .052, .065],
		[.15, 0, 0]
	], [STEEL_DARK, JOINT, STEEL, STEEL_DARK, STEEL], 16)
	shell([
		[-.113, .079, .155, 0, -.004],
		[-.103, .091, .164],
		[-.006, .123, .177, 0, -.001]
	], [BRASS, STEEL_DARK], 12, 1.77)
	shell([
		[.034, .13, .172, 0, .012],
		[.049, .131, .174, 0, .012],
		[.057, .122, .147, 0, .008]
	], [GOLD, STEEL_DARK], 16)
	for s in [-1, 1]:
		# Split bronze eyebrow and a cheek fin at the visor pivot.
		var brow = Vector3(s*.102, .047, .104)
		var fin = Vector3(s*.157, .135, -.031)
		var hinge = Vector3(s*.122, .006, .036)
		tri(brow, fin, hinge, BRASS)
		tri(brow, fin, Vector3(s*.125, .083, .025), GOLD)
		tri(fin, hinge, Vector3(s*.128, -.044, -.048), STEEL_DARK)
		tri(Vector3(0, -.003, .183), Vector3(s*.092, .024, .137), Vector3(s*.029, .017, .179), FIRE)
		stud(Vector3(.13*s, .009, .026), .019)
		for i in range(3):
			var x = s*(.024+i*.021)
			var p = Vector3(x, -.021, .179-.03*i*.5)
			quad(p, p+Vector3(.009*s, 0, -.004), p+Vector3(.006*s, -.055, -.014), p+Vector3(-.002*s, -.054, -.007), JOINT)
		tri(Vector3(.017*s, -.006, .182), Vector3(s*.095, .013, .129), Vector3(s*.027, .01, .18), FIRE)
		tri(Vector3(0, .077, .145), Vector3(s*.017, .017, .179), Vector3(0, -.112, .166), GOLD if s==1 else BRASS)
	# Fluted crest swept back over the crown.
	shell([
		[.052, .015, .151],
		[.123, .016, .123, -.016],
		[.158, .015, .073, -.018],
		[.164, 0, .058, -.019]
	], [GOLD], 8)
	shell([
		[.115, .026, .099, -.052],
		[.184, .032, .125, -.068],
		[.228, .026, .096, -.114],
		[.242, 0, .024, -.18]
	], [FOLD, CLOTH, FOLD], 10)
	for i in range(3):
		var z = -.162-i*.028
		tri(Vector3(0, .223, z+.094), Vector3(0, .228, z-.035), Vector3(.012, .032-i*.033, z-.042), CLOTH if i==1 else FOLD)

func arm(s:int, suffix:String):
	bind("upperarm"+suffix)
	var rot = Basis(Vector3.FORWARD, s*PI/2)
	at(Vector3(s*.184, 1.425, -.055), rot)
	shell([[0, .091, .1], [.17, .08, .087], [.25, .065, .07]], [JOINT, LEATHER])
	for i in 3:
		var r = .161-.019*i
		var y = .085+i*.061
		shell([
			[y-.135, .051, .05],
			[y-.09, r*.89, r*.9],
			[y-.025, r, r],
			[y-.013, r+.004, r+.004],
			[y, r-.004, r-.004],
			[y+.008, r*.7, r*.7]
		], [STEEL_DARK, STEEL if i==0 else STEEL_DARK, GOLD, BRASS, JOINT])
		for angle in [-.78, 0, .78, PI]:
			stud(Vector3(r*sin(angle), y-.04, r*cos(angle)), .011)
		if i==0:
			for sign_z in [-1, 1]:
				var peak = Vector3(0, -.121, r*.74*sign_z)
				var low = Vector3(0, .027, r*sign_z)
				for dx in [-1, 1]:
					var wing = Vector3(.091*dx, -.035, .141*sign_z)
					tri(peak, wing, Vector3(0, -.023, .17*sign_z), GOLD)
					tri(wing, low, Vector3(0, -.023, .17*sign_z), BRASS)
				stud(Vector3(0, -.023, .17*sign_z), .021, CLOTH)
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

func blade():
	bind("hand_r")
	frame = sk.get_bone_global_rest(bone)*Transform3D(Basis(Vector3.BACK, .55)*Basis(Vector3.RIGHT, PI/2), Vector3(-.036, .085, -.003))
	shell([
		[-.188, 0, 0],
		[-.146, .042, .042],
		[-.108, .022, .022],
		[.126, .021, .021],
		[.155, .046, .046]
	], [GOLD, BRASS, LEATHER, GOLD], 8)
	for i in 8:
		var y = -.095+.026*i
		shell([[y, .022, .022], [y+.007, .022, .022]], [BRASS], 8)
	for s in [-1, 1]:
		var p = Vector3(.206*s, .208, 0)
		stud(p, .019, GOLD)
		var a = Vector3(0, .108, .0)
		var b = Vector3(0, .197, 0)
		for j in [-1, 1]:
			var mid = Vector3(s*.135, .151, j*.025)
			tri(a, mid, p, BRASS)
			tri(b, mid, p, GOLD)
			tri(a, mid, b, GOLD)
			tri(Vector3(0, .18, 0), Vector3(s*.057, .29, 0), Vector3(0, .29, .019*j), STEEL)
			var x = Vector3(.057*s, .29, 0)
			var end = Vector3(.037*s, 1.023, 0)
			var center = Vector3(0, .29, .019*j)
			var tip = Vector3(0, 1.176, 0)
			quad(x, end, Vector3(0, 1.023, .011*j), center, STEEL)
			tri(end, Vector3(0, 1.023, .011*j), tip, STEEL)
			quad(x, end, end+Vector3(.012*s, 0, 0), x+Vector3(.012*s, 0, 0), EDGE)
			tri(end, end+Vector3(.012*s, 0, 0), tip, EDGE)
			tri(center, Vector3(s*.011, .356, .022*j), Vector3(0, .94, .014*j), FIRE)
			tri(Vector3(0, .21, .026*j), Vector3(s*.053, .291, .01*j), Vector3(0, .437, .022*j), BRASS)
			tri(Vector3(0, .27, .029*j), Vector3(s*.02, .319, .024*j), Vector3(0, .37, .026*j), FIRE)
	shell([[.089, 0, 0], [.176, .074, .058], [.309, 0, 0]], [BRASS, GOLD], 4)
	stud(Vector3(0, .176, .055), .025, FIRE)
	stud(Vector3(0, .176, -.055), .025, FIRE)
