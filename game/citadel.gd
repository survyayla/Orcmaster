extends Node3D
## Kırık Kapı: all stonework shares one mesh. Local bays face the centre.
const PILLAR = "37354b"
const WALL = "29283c"
const SHADOW = "131526"
const RIM = "57556a"
const TRIM = "986543"
const METAL = "563e39"
const STEPS = "323343"
const LIGHT = "ff9949"
const FLAG = "65152d"
const GLASS = "ffa754"
var basis_local := Transform3D.IDENTITY
var batch := SurfaceTool.new()
var rng := RandomNumberGenerator.new()
var texture: NoiseTexture2D
var fire_material: ShaderMaterial
var has_route := false

func _ready():
	rng.seed=31871
	var noise:=FastNoiseLite.new()
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency=.028
	noise.fractal_octaves=5
	texture=NoiseTexture2D.new()
	texture.noise=noise
	texture.seamless=true
	texture.width=512
	texture.height=512
	fire_material=ShaderMaterial.new()
	fire_material.shader=preload("res://fire.gdshader")
	fire_material.set_shader_parameter("smoke",texture)
	build_floor()
	atmosphere()
	build_bays()

func build_bays():
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		basis_local=Transform3D(Basis(Vector3.UP,i*PI/2),Vector3.ZERO)
		arcade(i)
		distant_roofs()
	finish_mesh()

func finish_mesh() -> MeshInstance3D:
	batch.index()
	var shell:=MeshInstance3D.new()
	shell.mesh=batch.commit()
	var stone:=ShaderMaterial.new()
	stone.shader=preload("res://stone.gdshader")
	stone.set_shader_parameter("grain",texture)
	shell.material_override=stone
	add_child(shell)
	batch=SurfaceTool.new()
	return shell

func build_floor():
	var ground:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(21,21) if has_route else Vector2(24,24)
	ground.mesh=plane
	var stone:=ShaderMaterial.new()
	stone.shader=preload("res://floor.gdshader")
	stone.set_shader_parameter("grain",texture)
	ground.material_override=stone
	add_child(ground)

func atmosphere():
	var world:=WorldEnvironment.new()
	world.name="Sky"
	var env:=Environment.new()
	var sky:=Sky.new()
	var paint:=ShaderMaterial.new()
	paint.shader=preload("res://dusk.gdshader")
	paint.set_shader_parameter("clouds",texture)
	sky.sky_material=paint
	sky.radiance_size=Sky.RADIANCE_SIZE_128
	env.sky=sky
	env.background_mode=Environment.BG_SKY
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("afbedd")
	env.ambient_light_energy=.46
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled=true
	env.fog_light_color=Color("566c94")
	env.fog_light_energy=.71
	env.fog_sky_affect=.17
	env.fog_mode=Environment.FOG_MODE_DEPTH
	env.fog_depth_begin=4.0
	env.fog_depth_end=45.0
	env.fog_depth_curve=.89
	env.fog_density=.91
	world.environment=env
	add_child(world)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-43,145,0)
	sun.light_color=Color("ffdfba")
	sun.light_energy=1.15
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=19
	sun.shadow_bias=.058
	add_child(sun)
	var moon:=DirectionalLight3D.new()
	moon.rotation_degrees=Vector3(-22,-43,0)
	moon.light_color=Color("90caff")
	moon.light_energy=1.16
	add_child(moon)

func tri(a:Vector3,b:Vector3,c:Vector3,col:String):
	var n:=(c-a).cross(b-a).normalized()
	if n.length_squared()<.1:
		return
	batch.set_normal(basis_local.basis*n)
	batch.set_color(Color(col))
	batch.set_uv2(Vector2(float(col==GLASS),float(col==TRIM or col==METAL)))
	for point in [a,b,c]:
		batch.add_vertex(basis_local*point)

func quad(a,b,c,d,col):
	tri(a,b,c,col)
	tri(a,c,d,col)

func box(p:Vector3,dims:Vector3,col:String,rot:=Basis.IDENTITY):
	var pts:=[]
	for i in 8:
		var v:=Vector3(1 if i&1 else -1,1 if i&2 else -1,1 if i&4 else -1)
		pts.append(p+rot*(dims*v*.5))
	for f in [[4,6,7,5],[1,3,2,0],[0,2,6,4],[5,7,3,1],[2,3,7,6],[0,4,5,1]]:
		quad(pts[f[0]],pts[f[1]],pts[f[2]],pts[f[3]],col)

