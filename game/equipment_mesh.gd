extends "res://armor.gd"
## Keep the original skin and socket. These overlays share the rest space
## of the original plates and are batched into the same skinned mesh.
const Gear=preload("res://gear.gd")
const Slot=Gear.Slot
const PALETTES=[
	{STEEL:"63332c",STEEL_DARK:"291923",SILVER:"f4b078",EDGE:"ffeabd",GOLD:"ffab4e",BRASS:"bc5230",CLOTH:"a5210e",FOLD:"50141b",FIRE:"ff5508"},
	{STEEL:"537eac",STEEL_DARK:"133359",SILVER:"b9edff",EDGE:"f8ffff",GOLD:"c5f2ff",BRASS:"639fcb",CLOTH:"126dad",FOLD:"092f62",FIRE:"2ae9ff"},
	{STEEL:"473366",STEEL_DARK:"1c142e",SILVER:"a577dd",EDGE:"f5d8ff",GOLD:"deb06e",BRASS:"885637",CLOTH:"611888",FOLD:"341547",FIRE:"cc50ff"}
]
var pieces:Array
var kind:int

func _init(slots:Array):
	pieces=slots.duplicate()

func select(slot:int):
	kind=pieces[slot]
	palette={} if kind<0 else PALETTES[kind]
	at(Vector3.ZERO)

func forge():
	if not sk.has_node("EmberGuard"): portrait()
	select(Slot.CHEST)
	torso()
	if kind>=0: breast()
	select(Slot.HEAD)
	helm()
	if kind>=0: crown()
	for side in [-1,1]:
		var suffix:="_l" if side>0 else "_r"
		select(Slot.CHEST)
		shoulder(side,suffix)
		if kind>=0: crest(side,suffix)
		select(Slot.ARMS)
		arm(side,suffix)
		if kind>=0: vambrace(side,suffix)
		select(Slot.LEGS)
		leg(side,suffix)
		if kind>=0: tasset(side,suffix)
		select(Slot.BOOTS)
		boot(side,suffix)
		if kind>=0: greave(side,suffix)
	select(Slot.SWORD)
	if kind<0: blade()
	else: sword()

func refit(skeleton:Skeleton3D):
	sk=skeleton
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	forge()
	st.index()
	sk.get_node("EmberGuard").mesh=st.commit()

func crown():
	bind("Head")
	at(Vector3(0,1.724,-.001))
	shell([[-.014,.094,.113,0,.012],[.001,.098,.115],[.023,.097,.112],[.029,.09,.107]],[GOLD,STEEL_DARK,GOLD],24)
	for s in [-1,1]:
		var base:=Vector3(.077*s,0.,.044)
		leaf(base,base+Vector3(.018*s,-.114,-.021),.026,.012,Vector3(s,0,.3),BRASS,GOLD)
		if kind==2:
			var old:=frame
			frame=frame.translated_local(base).rotated_local(Vector3.BACK,-s*.55)
			shell([[0,.05,.05],[.026,.048,.05],[.081,.037,.034,-.025],[.11,.03,.03,-.023],[.145,.019,.021,.0],[.206,0,0,.07]],[GOLD,STEEL_DARK,BRASS,STEEL,GOLD],9)
			frame=old
		else:
			for k in (3 if kind==0 else 5):
				var p:=base+Vector3(.009*s,-.009*k,-.006*k)
				var tip:=p+Vector3(s*(.032+.015*k),.126-.023*k,-.043*k)
				leaf(p,tip,.021,.014,Vector3.BACK,GOLD,STEEL)
				leaf(p,tip,.016,.006,Vector3(s,0,0),FIRE,BRASS)
		for k in 2:
			leaf(Vector3(s*.008,.0,.115),Vector3(s*(.04+k*.036),.067+.034*k,.07),.012,.01,Vector3.BACK,GOLD,BRASS)
	leaf(Vector3(0,-.016,.12),Vector3(0,.122,.091),.028,.017,Vector3.BACK,GOLD,STEEL)
	stud(Vector3(0,.029,.133),.017,FIRE)

func breast():
	bind("spine_03")
	at(Vector3.ZERO)
	for s in [-1,1]:
		for j in (kind+2):
			var p:=Vector3(s*(.04+j*.013),1.292+j*.026,.192)
			var q:=Vector3(s*(.163+j*.015),1.34+j*.04,.15-j*.015)
			leaf(p,q,.019,.01,Vector3.BACK,STEEL,GOLD)
			leaf(p+Vector3.BACK*.01,q,.005,.006,Vector3.BACK,FIRE,BRASS)
		leaf(Vector3(0,1.427,.203),Vector3(.157*s,1.507,.118),.024,.013,Vector3.BACK,GOLD,BRASS)
	leaf(Vector3(0,1.224,.188),Vector3(0,1.457,.218),.044,.022,Vector3.BACK,GOLD,BRASS)
	at(Vector3(0,1.36,.231))
	jewel([.052,.043,.06][kind])

