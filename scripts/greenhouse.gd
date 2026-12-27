extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var scanner = $Scanner
@onready var shelters := [$Walkway/WestPier/Shelter/Width, $Walkway/EastPier/Shelter/Width]
enum Stage { FLOWER, ALIGNED, CHARGED, OPENING, OPEN, COMPLETE }
@onready var bed: Node3D = $Walkway/FlowerBed
@onready var flower: Node3D = $Walkway/FlowerBed/Poppy
@onready var target: Node3D = $Walkway/Receiver
@onready var gate: Node3D = $Walkway/Exit
@onready var hint: Label = $HUD/Hint
@onready var walk_speed: float = player.speed
var stage := Stage.FLOWER
var hauling := false
var offset := 0.0
var charge := 0.0
var guard_up := false
var light_mask: int
var spawn: Vector3
var hidden_count := 0
var elapsed := 0.0


func _ready() -> void:
	light_mask = scanner.lamp.light_cull_mask
	spawn = player.global_position
	# Reserve visual layer 2 so sheltered clothes stay out of the scanner light.
	for part in player.get_node("Visual").find_children("*", "MeshInstance3D", true, false):
		part.layers = 2


func in_cover(point: Vector3) -> int:
	var count := 0
	for shape in shelters:
		var box := shape.shape as BoxShape3D
		if not shape.disabled and AABB(-box.size / 2, box.size).has_point(shape.to_local(point)):
			count += 1
	if guard_up and absf(point.x - bed.global_position.x) <= .82 and point.y < 1.7:
		count += 1
	return count


func _physics_process(delta: float) -> void:
	if stage == Stage.COMPLETE:
		if Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()
		return
	elapsed += delta
	_move_bed()
	hidden_count = in_cover(player.global_position + Vector3.UP * .95)
	player.get_node("Visual").sheltered = hidden_count > 0
	scanner.lamp.light_cull_mask = light_mask & ~2 if hidden_count else light_mask
	var caught: bool = scanner.scan(self, delta)
	var proximity := absf(player.position.x - scanner.position.x)
	var tension := 1.0 - smoothstep(absf(scanner.radius), absf(scanner.radius) + 2.0, proximity)
	player.get_node("Soundscape").blend(delta, 0.0 if hidden_count else tension, 0.0, scanner.exposure > 0.0)
	if caught or Input.is_action_just_pressed("restart"):
		_release()
		player.global_position = spawn
		player.reset_motion()
		scanner.exposure = 0.0
		scanner.mode = scanner.Mode.PATROL
		scanner.lamp.light_energy = scanner.base_energy
		scanner.applied_energy = scanner.base_energy
		elapsed = 0
		return
	_puzzle(delta)
	_prompt()


func _near_flower() -> bool:
	return absf(player.position.x - bed.position.x) <= 1.05 and player.is_on_floor()


func _release() -> void:
	player.grabbing = false
	if hauling:
		hauling = false
		player.speed = walk_speed


func _move_bed() -> void:
	if player.grabbing and not Input.is_action_pressed("grab"):
		player.grabbing = false
	if stage != Stage.FLOWER:
		return
	if not Input.is_action_pressed("grab") or not player.is_on_floor():
		_release()
		return
	if not hauling:
		if not _near_flower(): return
		hauling = true
		player.speed = 1.65
		offset = clampf(player.position.x - bed.position.x, -.68, .68)
		if not guard_up:
			guard_up = true
			create_tween().tween_property(bed.get_node("Guard"), "scale:y", 1.0, .32)
			create_tween().tween_property(flower, "position:x", .48, .32)
	bed.position.x = clampf(player.position.x - offset, .6, target.position.x)
	if not _near_flower():
		_release()
	elif bed.position.x >= target.position.x - .08:
		bed.position.x = target.position.x
		stage = Stage.ALIGNED
		_release()
		player.grabbing = true


func _puzzle(delta: float) -> void:
	if stage == Stage.ALIGNED:
		var petals := flower.global_position + Vector3.UP * .56
		var exclude: Array[RID] = [player.get_rid()]
		if scanner.illuminates(petals, exclude):
			charge += delta
		target.get_node("Glow").light_energy = 1.0 + 6.0 * charge
		if charge >= .25:
			stage = Stage.CHARGED
			spawn = Vector3(bed.position.x - .47, .01, 0)
			var white := StandardMaterial3D.new()
			white.albedo_color = Color(1, .99, .91)
			white.emission_enabled = true
			white.emission = Color(.75, .9, 1)
			var mesh: MeshInstance3D = flower.find_children("*", "MeshInstance3D", true, false)[0]
			for i in mesh.mesh.get_surface_count():
				var color: Color = mesh.mesh.surface_get_material(i).albedo_color
				if color.r > .7 and color.g < .35:
					mesh.set_surface_override_material(i, white)
	elif stage == Stage.CHARGED and _near_flower() and Input.is_action_just_pressed("grab"):
		stage = Stage.OPENING
		gate.get_node("Indicator").show()
		if player.get_node("Soundscape").audible:
			player.get_node("Soundscape").sounds.gate.play()
		var lift := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
		lift.tween_property(gate.get_node("Shutter"), "position:y", 3.15, 1.2)
		lift.tween_property(gate.get_node("Shutter"), "scale:y", .01, 1.2)
		lift.tween_property(gate.get_node("Glow"), "light_energy", 2.4, 1.2)
		lift.tween_property(flower, "scale", Vector3.ONE * .01, .35)
		lift.chain().tween_callback(_unlock)
	elif stage == Stage.OPEN and player.position.x >= gate.position.x - .2 and player.is_on_floor():
		stage = Stage.COMPLETE
		player.reset_motion()
		player.set_physics_process(false)
		hint.anchor_top = .45
		hint.anchor_bottom = .45
		hint.add_theme_font_size_override("font_size", 26)
		create_tween().tween_property($HUD/Fade, "color:a", .87, .8)


func _unlock() -> void:
	gate.get_node("Barrier/Lock").set_deferred("disabled", true)
	stage = Stage.OPEN


func _prompt() -> void:
	if stage == Stage.COMPLETE:
		hint.text = "Đã thoát khỏi Nhà kính · Hạt giống vẫn còn đỏ.\nR   Chơi lại từ đầu"
	elif scanner.exposure > 0 and not hidden_count:
		hint.text = "Rời vùng sáng!"
	elif stage == Stage.OPEN:
		hint.text = "Qua cửa bên phải  →  Nấp sau cột khi đèn quay lại"
	elif stage == Stage.OPENING:
		hint.text = "Đang mở cửa…"
	elif player.grabbing:
		hint.text = "Thả E và D   ·   Bồn đã vào vị trí"
	elif stage == Stage.CHARGED:
		hint.text = "Đã lưu điểm hồi sinh   ·   Nhấn E cạnh hoa để lấy hạt và mở cửa"
	elif stage == Stage.ALIGNED:
		hint.text = "Thả E   ·   Nấp sát bồn, chờ đèn chiếu vào hoa"
	elif hauling or _near_flower():
		hint.text = "Giữ E + D   ·   Kéo bồn đến vạch sáng bên phải"
	else:
		hint.text = "A / D   ·   Tránh đèn và đến gần bông hoa đỏ" if not guard_up else "Đến cạnh bồn hoa để kéo tiếp   ·   R hồi sinh"