func lathe(p:Vector3,profile:Array,colors:Array,sides:=10):
	var last:=[]
	for i in profile.size():
		var ring:=[]
		for j in sides+1:
			var a:=j*TAU/sides
			var q:=p+Vector3(sin(a)*profile[i][1],profile[i][0],cos(a)*profile[i][1])
			ring.append(q)
			if i>0 and j>0:
				quad(last[j-1],ring[j-1],q,last[j],colors[(i-1)%colors.size()])
		last=ring

func beam(a:Vector3,b:Vector3,r:float,d:float,col:String):
	var dir:=b-a
	box((a+b)/2.,Vector3(dir.length()+.012,r,d),col,Basis(Vector3.BACK,atan2(dir.y,dir.x)))

func ogive(x:float,z:float,base:float,w:float,h:float,r:float,d:float,col:String):
	for s in [-1,1]:
		var old:=Vector3(x+w*s,base,z)
		for j in range(1,9):
			var theta:=j*PI/24
			var point:=Vector3(x+s*w*(2*cos(theta)-1.),base+h*sin(theta)/.8660254,z)
			beam(old,point,r,d,col)
			old=point

func arcade(index:int):
	var exit_bay := index==0 and has_route
	for i in 3:
		for x in ([-6.25,6.25] if exit_bay else [0.]):
			var width := 8.5 if exit_bay else 21.
			box(Vector3(x,.075+.15*i,-10.54-.3*i),Vector3(width,.15,2.7),STEPS)
			box(Vector3(x,.141+.15*i,-9.19-.3*i),Vector3(width,.021,.044),METAL)
	for j in range(-2,3):
		var x:=j*4.0
		var gate:=index%2==0 and j==0
		if gate:
			if not exit_bay:
				portcullis()
		else:
			box(Vector3(x,.65,-10.64),Vector3(4,.41,.7),WALL)
			box(Vector3(x,.89,-10.64),Vector3(4,.08,.81),RIM)
			for k in range(-3,4):
				box(Vector3(x+k*.43,.68,-10.25),Vector3(.19,.19,.044),TRIM,Basis(Vector3.BACK,PI/4))
		ogive(x,-10.68,3.32,2.0,2.66,.5,.76,WALL)
		ogive(x,-10.22,3.32,2.0,2.66,.16,.21,RIM)
		ogive(x,-10.18,3.32,1.88,2.48,.055,.16,TRIM)
		ogive(x,-10.61,3.32,1.72,2.35,.12,.31,PILLAR)
		if not gate:
			for sign_x in [-1,1]:
				ogive(x+sign_x*.85,-10.87,3.2,.85,1.38,.09,.18,PILLAR)
			lathe(Vector3(x,0,-10.88),[[.83,.14],[1,.07],[3.05,.07],[3.22,.14]],[PILLAR],8)
		if abs(j)==1:
			brazier(Vector3(x,.29,-9.57))
		if gate and exit_bay:
			continue
		for k in 4:
			var xx:=x+rng.randf_range(-1.4,1.4)
			var h:=rng.randf_range(.13,.39)
			lathe(Vector3(xx,.46,-10.04),[[0,.057],[h,.057],[h,.0]],[TRIM],6)
			lathe(Vector3(xx,h+.46,-10.04),[[0,0],[.052,.036],[.162,0]],[GLASS],5)
	for j in range(-2,3):
		pier(4.*j-2)
	box(Vector3(0,6.38,-10.65),Vector3(21,.53,.97),PILLAR)
	box(Vector3(0,6.71,-10.65),Vector3(21,.16,1.15),TRIM)

func pier(x:float):
	var p:=Vector3(x,0,-10.47)
	box(p+Vector3.UP*3.5,Vector3(.88,6.5,.97),WALL)
	lathe(p,[[.28,.922],[.57,.922],[.69,.82],[.86,.78],[1.,.64],[3.08,.64],[3.24,.79],[3.42,.84],[3.58,.64],[6.1,.61],[6.51,.85],[6.86,.71],[9.,0]],[WALL,RIM,WALL,TRIM,PILLAR,TRIM,WALL,RIM,WALL,WALL,RIM,SHADOW],8)
	for s in [-1,1]:
		lathe(p+Vector3(.468*s,0,.32),[[.84,.17],[1.15,.119],[3.01,.119],[3.12,.173],[3.28,.173],[3.42,.235]],[METAL,PILLAR,TRIM,WALL,METAL],8)
		box(p+Vector3(.281*s,2.12,.595),Vector3(.027,1.79,.033),TRIM)
	banner(p+Vector3(0,3.17,.813))

