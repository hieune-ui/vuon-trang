extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var scanner = $Scanner
@onready var shelters := [$Walkway/WestPier/Shelter/Width, $Walkway/EastPier/Shelter/Width]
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
	return count


func _physics_process(delta: float) -> void:
	elapsed += delta
	hidden_count = in_cover(player.global_position + Vector3.UP * .95)
	player.get_node("Visual").sheltered = hidden_count > 0
	scanner.lamp.light_cull_mask = light_mask & ~2 if hidden_count else light_mask
	var caught: bool = scanner.scan(self, delta)
	var proximity := absf(player.position.x - scanner.position.x)
	var tension := 1.0 - smoothstep(absf(scanner.radius), absf(scanner.radius) + 2.0, proximity)
	player.get_node("Soundscape").blend(delta, 0.0 if hidden_count else tension, 0.0, scanner.exposure > 0.0)
	if caught or Input.is_action_just_pressed("restart"):
		player.global_position = spawn
		player.reset_motion()
		scanner.exposure = 0.0
		scanner.mode = scanner.Mode.PATROL
		scanner.lamp.light_energy = scanner.base_energy
		scanner.applied_energy = scanner.base_energy
		elapsed = 0
