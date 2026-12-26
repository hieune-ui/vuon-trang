extends Node3D

const Section = preload("res://scripts/section.gd")
var layout = preload("res://scripts/layout.gd").new()
@onready var player = $Player
@onready var camera: Camera3D = $Camera3D
var chunks := {}
var current := -1
var checkpoint := 0
var hidden_count := 0
var elapsed := 0.0
var chase_x := 0.0
var chasing := false
var menu
var ending := 0.0
var deaths := 0
var design
var chapter := 0
var completed := false

func _ready():
	design = preload("res://scripts/design.gd").new()
	add_child(design)
	stream(0)
	design.update_look(0)
	if get_tree().current_scene == self:
		menu = preload("res://ui/menu.gd").new()
		add_child(menu)

func stream(index: int):
	current = index
	for key in chunks.keys():
		if absi(key-index)>1:
			chunks[key].queue_free()
			chunks.erase(key)
	for key in range(maxi(index-1,0),mini(index+2,layout.rows.size())):
		if chunks.has(key): continue
		var chunk = Section.new()
		add_child(chunk)
		chunk.build(self,key,design)
		chunks[key] = chunk

func respawn():
	deaths += 1
	player.position = Vector3(checkpoint, .05, 0)
	player.reset_motion()
	player.grabbing = false
	chasing = false
	elapsed = 0
	for key in chunks:
		if key*layout.SPAN >= checkpoint: chunks[key].reset()
	if current != checkpoint/layout.SPAN: stream(checkpoint/layout.SPAN)
	camera.position = Vector3(checkpoint+3,3.6,22)

func _physics_process(delta: float):
	elapsed += delta
	var x: float = player.position.x
	var index := clampi(floori(x/layout.SPAN),0,layout.rows.size()-1)
	if index != current: stream(index)
	chapter = layout.chapter_at(x)
	if index*layout.SPAN > checkpoint and player.is_on_floor() and absf(player.position.y)<.2:
		checkpoint = index*layout.SPAN
	hidden_count = 0
	var grabbing := false
	for chunk in chunks.values():
		for safe in chunk.cover:
			if absf(x-safe)<.9 and player.position.y<1: hidden_count += 1
		for body in chunk.pots:
			body.held = false
			if not grabbing and player.is_on_floor() and Input.is_action_pressed("grab"):
				grabbing = body.drag(player,Input.get_axis("move_left","move_right"),delta)
	player.grabbing = grabbing
	if Input.is_action_just_pressed("restart") or player.position.y < -4:
		respawn()
		return
	for chunk in chunks.values():
		if chunk.tick(delta):
			respawn()
			return
	if x >= layout.pursuit and x < layout.starts[4]:
		if not chasing and x > checkpoint+3:
			chasing = true
			chase_x = x-7
		if chasing:
			chase_x = maxf(chase_x+3.75*delta,x-7.4)
			if chase_x >= x:
				respawn()
				return
	else:
		chasing = false
	if x >= layout.finish:
		ending += delta
		if ending > 5 and not completed:
			completed = true
			if menu: menu.finish()
	else:
		ending = 0
	var zoom: float = [14,11,11.5,12,15][chapter]
	if chasing: zoom = 13.0
	if ending>0: zoom = 31
	camera.size = lerpf(camera.size,zoom,1-exp(-2*delta))
	var focus := Vector3(x+3,3.6+player.position.y*.48,22)
	focus.y += 7*smoothstep(0,4,ending)
	if chasing:
		focus.x = x + 1.3
		focus.y += .045*sin(elapsed*41)
	camera.position = camera.position.lerp(focus,1-exp(-6*delta))
