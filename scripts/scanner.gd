extends Node3D

enum Mode { PATROL, SUSPICIOUS, CHASE }
var mode := Mode.PATROL
var exposure := 0.0
var cycle := 6.0
var radius := 4.0

func scan(route, delta: float) -> bool:
	var p: Vector3 = route.player.position
	var target := position.x + radius * sin(TAU * route.elapsed / cycle)
	var dx := target - position.x
	rotation.z = atan2(dx, 7.0)
	$Cone.scale.y = sqrt(49.0 + dx * dx) / 7.0
	$Cone.position.y = -3.5 * $Cone.scale.y
	var point := p + Vector3.UP * 0.95
	var hit := absf(point.x - position.x - dx * (7 - point.y) / 7) < 1.15
	if hit and route.hidden_count == 0:
		var ray := PhysicsRayQueryParameters3D.create(global_position, point, 3, [route.player.get_rid()])
		hit = get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
	else:
		hit = false
	exposure = exposure + delta if hit else 0.0
	mode = Mode.CHASE if exposure > 0.5 else (Mode.SUSPICIOUS if hit else Mode.PATROL)
	$SpotLight3D.light_energy = 5 if hit else 2
	return mode == Mode.CHASE
