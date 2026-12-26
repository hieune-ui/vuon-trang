extends CharacterBody3D

enum State { MOVE, HANG, CLIMB }

@export var speed := 5.0
@export var acceleration := 32.0
@export var gravity := 22.0
@export var jump_speed := 8.7
@export var coyote_time := 0.1
@export var jump_buffer := 0.12

@onready var wall_ray: RayCast3D = $WallRay
@onready var top_ray: RayCast3D = $TopRay

var grabbing := false
var state := State.MOVE
var _grace := 0.0
var _buffer := 0.0
var _grab_delay := 0.0
var _lift_target: Vector3
var _stand_target: Vector3


func _physics_process(delta: float) -> void:
	global_position.z = 0.0
	velocity.z = 0.0
	if state == State.HANG:
		if Input.is_action_pressed("drop"):
			state = State.MOVE
			_grab_delay = 0.3
		elif Input.is_action_just_pressed("jump") or Input.is_action_pressed("climb"):
			state = State.CLIMB
		return
	if state == State.CLIMB:
		_climb(delta)
		return

	_grab_delay = maxf(0.0, _grab_delay - delta)
	_grace = coyote_time if is_on_floor() else maxf(0.0, _grace - delta)
	_buffer = jump_buffer if Input.is_action_just_pressed("jump") else maxf(0.0, _buffer - delta)
	var axis := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, axis * speed, acceleration * delta)
	if grabbing:
		velocity.x = 0.0
	velocity.y -= gravity * delta
	if _buffer > 0.0 and _grace > 0.0:
		velocity.y = jump_speed
		_grace = 0.0
		_buffer = 0.0
	move_and_slide()
	if not is_on_floor() and velocity.y <= 0.0 and axis != 0.0:
		if _grab_delay <= 0.0 and not Input.is_action_pressed("drop"):
			_try_grab(signf(axis))


func _try_grab(side: float) -> void:
	wall_ray.target_position.x = side * 0.5
	top_ray.position.x = side * 0.5
	wall_ray.force_raycast_update()
	top_ray.force_raycast_update()
	if not wall_ray.is_colliding() or not top_ray.is_colliding():
		return
	if wall_ray.get_collision_normal().x * side > -0.95 or top_ray.get_collision_normal().y < 0.95:
		return

	# The origin is at the feet. Check the whole route before snapping to the lip.
	var edge := Vector3(wall_ray.get_collision_point().x, top_ray.get_collision_point().y, 0)
	var hang := edge + Vector3(-side * 0.32, -1.4, 0)
	_lift_target = Vector3(hang.x, edge.y + 0.02, 0)
	_stand_target = edge + Vector3(side * 0.36, 0.02, 0)
	if test_move(global_transform, hang - global_position):
		return
	var pose := global_transform
	pose.origin = hang
	if test_move(pose, _lift_target - hang):
		return
	pose.origin = _lift_target
	if test_move(pose, _stand_target - _lift_target):
		return
	global_position = hang
	velocity = Vector3.ZERO
	_grace = 0.0
	_buffer = 0.0
	state = State.HANG


func _climb(delta: float) -> void:
	# Lift vertically before moving over the wall.
	var target := _lift_target if global_position.y < _lift_target.y else _stand_target
	var step := global_position.move_toward(target, 5.0 * delta) - global_position
	if move_and_collide(step) or global_position.is_equal_approx(_stand_target):
		state = State.MOVE

func reset_motion() -> void:
	state = State.MOVE
	velocity = Vector3.ZERO
	_grace = 0
	_buffer = 0
	_grab_delay = 0

