extends Node3D
## Draw ribbons in local 3D space. A dash stretches only as far as the hero moved.
const COLORS := [Color("19cfff"),Color("ff941d"),Color("a541ff"),Color("ff2137")]
var slot:int
var energy:=ShaderMaterial.new()
var light:=OmniLight3D.new()
var wake:=Node3D.new()
var edge:=Node3D.new()
var impact:=Node3D.new()

func setup(id:int,start:Vector3,heading:float):
	slot=id
	position=start
	rotation.y=heading
	energy.shader=preload("sword_light.gdshader")
	energy.set_shader_parameter("tint",COLORS[slot])
	add_child(wake)
	add_child(edge)
	add_child(impact)
	add_child(light)
	light.light_color=COLORS[slot]
	light.omni_range=4.6
	light.light_energy=0.
	light.shadow_enabled=false
	if id==1:
		crescent(2.53,1.12,.68,.14,1.7)
		crescent(2.78,1.15,.115,.14,1.48)
		crescent(2.05,.92,.24,.23,1.8)
		crescent(2.55,1.13,.17,-.13,1.34)
	elif id==3:
		for sign_x in [-1.,1.]:
			var diagonal:=Vector3(sign_x*1.32,1.47,.05)
			var side:=Vector3(-sign_x*.49,.49,0)
			ribbon(impact,[Vector3.UP*1.18-diagonal,Vector3.UP*1.18+diagonal],side,48)
			ribbon(impact,[Vector3.UP*1.23-diagonal,Vector3.UP*1.27+diagonal],side*.16,48)
		ribbon(impact,[Vector3(0,-.1,0),Vector3(0,4.8,0)],Vector3.RIGHT*.36,48)
	else:
		for i in 7:
			var points:=[]
			var a:=i*TAU/7.
			for j in 39:
				var f:=j/38.
				var theta:=a+f*(2.1 if slot==0 else 8.4)
				var r:float=(.24+.69*sin(f*PI))*(1.06 if slot==0 else .72)
				var p:=Vector3(cos(theta)*r,.92+sin(theta)*r*.76,f)
				if slot==2:
					p+=Vector3(sin(j*21.4+a),cos(j*5.71+a),0)*.115
				points.append(p)
			ribbon(wake,points,Vector3(cos(a),sin(a),0)*(.39 if i%2 else .12)*(.65 if slot==2 else 1.))
		for s in [-1.,1.]:
			ribbon(wake,[Vector3(.54*s,.07,0),Vector3(.4*s,.09,1.)],Vector3.RIGHT*.23,36)
		if id==0:
			crescent(1.28,1.13,.4,-.28,1.84)
			crescent(1.51,1.15,.11,-.28,1.57)
		else:
			for i in 4:
				var a:=i*PI/2.
				var v:=Vector3(cos(a),sin(a),0)
				ribbon(edge,[Vector3.UP*.9+v*.63,Vector3.UP*1.02+Vector3.BACK*1.65],v*.28,30)
	for i in 11:
		var a:=i*TAU/11.
		var dir:=Vector3(sin(a),cos(a),sin(a*4.)*.5)
		var center:=Vector3.UP*1.16
		var end:=center+dir*(1.13+.61*sin(i*47.))
		ribbon(impact,[center,end],Vector3(dir.y,-dir.x,0)*.075,18)

func draw_strip(parent:Node3D,vertices:PackedVector3Array):
	var mesh:=ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,energy)
	for i in vertices.size():
		var u:=floorf(i/2.)/(vertices.size()/2.-1.)
		mesh.surface_set_uv(Vector2(u,i%2))
		mesh.surface_add_vertex(vertices[i])
	mesh.surface_end()
	var node:=MeshInstance3D.new()
	node.mesh=mesh
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)

func ribbon(parent:Node3D,line:Array,side:Vector3,steps:=0):
	var vertices:=PackedVector3Array()
	if steps==0: steps=line.size()
	for i in steps:
		var t:=i/float(steps-1)
		var p:Vector3=line[0].lerp(line[1],t) if line.size()==2 else line[i]
		var width:=side*(.13+.87*sin(t*PI))
		vertices.append(p-width)
		vertices.append(p+width)
	draw_strip(parent,vertices)

func crescent(radius:float,h:float,width:float,tilt:float,angle:float):
	var vertices:=PackedVector3Array()
	for i in 72:
		var t:=i/71.
		var a:=lerpf(-angle,angle,t)
		var axis:=Vector3(sin(a),tilt*sin(a),cos(a))
		var center:=Vector3.UP*(h+.08*cos(2.*a))
		var side:=(axis+Vector3.UP*.43)*width*sin(t*PI)
		vertices.append(center+axis*radius-side)
		vertices.append(center+axis*radius+side)
	draw_strip(edge,vertices)

func sample(t:float,point:Vector3):
	var local:=to_local(point)
	var dash:=slot==0 or slot==2
	var flash:=smoothstep(.07,.32,t)*(1.-smoothstep(.57,.96,t))
	var peak:=1.-smoothstep(.015,.185,absf(t-.45))
	energy.set_shader_parameter("phase",t)
	energy.set_shader_parameter("intensity",flash)
	energy.set_shader_parameter("sweep",1.19 if dash else lerpf(.0,1.2,smoothstep(.14,.52,t)))
	light.position=local+Vector3(0,1.,.62)
	light.light_energy=flash*2.+peak*2.8
	if dash:
		wake.visible=local.length()>.12
		wake.rotation.y=atan2(local.x,local.z)
		var trail_length:=minf(3.35,local.length())
		wake.position=local-local.normalized()*trail_length
		wake.scale.z=maxf(.01,trail_length)
		edge.position=local
		impact.position=local+Vector3.BACK*.6
	elif slot==1:
		edge.rotation.y=lerpf(-.74,.37,smoothstep(.18,.67,t))
		edge.scale=Vector3.ONE*(.76+.3*smoothstep(.16,.55,t))
		impact.position=Vector3.BACK*1.73
	else:
		impact.position=local
	impact.scale=Vector3.ONE*(.4+.77*smoothstep(.25,.58,t))
	impact.visible=slot==3 or peak>.19
