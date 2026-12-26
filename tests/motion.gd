extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var level = load("res://scenes/movement_test.tscn").instantiate()
	root.add_child(level)
	var p = level.get_node("Player")
	var late_jump := false
	var buffered := false
	var hung := false
	var climbed := false
	for i in 215:
		await physics_frame
		if i == 10: Input.action_press("move_right")
		if i == 81:
			late_jump = not p.is_on_floor()
			Input.action_press("jump")
		if i == 83:
			late_jump = late_jump and p.velocity.y > 0
			Input.action_release("jump")
		if i == 126:
			buffered = not p.is_on_floor() and p.velocity.y < 0
			Input.action_press("jump")
		if i == 128: Input.action_release("jump")
		if i == 133: buffered = buffered and p.velocity.y > 0
		if p.state == p.State.HANG:
			hung = true
			Input.action_press("climb")
		if p.is_on_floor() and p.position.y > 1.9: climbed = true
		if absf(p.position.z) > .001:
			quit(1)
			return
	print("coyote=", late_jump, " buffer=", buffered, " hang=", hung, " climb=", climbed)
	quit(0 if late_jump and buffered and hung and climbed else 1)
