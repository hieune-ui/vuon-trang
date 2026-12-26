extends Node3D

const SPAN := 100
var index: int
var route
var art
var pots := []
var locks := []
var lights := []
var cover := []
var cues := []
var species: int
var origin_x: float

var petals := []
var variant := 0

func solid(left: float, right: float, top: float, color := "92978f", base := -10.0):
	var body := StaticBody3D.new()
	body.position = Vector3((left+right)/2, (top+base)/2, 0)
	var size := Vector3(right-left, top-base, 3)
	var col := CollisionShape3D.new()
	col.shape = BoxShape3D.new()
	col.shape.size = size
	body.add_child(col)
	add_child(body)
	art.part(body, Vector3.ZERO, size, color)
	return body

func build(level, number: int, design):
	route = level
	art = design
	index = number
	origin_x = index * SPAN
	species = level.layout.chapter_at(origin_x)
	var bounds = level.layout.bounds(index)
	var floor_start := origin_x
	if index == 0:
		solid(-6,-5,7)
		floor_start = -5
	for j in 4:
		var kind = level.layout.rows[index][j]
		var left: float = origin_x + bounds[j]
		var right: float = origin_x + bounds[j+1]
		var mid := (left + right) * .5
		variant = (index * 11 + j * 7) % 5
		if kind == "gap":
			var half := 1.0 + variant * .08
			floor_band(floor_start, mid-half)
			floor_band(mid-half, mid+half, -1.2)
			floor_start = mid+half
			cues.append(["jump",mid-half-.85])
		else:
			beat(kind, mid, right-left)
	floor_band(floor_start,origin_x+SPAN)
	if index == level.layout.rows.size()-1:
		solid(origin_x+97,origin_x+100,8,"526044").get_child(1).hide()
	art.landscape(self)

func floor_band(a, b, h := 0.0):
	var color = ["858a80","737b79","414e52","374649","556642"][species]
	solid(a,b,h,color)
	art.part(self, Vector3((a+b)/2,h-.13,1.51),Vector3(b-a,.2,.04),"829077" if species == 4 else "9da7a4")

func rise(x: float, h: float, w: float):
	cues.append(["jump",x-1.2])
	var color = ["a4a69a","949786","748589","607278","536139"][species]
	solid(x,x+w,h,color)
	art.part(self, Vector3(x+w*.5,h-.055,1.52),Vector3(w,.1,.05),"b2bd75" if species==4 else "dbdacc")
	if species == 4:
		for i in 3:
			art.part(self,Vector3(x+w*(i+.5)/3,h*.38,1.54),Vector3(w*.36,h*.83,.29),"505638","ball")

func beat(kind: String, x: float, width: float):
	var offset := variant * .12
	match kind:
		"step":
			rise(x-3, .78+offset, 2.4+variant*.45)
			if width>=23 and index>0: rise(x+4,1.36-offset,2)
		"ledge":
			rise(x-2, 2.18+offset, 4+variant*.6)
		"terrace":
			rise(x-5,1.15,4.5)
			rise(x-.5,2.5+offset,4)
		"bridge":
			rise(x-5,1.25,3.5)
			rise(x+1,1.25+offset,3.8)
		"ridge":
			rise(x-6,2.35+offset,5)
			rise(x-1,4.44+offset,3.5)
			solid(x+2.5,x+5,1.55)
		"descent":
			rise(x-5,2.65,3.6)
			solid(x-1.4,x+2,1.65)
			solid(x+2,x+5,.8)
		"roots":
			rise(x-6,.7+offset,3.2)
			rise(x+.2,1.8+offset,3.4)
			if width>23: rise(x+6,.85,2.5)
		"meadow", "bloom", "gallery", "crack", "vista":
			art.landmark(self,kind,x)
		"pull", "press", "push", "reuse", "twin", "shade", "relay", "socket", "eclipse":
			puzzle(kind,x)
		"paired":
			scan_lane(x-5,false)
			scan_lane(x+5,true)
		"stairs":
			rise(x-8,1.15,2)
			scan_lane(x+2,variant%2==0)
		"sweep", "reverse", "bleach":
			scan_lane(x,kind=="reverse")
			if kind=="bleach":
				art.flower(self,x,true)

func planter(x: float):
	var body = preload("res://scripts/planter.gd").new()
	body.position = Vector3(x,.82,0)
	add_child(body)
	pots.append(body)
	art.dress_pot(body)
	return body