func banner(p:Vector3):
	box(p,Vector3(1.05,.055,.043),TRIM)
	for s in [-1,1]:
		var x: float = s*.417
		quad(p,p+Vector3(x,0,0),p+Vector3(x,-1.43,.01),p+Vector3(0,-1.94,.028),FLAG)
		beam(p+Vector3(x*.93,0,.024),p+Vector3(x*.93,-1.416,.024),.02,.021,TRIM)
		beam(p+Vector3(x*.93,-1.416,.024),p+Vector3(0,-1.88,.036),.023,.014,TRIM)
		beam(p+Vector3(.028*s,-.72,.036),p+Vector3(.272*s,-.54,.036),.074,.02,TRIM)
		beam(p+Vector3(.028*s,-.81,.036),p+Vector3(.206*s,-.69,.036),.036,.02,TRIM)
	for j in 2:
		var size:=.247-j*.079
		box(p+Vector3(0,-.886,.042+j*.02),Vector3(size,size,.024),TRIM if j==0 else FLAG,Basis(Vector3.BACK,PI/4))
	beam(p+Vector3(0,-.4,.09),p+Vector3(0,-1.26,.09),.037,.027,TRIM)

func portcullis():
	box(Vector3(0,2.798,-11.27),Vector3(4.2,5.4,.37),SHADOW)
	for i in range(-8,9):
		var x:=i*.215
		box(Vector3(x,2.11,-10.97),Vector3(.161,3.58,.19),WALL if i%2 else PILLAR)
		if i%3==0:
			box(Vector3(x,2.03,-10.84),Vector3(.045,3.2,.05),METAL)
	for y in [.92,2.63,3.45]:
		box(Vector3(0,y,-10.742),Vector3(3.71,.111,.19),METAL)
		for k in range(-5,6):
			box(Vector3(k*.301,y,-10.628),Vector3(.056,.056,.05),TRIM,Basis(Vector3.BACK,PI/4))
	for s in [-1,1]:
		box(Vector3(s*.084,1.96,-10.63),Vector3(.064,3.18,.08),TRIM)
		beam(Vector3(s*.07,.55,-10.58),Vector3(s*1.48,1.98,-10.58),.15,.087,METAL)
		beam(Vector3(s*.07,3.31,-10.58),Vector3(s*1.48,1.98,-10.58),.15,.087,METAL)
	var c:=Vector3(0,4.21,-10.72)
	for k in 16:
		var v:=Vector3.RIGHT.rotated(Vector3.BACK,k*TAU/16)
		var w:=Vector3.RIGHT.rotated(Vector3.BACK,(k+1)*TAU/16)
		tri(c,c+v*.81,c+w*.81,GLASS if k%2 else TRIM)
		beam(c+Vector3.BACK*.089,c+v*.81+Vector3.BACK*.089,.045,.07,WALL)
		beam(c+v*.81,c+w*.81,.122,.13,METAL)
		beam(c+v*.49,c+w*.49,.048,.104,TRIM)

func distant_roofs():
	for i in range(-12,13):
		var p:=Vector3(i*2.82+rng.randf_range(-1.,1.),0,-rng.randf_range(22.,43.))
		var h:=rng.randf_range(.15,6.)
		var r:=rng.randf_range(.78,1.9)
		lathe(p,[[-6,r],[h,r],[h+.27,r*1.12],[h+3.*r,.14],[h+4*r,0]],[SHADOW,WALL,SHADOW,SHADOW],7)
		for j in range(3):
			for side in [-1,1]:
				if rng.randf()>.36:
					box(p+Vector3(.33*side,h-.62-1.32*j,r*.935),Vector3(.147,.49,.14),GLASS)
	for i in range(-10,11):
		var p:=Vector3(i*5.,-6,-39.)
		var h:=rng.randf_range(7.,17.)
		lathe(p,[[-10,11],[h*.6,5.8],[h,.0]],[PILLAR,WALL],7)

func brazier(p:Vector3):
	lathe(p,[[0,.51],[.17,.51],[.26,.36],[.48,.26],[.66,.28],[.76,.38],[.89,.41],[1.17,.609],[1.27,.609],[1.26,.0]],[SHADOW,TRIM,METAL,SHADOW,TRIM,SHADOW,METAL,TRIM,GLASS],12)
	for j in 12:
		var a:=TAU*j/12.
		var q:=p+Vector3(.57*cos(a),1.16,.57*sin(a))
		lathe(q,[[0,.045],[.32,.064],[.49,0]],[TRIM,METAL],5)
	var torch:=MeshInstance3D.new()
	var plane:=QuadMesh.new()
	plane.size=Vector2(1.79,2.17)
	torch.mesh=plane
	torch.material_override=fire_material
	torch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(torch)
	torch.position=basis_local*(p+Vector3.UP*2.16)
