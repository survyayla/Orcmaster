extends Node
## A checkpoint starts only when the player physically enters its section.
## Z decreases along the route. Every other boundary is a portcullis.
const Enemy=preload("res://raider.gd")
const AXE=Enemy.Kind.AXE
const MAGE=Enemy.Kind.MAGE
const BOSS=Enemy.Kind.FOREMAN
const WAVES=[
	[AXE,AXE],
	[AXE,MAGE],
	[MAGE,AXE,AXE],
	[AXE,AXE,MAGE],
	[MAGE,AXE,AXE,MAGE],
	[AXE,MAGE,AXE,AXE],
	[MAGE,AXE,MAGE,AXE,AXE],
	[BOSS]
]
const NAMES=["Kırık Kapı","Taş Kemer","Taş Nöbetçiler","Ayaz Galerisi","Safir Mührü","Cüruf Yolu","Demir Geçit","Son Ocak"]
const BACK=[8.,-12.2,-23.45,-36.8,-49.5,-64.8,-77.5,-92.8]
const FRONT=[-8.7,-20.65,-33.3,-48.,-61.3,-76.,-89.3,-111.]
const WIDTH=[8.,4.06,4.06,6.37,6.37,4.94,4.94,8.03]
const GATE=[0,-1,1,-1,2,-1,3,-1]
var max_hp:=500
var arena
var room
var ui
var enemies:Array[Enemy]=[]
var wave:=0
var health:=max_hp
var cleared:=false
var ended:=false
var spacing:=0.
var invincibility:=0.
var barrier:MeshInstance3D
var path:MeshInstance3D
var banner_time:=0.
var trauma:=0.
var reinforcements:=false
var total:=0
var time:=0.
var hits:Array[Dictionary]=[]

func make_seal(shape:int)->MeshInstance3D:
	var seal:=MeshInstance3D.new()
	seal.mesh=PlaneMesh.new()
	seal.mesh.size=Vector2.ONE
	var material:=ShaderMaterial.new()
	material.shader=preload("res://seal.gdshader")
	material.set_shader_parameter("shape",shape)
	seal.material_override=material
	seal.visible=false
	seal.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(seal)
	return seal

func setup(owner_scene,route):
	arena=owner_scene
	max_hp=arena.attributes.hp
	health=max_hp
	arena.foes=enemies
	room=route
	barrier=make_seal(2)
	barrier.rotation.x=-PI/2
	path=make_seal(3)
	path.scale=Vector3(1.27,1.,2.18)
	ui=preload("res://expedition_hud.gd").new()
	ui.game=self
	arena.hud.add_child(ui)
	ui.setup()
	arena.body.position.z=4.8
	start_wave()

func spawn(role:int,x:float,z:float):
	var foe:=Enemy.new()
	add_child(foe)
	foe.position=Vector3(x,0,z)
	foe.setup(role,enemies.size(),make_seal(0))
	enemies.append(foe)

func start_wave():
	cleared=false
	banner_time=1.8
	spacing=.48
	reinforcements=false
	path.visible=false
	barrier.visible=GATE[wave]<0 and wave<WAVES.size()-1
	barrier.position=Vector3(0,.94,FRONT[wave]-.44)
	barrier.scale=Vector3(WIDTH[wave]*2.+1.,1.9,1.)
	var squad:Array=WAVES[wave]
	for i in squad.size():
		var role:int=squad[i]
		var x:float=(i-(squad.size()-1.)*.5)*minf(2.47,(WIDTH[wave]-.81)*2./maxi(1,squad.size()-1))
		var z:float=BACK[wave]-(9.6 if role==BOSS else 7.82 if role==MAGE else 5.36+i%2*.86)
		spawn(role,x,maxf(FRONT[wave]+.66,z))

func attempt_again():
	if not ended: return
	for foe in enemies:
		foe.marker.queue_free()
		foe.queue_free()
	enemies.clear()
	if health>0:
		wave=0
		room.unlocked=0
		room.lifts.fill(0.)
		total=0
		time=0.
	else:
		total=0
		for i in wave:
			total+=WAVES[i].size()
	health=max_hp
	trauma=0.
	invincibility=0.
	ended=false
	hits.clear()
	arena.lead=Vector3.ZERO
	arena.yaw=0.
	arena.pitch=30.
	arena.body.position=Vector3(0,0,4.8 if wave==0 else BACK[wave]-.1)
	arena.hero.rotation.y=PI
	arena.busy=0.
	arena.window=0.
	arena.action=-1
	arena.rolling=false
	arena.queued=false
	arena.cooldown=0.
	arena.chain=0
	arena.stick=Vector2.ZERO
	arena.fingers.clear()
	arena.orbit_contacts.clear()
	arena.reset_skills()
	arena.player.play("Sword_Idle")
	start_wave()
	ui.refresh()

func obstructed(a:Vector3,b:Vector3)->bool:
	for statue in room.GUARDS:
		if Geometry3D.get_closest_point_to_segment(statue,a,b).distance_to(statue)<1.08:
			return true
	return false

func steer(a:Vector3,b:Vector3)->Vector3:
	for statue in room.GUARDS:
		if Geometry3D.get_closest_point_to_segment(statue,a,b).distance_to(statue)<1.08:
			return (Vector3(0,0,statue.z)-a).normalized()
	return (b-a).normalized()

