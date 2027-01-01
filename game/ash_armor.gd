extends "res://armor.gd"
## Riveted masks, ember slits and broken axe heads of the foundry garrison.
var caster:=false
var captain:=false
const SCALE_MAIL:="302533"
const RED:="9d3026"
const BONE:="e8cf9f"

func forge():
	var hide:=StandardMaterial3D.new()
	hide.albedo_color=Color("395269" if caster else "524344" if captain else "52644b")
	hide.roughness=.93
	for part in sk.get_children():
		if part is MeshInstance3D:
			part.visible=part.name=="M_Human_Body"
			part.material_override=hide
	var accent:=GOLD if captain else SILVER if caster else BRASS
	var cloth:="314874" if caster else RED
	bind("pelvis")
	at(Vector3.ZERO)
	shell([[.71,.235,.187,0,.124],[.74,.238,.19,0,.12],[.96,.199,.162],[1.05,.179,.145]], [accent,cloth,SCALE_MAIL],12)
	shell([[.942,.212,.173],[.968,.218,.178],[1.04,.192,.164],[1.055,.19,.144]],[accent,LEATHER,accent],12)
	stud(Vector3(0,1.,.175),.048,accent)
	bind("spine_02")
	shell([[1.026,.162,.148],[1.19,.187,.163],[1.33,.203,.175]], [JOINT,SCALE_MAIL],12)
	bind("spine_03")
	shell([[1.259,.19,.161,0,.083],[1.275,.218,.18,0,.08],[1.412,.259,.184],[1.507,.161,.142],[1.546,.109,.118]], [accent,cloth,SCALE_MAIL,accent],12)
	for s in [-1,1]:
		leaf(Vector3(.2*s,1.46,.098),Vector3(0,1.267,.196),.038,.015,Vector3.BACK,accent,BRASS)
	stud(Vector3(0,1.368,.193),.062,JOINT)
	stud(Vector3(0,1.368,.216),.041,FIRE)
	bind("Head")
	at(Vector3(0,1.684,0))
	shell([[-.134,.076,.091],[-.108,.116,.146],[-.021,.135,.147],[-.009,.134,.145],[.022,.143,.144],[.046,.141,.14],[.123,.097,.103],[.185,.0,.0]],[accent,SCALE_MAIL,JOINT,JOINT,accent,cloth,SCALE_MAIL],12)
	for s in [-1,1]:
		leaf(Vector3(s*.107,.031,.11),Vector3(0,-.008,.158),.013,.017,Vector3.BACK,FIRE,FIRE)
		leaf(Vector3(s*.129,.062,.081),Vector3(0,.013,.166),.024,.021,Vector3.BACK,accent,BRASS)
		leaf(Vector3(s*.069,-.117,.115),Vector3(s*.082,-.041,.167),.021,.012,Vector3.BACK,BONE,accent)
	leaf(Vector3(0,-.124,.144),Vector3(0,.172,.041),.027,.045,Vector3.BACK,accent,SCALE_MAIL)
	for s in [-1,1]:
		var reach:=1.45 if captain else .73 if caster else 1.
		at(Vector3(s*.114,1.719,-.02),Basis(Vector3.BACK,-s*.45))
		shell([[0,.061,.06],[.041,.066,.063],[.133*reach,.042,.041,-.012],[.255*reach,0,0,-.099]],[accent,SCALE_MAIL,accent if caster else BONE],7)
	# Both horns belong to the head before either leg changes the active bone.
	if captain:
		at(Vector3(0,1.69,0))
		for s in [-1,1]:
			leaf(Vector3(s*.074,.031,.127),Vector3(s*.138,.214,-.018),.045,.021,Vector3.BACK,GOLD,BRASS)
			leaf(Vector3(s*.022,.011,.149),Vector3(s*.093,.163,.081),.02,.019,Vector3.BACK,FIRE,BRASS)
		leaf(Vector3(0,.017,.158),Vector3(0,.281,.012),.053,.026,Vector3.BACK,GOLD,BRASS)
		stud(Vector3(0,.09,.139),.032,FIRE)
	for s in [-1,1]:
		var suffix:="_l" if s>0 else "_r"
		bind("upperarm"+suffix)
		at(Vector3(s*.184,1.425,-.055),Basis(Vector3.FORWARD,s*PI/2))
		shell([[-.055,.09,.079],[-.016,.159,.163],[.089,.192,.184],[.151,.155,.16],[.169,.166,.167],[.2,.104,.097]], [SCALE_MAIL,cloth,SCALE_MAIL,accent,JOINT],10)
		if captain:
			shell([[-.053,.139,.154],[.041,.216,.218],[.066,.221,.223],[.096,.201,.206],[.184,.186,.192],[.207,.191,.198],[.222,.157,.168]], [SCALE_MAIL,GOLD,BRASS,RED,GOLD,JOINT],12)
			for side in [-1,1]:
				stud(Vector3(0,.103,side*.196),.054,GOLD)
				stud(Vector3(0,.103,side*.227),.036,FIRE)
		for j in (3 if captain else 1):
			var p:=Vector3(-s*(.138 if captain else .105),.08,(j-1)*.101 if captain else .0)
			leaf(p,p+Vector3(-s*(.213 if captain else .133),.13,(j-1)*.062 if captain else .0),.06,.064,Vector3.BACK,BONE,accent)
		bind("lowerarm"+suffix)
		at(Vector3(s*.466,1.425,-.067),Basis(Vector3.FORWARD,s*PI/2))
		shell([[.017,.088,.094],[.041,.09,.091],[.198,.068,.063],[.213,.074,.071]],[accent,SCALE_MAIL,accent],10)
		bind("thigh"+suffix)
		at(Vector3(s*.082,0,0))
		shell([[.475,.085,.096,-.03],[.68,.106,.107],[.91,.116,.121]],[JOINT,LEATHER],10)
		bind("calf"+suffix)
		shell([[.069,.069,.073],[.31,.086,.095],[.466,.094,.101],[.5,.099,.113],[.555,.04,.068]],[LEATHER,SCALE_MAIL,accent,SCALE_MAIL],10)
		bind("foot"+suffix)
		shell([[.001,.066,.141,.037],[.047,.085,.174,.044],[.119,.075,.129,.017],[.175,.046,.065]],[JOINT,SCALE_MAIL,LEATHER],10)
	bind("hand_r")
	frame=sk.get_bone_global_rest(bone)*Transform3D(Basis(Vector3.BACK,.54)*Basis(Vector3.RIGHT,PI/2),Vector3(-.036,.085,-.003))
	shell([[-.42 if caster else -.23,.036,.034],[-.16,.035,.036],[.51,.026,.027],[.55,.048,.046],[.846,.038,.039],[.955,.0,.0]],[accent,LEATHER,accent,SCALE_MAIL,accent],8)
	if caster:
		stud(Vector3(0,.76,0),.128,FIRE)
	for side in [-1,1]:
		for face in [-1,1]:
			var normal:Vector3=Vector3.BACK*face
			if caster:
				leaf(Vector3(0,.51,0),Vector3(side*.175,.953,0),.052,.032,normal,accent,BRASS)
			else:
				var root:=Vector3(0,.693,face*.04)
				var tip:=Vector3(side*(.34 if captain else .259),.685,0)
				var a:=tip+Vector3(-side*.071,.265,0)
				var b:=tip+Vector3(-side*.05,-.256,0)
				var mid:=tip+Vector3(-side*.049,.0,face*.042)
				quad(root,a,mid,b,SCALE_MAIL)
				quad(a,tip,b,mid,EDGE if not captain else FIRE)
				leaf(root,mid,.041,.026,normal,accent,BRASS)
