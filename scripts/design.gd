extends Node3D

const TREE = preload("res://assets/models/orchard_tree.glb")
const RIB = preload("res://assets/models/glass_rib.glb")
var route
var hero
var limbs := []
var audible := DisplayServer.get_name() != "headless"
var phase := 0.0
var last_step := 0
var ambience := []
var sounds := {}
var chase
var paint := {}

func material(color: String):
	if not paint.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.roughness = 0.95
		paint[color] = mat
	return paint[color]

func part(parent, pos: Vector3, size: Vector3, color: String, kind := "box"):
	var m := MeshInstance3D.new()
	match kind:
		"ball":
			m.mesh = SphereMesh.new()
			m.mesh.radial_segments = 12
			m.mesh.rings = 6
			m.mesh.height = 1.0
		"coat":
			m.mesh = CylinderMesh.new()
			m.mesh.top_radius = 0.32
			m.mesh.bottom_radius = 0.54
			m.mesh.height = 0.67
			m.mesh.radial_segments = 10
		_:
			m.mesh = BoxMesh.new()
	m.material_override = material(color)
	m.position = pos
	m.scale = size
	parent.add_child(m)
	return m

func model(parent,scene, pos, scale_factor, color):
	var node = scene.instantiate()
	parent.add_child(node)
	node.position = pos
	node.scale = Vector3.ONE * scale_factor
	for child in node.find_children("*", "MeshInstance3D", true, false):
		child.material_override = material(color)

func figure(parent, pos: Vector3, active: bool, dark_hair: bool):
	var person := Node3D.new()
	parent.add_child(person)
	person.position = pos
	var cloth := "282930" if active else "e1e5df"
	var skin := "edb893" if active else "d7dedb"
	part(person,Vector3(0,.86,0),Vector3(.64,1,.64),cloth,"coat")
	part(person,Vector3(.04,1.35,0),Vector3(.46,.47,.44),skin,"ball")
	part(person,Vector3(-.055,1.41,0),Vector3(.51,.53,.52),"14151b" if dark_hair else cloth,"ball")
	if active:
		part(person,Vector3(.195,1.36,.147),Vector3(.035,.056,.035),"111111","ball")
	for i in 4:
		var joint := Node3D.new()
		person.add_child(joint)
		joint.position = Vector3(0,.62 if i<2 else 1.1,(-1 if i%2 else 1)*(.1 if i<2 else .22))
		part(joint,Vector3(0,-.28,0),Vector3(.13,.56,.13),cloth)
		part(joint,Vector3(.04,-.55,0),Vector3(.22,.14,.15),cloth if i<2 else skin,"ball")
		if active: limbs.append(joint)
	return person

func flower(parent,x: float, bleach := false):
	part(parent,Vector3(x,.28,0),Vector3(.025,.56,.025),"455c3c")
	for i in 5:
		var angle := i*TAU/5
		var petal = part(parent,Vector3(x+.106*cos(angle),.59+.106*sin(angle),0),Vector3(.22,.2,.12),"ed3522","ball")
		if bleach: parent.petals.append(petal)
	part(parent,Vector3(x,.59,.065),Vector3(.09,.09,.06),"331a14","ball")

func _ready():
	route = get_parent()
	route.player.get_node("MeshInstance3D").hide()
	hero = figure(route.player,Vector3.ZERO,true,true)
	var env = route.camera.environment
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 22.0
	env.fog_depth_end = 56.0
	env.fog_density = .94
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	chase = preload("res://scenes/scanner.tscn").instantiate()
	add_child(chase)
	chase.rotation.z = .28
	for name in ["step","earth","scrape","gate","breath","bird","wind","machine","leaves"]:
		var speaker = AudioStreamPlayer3D.new()
		route.player.add_child(speaker)
		speaker.stream = load("res://assets/audio/"+name+".wav")
		speaker.position.y = 1
		speaker.volume_db = -9
		sounds[name] = speaker
		if name in ["wind","machine","leaves"]:
			ambience.append(speaker)
			speaker.volume_db = -45
			speaker.finished.connect(speaker.play)
			if DisplayServer.get_name() != "headless": speaker.play()
	var listener := AudioListener3D.new()
	route.player.add_child(listener)
	listener.make_current()