func confine(p:Vector3,previous:=Vector3.ZERO)->Vector3:
	var limit:float=FRONT[wave]
	var width:float=WIDTH[wave]
	if cleared and not ended:
		var gate:int=GATE[wave]
		if gate<0 or room.lifts[gate]>.92:
			limit=BACK[wave+1]-.07
			if gate>=0 and p.z<FRONT[wave]:
				var passage:=1.04 if gate==0 else 1.68
				if absf(p.x)>passage and previous.z>=FRONT[wave]-.001:
					p.z=FRONT[wave]
				else:
					width=passage
	p=p.clamp(Vector3(-width,0,limit),Vector3(width,0,BACK[wave]))
	for statue in room.GUARDS:
		var diff:Vector3=p-statue
		if diff.length()<1.22:
			p=statue+(diff.normalized() if not diff.is_zero_approx() else Vector3.RIGHT)*1.22
	return p

func clip_rush(a:Vector3,b:Vector3)->Vector3:
	var pos:=a
	for i in range(1,25):
		var step:=a.lerp(b,i/24.)
		if step.distance_to(confine(step))>.001: break
		pos=step
	return pos

func aim(axis:Vector3)->Vector3:
	var best:=3.9
	var facing:=axis
	for foe in enemies:
		if not foe.hp: continue
		var delta:Vector3=foe.position-arena.body.position
		var score:=delta.length()
		if axis.length()>.1:
			score+=.64*(1.-delta.normalized().dot(axis))
		if score<best and not obstructed(foe.position,arena.body.position):
			best=score
			facing=delta
	return facing

func burst(p:Vector3,red:bool):
	hits.append({"p":p,"red":red,"life":.32,"damage":0})

func cut(index:int):
	for foe in enemies:
		if not foe.hp: continue
		var delta:Vector3=foe.position-arena.body.position
		if delta.length()>2.13+.42*foe.size_factor or obstructed(foe.position,arena.body.position): continue
		if index<2 and delta.normalized().dot(arena.hero.basis.z)<-.14: continue
		var hit:int=[35,40,65][index]
		if foe.state==Enemy.State.RECOVER and foe.timer>.9: hit=roundi(hit*1.5)
		hit=arena.scaled_damage(hit)
		foe.hurt(hit,delta)
		if foe.hp==0: total+=1
		burst(foe.position+Vector3.UP*foe.size_factor,false)
		hits.back().damage=hit
		trauma=maxf(trauma,.07 if index==2 else .032)

func can_attack()->bool:
	if spacing>0.: return false
	var active:=0
	for foe in enemies:
		if foe.state in [Enemy.State.WINDUP,Enemy.State.RUSH]:
			active+=1
	return active<2

func invulnerable()->bool:
	return invincibility>0. or (arena.rolling and arena.busy>.31)

func damage(amount:int):
	if invulnerable() or ended: return
	health=maxi(0,health-amount)
	invincibility=.49
	trauma=.115
	burst(arena.body.position+Vector3.UP,true)
	hits.back().damage=amount
	if not health: ended=true

func separate():
	for i in enemies.size():
		var a:=enemies[i]
		if a.hp==0 or a.state!=Enemy.State.CHASE: continue
		var offset:Vector3=a.position-arena.body.position
		var distance:=.67+.35*a.size_factor
		if offset.length()<distance:
			a.position=confine(arena.body.position+offset.normalized()*distance)
		for j in enemies.size():
			if j==i or not enemies[j].hp: continue
			var other:=enemies[j]
			var away:=a.position-other.position
			var gap:=.55*(a.size_factor+other.size_factor)-away.length()
			if gap>0.:
				a.position=confine(a.position+away.normalized()*gap*.5)

func tick(dt:float):
	time+=dt
	spacing=maxf(0.,spacing-dt)
	invincibility=maxf(0.,invincibility-dt)
	trauma=move_toward(trauma,0.,dt*.64)
	banner_time=maxf(0.,banner_time-dt)
	for i in range(hits.size()-1,-1,-1):
		hits[i].life-=dt
		if hits[i].life<=0.: hits.remove_at(i)
	for i in range(enemies.size()-1,-1,-1):
		var foe:=enemies[i]
		foe.step(self,dt)
		if foe.is_queued_for_deletion():
			enemies.remove_at(i)
		elif foe.kind==BOSS and foe.hp<=foe.maximum/2 and foe.hp>0 and not reinforcements:
			reinforcements=true
			for side in [-1.,1.]:
				spawn(MAGE,4.45*side,FRONT[wave]+3.2)
	separate()
	if enemies.is_empty() and not cleared and health>0:
		cleared=true
		banner_time=1.65
		if wave==WAVES.size()-1:
			ended=true
		else:
			if GATE[wave]>=0:
				room.unlocked=GATE[wave]+1
			health=max_hp if GATE[wave]>=0 else mini(max_hp,health+85)
			barrier.visible=false
			path.visible=true
	if cleared and not ended:
		var p:Vector3=arena.body.position
		var goal:=Vector3(0,0,BACK[wave+1]-.85)
		path.position=p.move_toward(goal,2.1)+Vector3.UP*.029
		path.rotation.y=atan2(p.x-goal.x,p.z-goal.z)
		if p.z<=BACK[wave+1]:
			wave+=1
			start_wave()
	ui.refresh()
