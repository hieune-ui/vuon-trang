extends Node3D

@onready var player = $Player
@onready var camera: Camera3D = $Camera3D
var pots: Array = []
var checkpoint := 0.0
var zoom := 15.0
var hidden_count := 0
var elapsed := 0.0

func pot(x: float) -> void:
	var body = preload("res://scripts/planter.gd").new()
	body.position = Vector3(x, 0.82, 0)
	add_child(body)
	pots.append(body)

func zone(x: float, width: float, type: String, value := 0.0) -> void:
	var area := Area3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(width, 9 if type != "hide" else 2, 3)
	area.position = Vector3(x, 1, 0)
	area.add_child(shape)
	add_child(area)
	area.body_entered.connect(func(body):
		if body != player: return
		if type == "save": checkpoint = maxf(checkpoint, x)
		if type == "zoom": zoom = value
		if type == "hide": hidden_count += 1)

	if type == "hide":
		area.body_exited.connect(func(body):
			if body == player: hidden_count -= 1)

func respawn() -> void:
	player.position = Vector3(checkpoint, 0.05, 0)
	player.reset_motion()
	chasing = false
	chase_x = 119.0
	for scanner in scanners: scanner.exposure = 0
	for body in pots:
		if body.home.x > checkpoint:
			body.position = body.home
	elapsed = 0
	camera.position.x = checkpoint + 3

func _physics_process(delta: float) -> void:
	elapsed += delta
	hazards(delta)
	if Input.is_action_just_pressed("restart") or player.position.y < -4:
		respawn()
	var grabbing := false
	for body in pots:
		body.held = false
		if not grabbing and player.is_on_floor() and Input.is_action_pressed("grab"):
			grabbing = body.drag(player, Input.get_axis("move_left", "move_right"), delta)
	player.grabbing = grabbing
	camera.size = lerpf(camera.size, zoom, 1.0 - exp(-3 * delta))
	var focus := Vector3(player.position.x + 3, 3.6 + player.position.y * 0.48, 22)
	if ending > 0:
		focus.y += 7.0 * smoothstep(0, 3.5, ending)
	if chasing:
		focus.y += 0.045 * sin(elapsed * 41)
	camera.position = camera.position.lerp(focus, 1.0 - exp(-6 * delta))

var scanners: Array = []
var gate: CSGBox3D
var shutter: CSGBox3D
var chase_x := 119.0
var chasing := false
var menu
var ending := 0.0

func block(x: float, height: float, width: float) -> CSGBox3D:
	var box := CSGBox3D.new()
	box.size = Vector3(width, height + 3, 3)
	box.position = Vector3(x, (height - 3) / 2, 0)
	box.use_collision = true
	add_child(box)
	return box

func _ready() -> void:
	block(-5, 6, 1)
	block(1.5, 0, 13)
	block(9, -1, 2)
	block(99, 0, 178)
	block(17, 2.4, 4)
	block(35, 3.8, 4)
	pot(26)
	pot(54)
	gate = block(58, 6, 1)
	var plate = block(49, 0.06, 2)
	plate.name = "Plate"
	plate.use_collision = false
	pot(84)
	shutter = block(94, 6, 0.6)
	var receiver := block(89, .05, 1.8)
	receiver.name = "Receiver"
	receiver.use_collision = false
	pot(105)
	block(114, 3.8, 4)
	for x in [126, 133, 141, 151, 160, 165]:
		block(x, 1.1, 2)
	block(185, 6, 1)
	for x in [22, 41, 63, 79, 99, 118, 156]:
		zone(x, 1, "save")
	for x in [68, 76, 92, 109]:
		var scanner = preload("res://scenes/scanner.tscn").instantiate()
		scanner.position = Vector3(x, 7, 0)
		scanner.cycle = 7 if x < 80 else 5
		add_child(scanner)
		scanners.append(scanner)
	for x in [64, 72, 80, 87, 96, 106]:
		zone(x, 1.3, "hide")
		var pillar := block(x, 9, 1.8)
		pillar.position.z = -2.5
	for z in [[1,15],[23,11],[62,12],[95,10],[120,11],[156,14],[174,26]]:
		zone(z[0], 2, "zoom", z[1])

	var design = preload("res://scripts/design.gd").new()
	add_child(design)
	design.update_look(0.0)

	if get_tree().current_scene == self:
		menu = preload("res://ui/menu.gd").new()
		add_child(menu)

func hazards(delta: float) -> void:
	var x: float = player.position.x
	# Block the low optical receiver with the movable planter.
	var covered := absf(pots[2].position.x - 89.0) < 0.9
	shutter.position.y = move_toward(shutter.position.y, 9.0 if covered or x > 94 else 1.5, 7 * delta)
	gate.position.y = move_toward(gate.position.y, 9.0 if absf(pots[1].position.x - 49) < 1.1 or x > 58 else 1.5, 6 * delta)
	for scanner in scanners:
		if scanner.scan(self, delta):
			respawn()
			return
	if x >= 178:
		ending += delta
		zoom = 31
		if ending > 4 and menu: menu.finish()
	else:
		ending = 0
	if x > 122 and x < 155:
		chasing = true
	if x >= 155: chasing = false
	if chasing:
		chase_x += 4.1 * delta
		if chase_x >= x: respawn()



