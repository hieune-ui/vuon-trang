extends Node3D

const TREE = preload("res://assets/models/orchard_tree.glb")
const RIB = preload("res://assets/models/glass_rib.glb")
var route
var hero
var limbs := []
var flowers := []
var audible := DisplayServer.get_name() != "headless"
var phase := 0.0
var last_step := 0
var ambience := []
var sounds := {}
var chase
var gate_open := false
var captured := false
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

func model(scene, pos, scale_factor, color):
	var node = scene.instantiate()
	add_child(node)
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

func flower(x: float):
	part(self,Vector3(x,.28,0),Vector3(.025,.56,.025),"455c3c")
	for i in 5:
		var angle := i*TAU/5
		var petal = part(self,Vector3(x+.106*cos(angle),.59+.106*sin(angle),0),Vector3(.22,.2,.12),"ed3522","ball")
		if x==68: flowers.append(petal)
	part(self,Vector3(x,.59,.065),Vector3(.09,.09,.06),"331a14","ball")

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
	part(self,Vector3(90,-9,0),Vector3(225,12,3),"373e42")
	for i in range(-1,20):
		model(RIB,Vector3(i*8,-1,-4),1.25,"909591")
		model(RIB,Vector3(i*8,-2,-16),1.8,"adb5b1")
	for i in range(-2,40):
		var wild := i>=32
		if i >= 35: continue
		for z in [-7,-13,-21]:
			model(TREE,Vector3(i*5+z%5,-1,z),1.35+sin(i+z)*.37,"547544" if wild else "f1f0e7")
	for x in range(96,117,2):
		figure(self,Vector3(x,.55,-3),false,x==102).scale *= 1.0 if x==102 else 1.6
		part(self,Vector3(x,.25,-3),Vector3(1.4,.5,1.4),"a4b4b5")
	for i in 26:
		part(self,Vector3(180+sin(i*7)*32,3.0+i*.36,-24-i*.68),Vector3(8,8,8),"eeeeea","ball")
	for x in [20,68,160,163,167,168,171,176,180]:
		flower(x)
	for p in route.pots:
		p.get_child(1).material_override = material("8a8278")
		part(p,Vector3(0,.74,0),Vector3(1.7,.13,1.48),"d1cabc")
		part(p,Vector3(0,1.13,-.45),Vector3(.07,.7,.07),"797568")
		part(p,Vector3(0,1.47,-.45),Vector3(.7,.43,.53),"ede6d9","ball")
	for child in route.get_children():
		if child is CSGBox3D:
			child.material = material("565f59" if child.size.x>90 else "959b91")
	route.get_node("Plate").material = material("dda663")
	for x in range(50,55):
		part(self,Vector3(x,.013,.82),Vector3(.48,.02,.04),"b99261")
	part(route.gate,Vector3(-.3,1,1.52),Vector3(.15,5,.06),"dda663")
	for x in [68,76,92,109]:
		part(self, Vector3(x,7.35,0),Vector3(.85,.74,.95),"23333b")
	for x in range(96,117,4):
		part(self,Vector3(x,4,-1.5),Vector3(.11,8,.14),"2e404b")
	for x in [154,155]:
		part(self,Vector3(x,5.9,0),Vector3(1,7,3),"b8b9ae")
	route.get_node("Receiver").material = material("b5edff")
	route.shutter.material = material("354c55")
	part(route.shutter,Vector3(-.2,1,1.52),Vector3(.09,5,.06),"b5edff")
	var dust := GPUParticles3D.new()
	dust.amount = 120
	dust.lifetime = 5
	dust.position = Vector3(68,3,0)
	var drift := ParticleProcessMaterial.new()
	drift.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	drift.emission_box_extents = Vector3(3,3,1)
	drift.gravity = Vector3(.03,-.1,0)
	dust.process_material = drift
	var speck := BoxMesh.new()
	speck.size = Vector3.ONE * .025
	dust.draw_pass_1 = speck
	add_child(dust)
	route.gate.material = material("424f54")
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
	var cold := smoothstep(53,67,x)*(1-smoothstep(151,160,x))
	var green := smoothstep(153,163,x)
	var sky := Color("d6d8d2").lerp(Color("526e7d"),cold).lerp(Color("c8d4ac"),green)
	var env = route.camera.environment
	env.background_color = sky
	env.fog_light_color = sky
	env.ambient_light_color = sky
	env.ambient_light_energy = .68-.32*cold
	route.get_node("Sun").light_color = sky
	route.get_node("Sun").light_energy = .76-.26*cold
	chase.visible = route.chasing
	chase.position = Vector3(route.chase_x-1.9,7,0)
	if x>62 and x<71 and route.scanners[0].rotation.z > -.1 and absf(route.scanners[0].rotation.z)<.1:
		captured = true
	for f in flowers: f.material_override = material("f8f8f8" if captured else "ed3522")
	for i in 3:
		ambience[i].volume_db = linear_to_db(.002+.48*[1-cold-green,cold,green][i])
	var moving: bool = absf(p.velocity.x)>.1 or (p.grabbing and Input.get_axis("move_left","move_right")!=0)
	for pot in route.pots:
		if pot.held: hero.rotation.y = 0 if pot.position.x > x else PI
	if absf(p.velocity.x)>.1: hero.rotation.y = 0 if p.velocity.x>0 else PI
	if moving and p.is_on_floor():
		phase += delta*(6 if p.grabbing else 11)
		if int(phase/PI)!=last_step:
			last_step = int(phase/PI)
			if audible: sounds["earth" if x>155 else "step"].play()
			if audible and p.grabbing: sounds.scrape.play()
	for i in 4:
		var swing := sin(phase+i*PI)*.55 if moving else 0.0
		if i>=2:
			swing = 2.45 if p.state!=0 else (1.42 if p.grabbing else -swing)
		elif not p.is_on_floor(): swing = .47 if i==0 else -.47
		limbs[i].rotation.z = lerpf(limbs[i].rotation.z,swing,minf(1,delta*16))
	if gate_open != (route.gate.position.y>2):
		gate_open = not gate_open
		if audible: sounds.gate.play()
	if audible and route.chasing and not sounds.breath.playing: sounds.breath.play()
	if audible and x>158 and not sounds.bird.playing and randf()<delta*.25: sounds.bird.play()