func crest(s:int,suffix:String):
	bind("upperarm"+suffix)
	at(Vector3(.184*s,1.425,-.055),Basis(Vector3.FORWARD,s*PI/2))
	for k in (4 if kind==1 else 3):
		var p:=Vector3(-s*.12,.03+.026*k,.088-.054*k)
		var q:=p+Vector3(-s*(.096+.02*k),.093+.02*k,-.044)
		if kind==1: q=p+Vector3(-s*(.052+.032*k),.146+.014*k,-.131)
		if kind==2: q=p+Vector3(-s*(.18-.041*k),.087+k*.04,-.03)
		leaf(p,q,.048,.026,Vector3.BACK,GOLD,STEEL)
		leaf(p,q,.04,.023,Vector3.FORWARD,BRASS,STEEL)
		leaf(p+Vector3.BACK*.022,q,.009,.009,Vector3.BACK,FIRE,EDGE)

func vambrace(s:int,suffix:String):
	bind("lowerarm"+suffix)
	at(Vector3(s*.466,1.425,-.067),Basis(Vector3.FORWARD,s*PI/2))
	for j in (2+kind):
		var y:=.062+j*.042
		shell([[y,.095,.102,.008],[y+.01,.099,.106,.008],[y+.042,.079,.092,.016]],[GOLD,STEEL],12)
		var p:=Vector3(-s*.055,y,.086)
		leaf(p,p+Vector3(-s*.09,-.064,.014),.024,.014,Vector3.BACK,BRASS,GOLD)
	stud(Vector3(0,.137,.122),.022,FIRE)

func tasset(s:int,suffix:String):
	bind("thigh"+suffix)
	at(Vector3(.082*s,0,0))
	for i in (kind+2):
		var p:=Vector3(s*.012,.625+.068*i,.178)
		leaf(p,p+Vector3(s*.095,.079,.0),.019,.012,Vector3.BACK,BRASS,GOLD)
		leaf(p,p+Vector3(-s*.055,.053,.0),.015,.011,Vector3.BACK,GOLD,STEEL)
		stud(p,.009,FIRE)
	leaf(Vector3(.105*s,.942,.055),Vector3(.113*s,.56+.05*kind,.052),.067,.029,Vector3(s,0,0),STEEL,GOLD)

func greave(s:int,suffix:String):
	bind("calf"+suffix)
	at(Vector3(.082*s,0,-.038))
	for j in (2+kind):
		var p:=Vector3(0,.15+j*.063,.092)
		leaf(p,p+Vector3(s*.091,.115,-.038),.023,.013,Vector3.BACK,GOLD,BRASS)
		leaf(p,p+Vector3(-s*.065,.072,-.015),.017,.009,Vector3.BACK,STEEL,GOLD)
	at(Vector3(.082*s,.503,.101))
	jewel(.039)
	bind("foot"+suffix)
	at(Vector3(.082*s,0,0))
	shell([[.03,.088,.175,.026],[.05,.09,.174,.026],[.069,.085,.154,.018]],[GOLD,STEEL],14)
	leaf(Vector3(0,.06,.195),Vector3(0,.119,.097),.039,.013,Vector3.UP,GOLD,BRASS)

func sword():
	bind("hand_r")
	frame=sk.get_bone_global_rest(bone)*Transform3D(Basis(Vector3.BACK,.54)*Basis(Vector3.RIGHT,PI/2),Vector3(-.036,.085,-.003))
	shell([[-.242,0,0],[-.189,.043,.043],[-.132,.025,.025],[.118,.024,.024],[.17,.072,.058],[.232,.054,.039]],[GOLD,STEEL,LEATHER,GOLD,BRASS],12)
	for j in 8:
		var h:=-.13+j*.032
		shell([[h,.026,.026],[h+.006,.026,.026]],[GOLD],10)
	var outline:Array=[
		[[.17,.068],[.34,.105],[.401,.082],[.77,.079],[.94,.089],[1.174,0.]],
		[[.17,.064],[.33,.071],[.4,.044],[.83,.039],[1.174,0.]],
		[[.17,.08],[.295,.12],[.42,.066],[.68,.042],[.91,.069],[1.018,.045],[1.174,0.]]
	][kind]
	for side in [-1,1]:
		for face in [-1,1]:
			var n:=Vector3.BACK*float(face)
			var last:=[]
			for row in outline:
				var ring:=[]
				for k in 5:
					ring.append(Vector3(side*row[1]*[0.,.13,.28,.74,1.][k],row[0],face*[.025,.024,.021,.014,0.][k]*minf(1.,row[1]*30.)))
				if last:
					for k in 4:
						quad(last[k],last[k+1],ring[k+1],ring[k],[FIRE,BRASS,STEEL,EDGE][k])
				last=ring
			var root:=Vector3(0,.164,face*.034)
			var wing:=Vector3(side*[.201,.177,.211][kind],[.118,.267,.2][kind],0)
			leaf(root,wing,.053,.028,n,GOLD,BRASS)
			leaf(wing*.84,wing+Vector3(.008*side,.092,.0),.028,.018,n,GOLD,EDGE)
			leaf(root,Vector3(side*.1,.349,.027*face),.031,.024,n,BRASS,GOLD)
			for k in (kind+2):
				leaf(Vector3(0,.35+.091*k,face*.028),Vector3(side*.038,.42+.091*k,face*.023),.009,.004,n,GOLD,FIRE)
	for face in [-1.,1.]:
		var n:Vector3=Vector3.BACK*face
		leaf(Vector3(0,.08,.053*face),Vector3(0,.31,.056*face),.056,.04,n,GOLD,BRASS)
		stud(Vector3(0,.174,.096*face),.032,FIRE)