func _process(delta):
	update_look(delta)

func update_look(delta):
	var p = route.player
	var x: float = p.position.x
	var cold := smoothstep(route.layout.starts[2]-12,route.layout.starts[2]+9,x)*(1-smoothstep(route.layout.starts[4]-12,route.layout.starts[4]+9,x))
	var green := smoothstep(route.layout.starts[4]-12,route.layout.starts[4]+9,x)
	var sky := Color("d6d8d2").lerp(Color("526e7d"),cold).lerp(Color("c8d4ac"),green)
	var env = route.camera.environment
	env.fog_depth_end = 56 + 26*smoothstep(0,4,route.ending)
	env.background_color = sky
	env.fog_light_color = sky
	env.ambient_light_color = sky
	env.ambient_light_energy = .68-.32*cold
	route.get_node("Sun").light_color = sky
	route.get_node("Sun").light_energy = .76-.26*cold
	chase.visible = route.chasing
	chase.position = Vector3(route.chase_x-1.9,7,0)
	for i in 3:
		ambience[i].volume_db = linear_to_db(.002+.48*[1-cold-green,cold,green][i])
	var moving: bool = absf(p.velocity.x)>.1 or (p.grabbing and Input.get_axis("move_left","move_right")!=0)
	for pot in route.chunks[route.current].pots:
		if pot.held: hero.rotation.y = 0 if pot.position.x > x else PI
	if absf(p.velocity.x)>.1: hero.rotation.y = 0 if p.velocity.x>0 else PI
	if moving and p.is_on_floor():
		phase += delta*(6 if p.grabbing else 11)
		if int(phase/PI)!=last_step:
			last_step = int(phase/PI)
			if audible: sounds["earth" if route.chapter==4 else "step"].play()
			if audible and p.grabbing: sounds.scrape.play()
	for i in 4:
		var swing := sin(phase+i*PI)*.55 if moving else 0.0
		if i>=2:
			swing = 2.45 if p.state!=0 else (1.42 if p.grabbing else -swing)
		elif not p.is_on_floor(): swing = .47 if i==0 else -.47
		limbs[i].rotation.z = lerpf(limbs[i].rotation.z,swing,minf(1,delta*16))
	if audible and route.chasing and not sounds.breath.playing: sounds.breath.play()
	if audible and route.chapter==4 and not sounds.bird.playing and randf()<delta*.25: sounds.bird.play()


func dress_pot(p):
	p.get_child(1).material_override = material("8a8278")
	part(p,Vector3(0,.74,0),Vector3(1.7,.13,1.48),"d1cabc")
	part(p,Vector3(0,1.13,-.45),Vector3(.07,.7,.07),"797568")
	part(p,Vector3(0,1.47,-.45),Vector3(.7,.43,.53),"ede6d9","ball")

