extends RigidBody3D

var home: Vector3
var held := false

func _ready() -> void:
	home = position
	lock_rotation = true
	axis_lock_linear_z = true
	axis_lock_linear_y = true
	freeze = true
	freeze_mode = FREEZE_MODE_KINEMATIC
	collision_layer = 2
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(1.6, 1.6, 1.4)
	add_child(shape)
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = shape.shape.size
	add_child(mesh)

func drag(player, axis: float, delta: float) -> bool:
	var gap: Vector3 = position - player.position
	held = absf(gap.x) < 1.36 and absf(gap.y - 0.82) < 0.15
	if not held:
		return false
	var motion := Vector3(axis * 2.1 * delta, 0, 0)
	if test_move(global_transform, motion) or player.test_move(player.global_transform, motion):
		if signf(axis) != signf(gap.x) or test_move(global_transform, motion):
			return true
	position += motion
	player.position += motion
	return true
