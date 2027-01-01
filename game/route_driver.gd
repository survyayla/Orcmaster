extends RefCounted
## Capture and regression input only. Move and attack through the arena controls.
static func step(scene):
	var game=scene.run
	var pos:Vector3=scene.body.position
	var axis:=Vector3.ZERO
	if game.cleared:
		var gate:int=game.GATE[game.wave]
		axis=Vector3(0.,0.,game.BACK[game.wave+1]-.4)-pos
		if gate>=0 and absf(pos.x)>1. and pos.z-game.FRONT[game.wave]<.6:
			axis.z=0.
	else:
		var nearest=null
		var distance:=INF
		for enemy in game.enemies:
			if not enemy.hp: continue
			var d:=pos.distance_to(enemy.position)
			if d<distance:
				nearest=enemy
				distance=d
		if nearest:
			axis=nearest.position-pos
			if game.wave==7 and scene.cooldown<=0.:
				for enemy in game.enemies:
					if enemy.state!=enemy.State.WINDUP: continue
					if enemy.kind==enemy.Kind.FOREMAN and enemy.timer<.73:
						if enemy.timer<.14:
							scene.stick=Vector2(axis.x,axis.z).normalized()
							scene.roll()
						scene._physics_process(1./60.)
						return
			if distance<2.13:
				axis=Vector3.ZERO
				if scene.busy<=0.: scene.strike()
	scene.stick=Vector2(axis.x,axis.z).normalized().rotated(scene.yaw)
	scene._physics_process(1./60.)
