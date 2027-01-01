extends RefCounted
## One batch per animated bone, including studs, bevels and stones.
const IRON:=Color("352940")
const STEEL:=Color("605370")
const GOLD:=Color("e5a351")
const BRONZE:=Color("95502d")
const RUBY:=Color("c3221c")
var batch:=SurfaceTool.new()
var material:=ShaderMaterial.new()

func _init():
	material.shader=preload("regalia.gdshader")
	material.set_shader_parameter("oxide",preload("materials/rusty_metal_02_Diffuse.jpg"))
	material.set_shader_parameter("relief",preload("materials/rusty_metal_02_nor_gl.jpg"))
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)

func attach(parent:Node3D):
	batch.index()
	batch.generate_tangents()
	var part:=MeshInstance3D.new()
	part.mesh=batch.commit()
	part.material_override=material
	parent.add_child(part)
	batch.clear()
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)

func facet(a:Vector3,b:Vector3,c:Vector3,color:Color):
	var normal:=(c-a).cross(b-a).normalized()
	if normal.length_squared()<.1: return
	batch.set_color(color)
	batch.set_normal(normal)
	batch.set_uv2(Vector2(float(color==RUBY),0))
	var tangent:=Vector3.UP.cross(normal)
	if tangent.length_squared()<.001: tangent=Vector3.RIGHT
	tangent=tangent.normalized()
	var bitangent:=normal.cross(tangent)
	for v:Vector3 in [a,b,c]:
		batch.set_uv(Vector2(v.dot(tangent),v.dot(bitangent))*3.)
		batch.add_vertex(v)

# Profile entries contain height and radius in skeleton rest space.
func bands(profile:Array,colors:Array,frame:=Transform3D.IDENTITY,steps:=16):
	var last:=PackedVector3Array()
	for i in profile.size():
		var ring:=PackedVector3Array()
		for j in steps+1:
			var a:=TAU*j/steps
			var pos:=frame*Vector3(profile[i][1]*sin(a),profile[i][0],profile[i][1]*cos(a))
			ring.append(pos)
			if j>0 and i>0:
				facet(last[j-1],ring[j-1],pos,colors[i-1])
				facet(last[j-1],pos,last[j],colors[i-1])
		last=ring

func diadem(head:Node3D):
	bands([[-.051,.204],[-.041,.23],[-.032,.231],[-.026,.225],[.024,.221],[.029,.229],[.04,.228],[.052,.211],[.086,.177],[.117,.113],[.147,0]],[BRONZE,GOLD,BRONZE,IRON,BRONZE,GOLD,BRONZE,STEEL,IRON,STEEL],Transform3D.IDENTITY,24)
	for i in 12:
		var angle:=i*TAU/12.
		var axis:=Vector3(sin(angle),0,cos(angle))
		var crossbar:=axis.cross(Vector3.UP)
		var high:=i%2==0
		var h:=.256 if i==0 else (.21 if high else .147)
		var point:=axis*(.252 if high else .22)+Vector3.UP*h
		var base:=axis*.221+Vector3.UP*.039
		var ridge:=axis*.249+Vector3.UP*.073
		for s in [-1.,1.]:
			var outer:Vector3=base+crossbar*.06*s
			var notch:Vector3=base+crossbar*.043*s+Vector3.UP*.017
			facet(outer,point,notch,GOLD)
			facet(notch,point,ridge,BRONZE if s>0 else STEEL)
			facet(base,outer,notch,BRONZE)
			facet(base,notch,ridge,GOLD)
		var socket:=Transform3D(Basis(Vector3.UP,angle)*Basis(Vector3.RIGHT,PI/2),axis*.223)
		var r:=.051 if i==0 else (.033 if high else .018)
		bands([[-.008,r],[.008,r*1.17],[.014,r*.83],[.021,r*.73],[.034,0]],[BRONZE,GOLD,IRON,RUBY if high else GOLD],socket,4)
	bands([[.132,.048],[.149,.057],[.164,.041],[.197,0]],[GOLD,BRONZE,RUBY],Transform3D.IDENTITY,8)
	attach(head)

func shoulder(parent:Node3D):
	bands([[-.094,.127],[-.078,.158],[-.066,.159],[-.043,.141],[-.028,.168],[-.016,.169],[.038,.158],[.059,.156],[.067,.151],[.113,.094],[.124,.064],[.125,0]],[IRON,GOLD,STEEL,IRON,GOLD,IRON,STEEL,GOLD,IRON,BRONZE,STEEL])
	for i in 8:
		var rot:=Basis(Vector3.UP,TAU*i/8.)
		var spike:=Transform3D(rot*Basis(Vector3.RIGHT,.85),rot*Vector3(0,.067,.118))
		bands([[0,.033],[.018,.038],[.101,0]],[GOLD,BRONZE],spike,6)
	bands([[.117,.054],[.14,.05],[.227,0]],[BRONZE,GOLD],Transform3D.IDENTITY,7)
	attach(parent)

func cuff(parent:Node3D):
	var frame:=Transform3D(Basis(Vector3.BACK,PI/2),Vector3.ZERO)
	bands([[-.061,.055],[-.053,.087],[-.043,.088],[-.037,.078],[-.008,.081],[.003,.084],[.042,.081],[.052,.09],[.063,.085],[.068,.052]],[BRONZE,GOLD,STEEL,IRON,BRONZE,IRON,GOLD,BRONZE,STEEL],frame,12)
	attach(parent)

func belt(parent:Node3D):
	bands([[-.054,.15],[-.042,.176],[-.031,.179],[.031,.168],[.042,.17],[.051,.158]],[BRONZE,GOLD,IRON,GOLD,BRONZE])
	for j in range(-2,3):
		var rot:=Basis(Vector3.UP,j*.41)
		var tab:=Transform3D(rot*Basis(Vector3.RIGHT,PI/2),rot*Vector3(0,0,.17))
		var r:=.048 if j==0 else .017
		bands([[-.009,r],[.014,r],[.019,r*.68],[.028,0]],[BRONZE,GOLD,RUBY if j==0 else GOLD],tab,4)
	attach(parent)
