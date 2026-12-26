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
	collision_mask = 3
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
	# Test the leading body only. The trailing body moves into vacated space.
	if signf(axis) == signf(gap.x):
		if test_move(global_transform, motion): return true
	elif player.test_move(player.global_transform, motion):
		return true
	if absf(position.x + motion.x - home.x) > 7.0: return true
	position += motion
	player.position += motion
	return true