func landscape(chunk):
	var wild: bool = chunk.species == 4
	var band: int = chunk.index % 6
	var start: float = chunk.origin_x
	var earth := "587049" if wild else "798481"
	if wild:
		# Backlit trunks and clusters break up the path to the final clearing.
		for i in 6:
			var tx := start + 6 + i*16.0
			if tx > route.layout.finish-25: continue
			var trunk = part(chunk,Vector3(tx,3,-3),Vector3(.65,9,.8),"394b34")
			trunk.rotation.z = sin(tx)*.24
			for j in 3:
				part(chunk,Vector3(tx+2*j-2,6.5+cos(tx+j),-3),Vector3(5,2.4,3),"4b6537","ball")
			for j in 7:
				part(chunk,Vector3(tx+j*.78,.23,-1.8),Vector3(1.6,.6+.35*sin(tx+j),1),"657b41","ball")
	for z in [-8,-16,-24]:
		part(chunk,Vector3(start+50,-3,z),Vector3(100,6,3),earth)
	if chunk.index == 0:
		part(chunk,Vector3(-17,-5,0),Vector3(24,10,3),"777d74")
	for i in 10:
		var x: float = start+i*10
		if not wild:
			model(chunk,RIB,Vector3(x,-1,-4),1.25,"89928e")
			if band%2==0: model(chunk,RIB,Vector3(x,-1,-18),1.95,"a7b2af")
		if x > route.layout.finish-18: continue
		for z in [-8,-16,-24]:
			var shift := sin(x*1.32+z)*3
			var color := "f1f0e7"
			if wild: color = ["4e693f","74964a","41634b"][i%3]
			if chunk.species==3 and z==-8:
				part(chunk,Vector3(x,4,-7),Vector3(6,10,1),"5d7175")
			else:
				model(chunk,TREE,Vector3(x+shift,-1,z),1.18+band*.11+shift*.09,color)
		if wild:
			flower(chunk,x+1)
			flower(chunk,x+1.55)
		elif chunk.species==1:
			part(chunk,Vector3(x,6,-5),Vector3(10,.24,1),"64665f")
			for j in 3:
				part(chunk,Vector3(x+j*2,6.6,-5),Vector3(.92,1,1),"afa896")
		elif chunk.species==2:
			part(chunk,Vector3(x,7.9,-.6),Vector3(10,.24,.4),"334045")
		if band in [1,3,5] and not wild and chunk.species != 3:
			part(chunk,Vector3(x,-.4,-2),Vector3(10,.9,2),"666f6c")
			for j in 4:
				part(chunk,Vector3(x+j*1.8-4,.55,-2),Vector3(.11,1.1,.1),"576662")
			part(chunk,Vector3(x,1.1,-2),Vector3(10,.09,.1),"576662")
	if chunk.species==2 and audible:
		var dust := GPUParticles3D.new()
		dust.amount = 260
		dust.lifetime = 5
		dust.position = Vector3(start+50,3,0)
		dust.visibility_aabb = AABB(Vector3(-52,-5,-2),Vector3(104,10,4))
		var drift := ParticleProcessMaterial.new()
		drift.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		drift.emission_box_extents = Vector3(50,3,1)
		drift.gravity = Vector3(.03,-.1,0)
		dust.process_material = drift
		var speck := BoxMesh.new()
		speck.size = Vector3.ONE*.025
		dust.draw_pass_1 = speck
		chunk.add_child(dust)

func landmark(chunk,kind,x):
	match kind:
		"bloom":
			for i in (9 if chunk.species==4 else 1): flower(chunk,x+i*.45)
		"gallery":
			for i in range(-4,5):
				figure(chunk,Vector3(x+i*1.95,.55,-3),false,i==0).scale *= 1.0 if i==0 else 1.65
				part(chunk,Vector3(x+i*1.95,.25,-3),Vector3(1.4,.5,1.4),"a4b4b5")
				if i%2: part(chunk,Vector3(x+i*1.95,4,-1.6),Vector3(.11,8,.14),"2e404b")
		"crack":
			for i in 4: part(chunk,Vector3(x+i,6.4,0),Vector3(1,8-i*.45,3),"c2c2bd")
		"vista":
			# Each terrace hides the lower half of its glass domes.
			for row in 4:
				var y := 1.25 + row * 3.1
				var z := -7.0 - row * 5.0
				var radius := 3.6 - row*.46
				part(chunk,Vector3(x,y-6,z+.35),Vector3(90,12,1),"526748")
				for i in range(-5,6):
					var center := Vector3(x+i*radius*2.35+row*1.8,y,z)
					part(chunk,center,Vector3.ONE*radius*2,"f2eee0","ball")
					# Skyline and foreground foliage conceal the base.
					part(chunk,center+Vector3(0,-radius*.55,radius+.1),Vector3(radius*2.18,radius*1.2,.4),"576d48")
					for j in 5:
						var bush := Vector3(radius*(j-2)*.48,.2*sin(i+j),radius+.5)
						part(chunk,center+bush,Vector3(radius*.75,1.5,.9),"405e3d","ball")
		"meadow":
			model(chunk,TREE,Vector3(x,0,-3),1.9,"4b723c" if chunk.species==4 else "f8f6ea")