func puzzle(kind: String, x: float):
	var span := 3.5 + variant*.48
	if kind == "push":
		var body = planter(x-span)
		cues.append(["drag",body,x+.8])
		cues.append(["jump",x-.65])
		rise(x+2,3.86+variant*.09,3.5)
		return
	var blue := kind in ["shade","eclipse"]
	var color := "8adce1" if blue else "eba854"
	var door_x := x+6
	var door = solid(door_x-.35,door_x+.35,7,"36474b",-.2)
	art.part(door,Vector3(0,-.4,1.53),Vector3(.16,5.9,.08),color)
	var lock := {"body":door,"x":door_x,"targets":[],"open":false,"latch":kind=="reuse"}
	locks.append(lock)
	match kind:
		"socket":
			# Extract the planter from under a low shelf before crossing.
			pair(lock,x+1,x-3.8,color)
			solid(x-.15,x+4,3.6,"687773",1.95)
		"relay", "eclipse":
			# One planter must first raise the inner shutter, then hold the outer one.
			var inner = solid(x+.15,x+.85,7,"444c50",-.2)
			art.part(inner,Vector3(-.1,-.4,1.53),Vector3(.16,5.9,.08),"eba854")
			var latch := {"body":inner,"x":x+.5,"targets":[],"open":false,"latch":true}
			locks.append(latch)
			var body = pair(latch,x-1.65,x-5,"eba854",false)
			lock.targets.append([body,x+3])
			art.part(self,Vector3(x+3,.025,0),Vector3(1.95,.05,3.06),color)
			cues.append(["drag",body,x+3])
			cues.append(["jump",x+1.55])
		"twin":
			pair(lock,x-4.5,x-6.9,color)
			pair(lock,x-.6,x+2.9,color)
		"reuse":
			var body = pair(lock,x-1,x-4.5,color,false)
			cues.append(["drag",body,x+3.2])
			cues.append(["jump",x+1.75])
			rise(x+4.4,3.95,4)
		"press":
			pair(lock,x-span,x+.3,color)
		"pull":
			pair(lock,x+1,x+1-span,color)
		"shade":
			pair(lock,x+.5,x-3.5,color)
			scan_lane(x+2.5,true,3.0)

	if blue:
		var tx: float = lock.targets[0][1]
		var beam = art.part(self,Vector3(tx,2.1,0),Vector3(.065,4.2,.065),"a8edf9")
		lock.beam = beam
		art.part(self,Vector3(tx,4.3,0),Vector3(.46,.28,.5),"32444f")

func pair(lock, start: float, target: float, color, cross := true):
	var body = planter(start)
	lock.targets.append([body,target])
	art.part(self,Vector3(target,.025,0),Vector3(1.95,.05,3.06),color)
	for i in 6:
		art.part(self,Vector3(lerpf(start,target,i/6.0),.015,1.02),Vector3(.28,.02,.055),color)
	cues.append(["drag",body,target])
	if cross: cues.append(["jump",target-1.45])
	return body

func scan_lane(x: float, reverse: bool, radius := 4.0):
	var light = preload("res://scenes/scanner.tscn").instantiate()
	light.position = Vector3(x,7,0)
	light.radius = -radius if reverse else radius
	light.cycle = (6.4 if species==2 else 4.8)+variant*.26
	add_child(light)
	lights.append(light)
	art.part(self, Vector3(x,7.4,0),Vector3(.94,.8,.94),"24323b")
	for side in [-1,1]:
		var safe: float = x + side*(radius+1)
		if cover.has(safe): continue
		cover.append(safe)
		art.part(self, Vector3(safe,4,-2),Vector3(2,10,.85),"586b75")
		art.part(self, Vector3(safe,.012,.9),Vector3(1.7,.02,.24),"32474c")
	cues.append(["scan",light])

func tick(delta: float) -> bool:
	var px: float = route.player.position.x
	for lock in locks:
		var aligned := true
		for pair_info in lock.targets:
			if absf(pair_info[0].position.x-pair_info[1])>.87: aligned = false
		if lock.has("beam") and aligned:
			var top: Vector3 = lock.beam.position
			top.y = 4.1
			var ray := PhysicsRayQueryParameters3D.create(top,Vector3(top.x,.1,0),2)
			aligned = not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
		var opening: bool = aligned or (lock.open and (lock.latch or px > lock.x-1))
		if opening != lock.open and art.audible and absf(px-lock.x)<16: art.sounds.gate.play()
		if lock.has("beam"):
			lock.beam.scale.y = 2.58 if aligned else 4.2
			lock.beam.position.y = 2.91 if aligned else 2.1
		lock.open = opening
		lock.body.position.y = move_toward(lock.body.position.y,12.0 if opening else 3.4,8*delta)
	for light in lights:
		if absf(px-light.position.x)>26: continue
		if light.scan(route,delta): return true
		if not petals.is_empty() and light==lights[0] and absf(light.rotation.z)<.12 and absf(px-light.position.x)<8:
			for petal in petals: petal.material_override = art.material("ffffff")
			petals.clear()
	return false

func reset():
	for body in pots: body.position = body.home
	for light in lights: light.exposure = 0
	for lock in locks:
		lock.open = false
		lock.body.position.y = 3.4
