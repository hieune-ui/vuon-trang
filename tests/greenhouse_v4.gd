extends SceneTree

func _initialize():
	call_deferred("run")


func run():
	var level = preload("res://scenes/vertical_slice_greenhouse.tscn").instantiate()
	root.add_child(level)
	var actor = level.player
	var lock = level.get_node("Walkway/Exit/Barrier/Lock")
	for tick in 130: await physics_frame
	Input.action_press("move_right")
	for tick in 100:
		await physics_frame
		if actor.position.x >= -.14: break
	Input.action_press("grab")
	for tick in 170: await physics_frame
	Input.action_release("move_right")
	Input.action_release("grab")
	print("Dock ", level.stage, " x=",actor.position.x)
	if level.stage < level.Stage.ALIGNED or lock.disabled:
		quit(1)
		return
	for tick in 460:
		await physics_frame
		if level.stage == level.Stage.CHARGED: break
	print("Charge ",level.charge, " checkpoint=", level.spawn)
	if level.stage != level.Stage.CHARGED or not level.hidden_count or lock.disabled:
		quit(2)
		return
	Input.action_press("grab")
	await physics_frame
	await physics_frame
	Input.action_release("grab")
	for tick in 85: await physics_frame
	if not lock.disabled or level.stage != level.Stage.OPEN:
		quit(3)
		return
	# Walk out of cover and wait for the sweep.
	Input.action_press("move_right")
	for tick in 21: await physics_frame
	Input.action_release("move_right")
	for tick in 500:
		await physics_frame
		if level.elapsed < .01: break
	print("Respawn ",actor.position.x, " gate=",level.stage)
	if absf(actor.position.x - level.spawn.x) > .02 or level.spawn.x < 3 or not lock.disabled:
		quit(4)
		return
	Input.action_press("move_right")
	for tick in 90: await physics_frame
	Input.action_release("move_right")
	print("Exit ", actor.position.x, " stage=", level.stage)
	quit(0 if level.stage == level.Stage.COMPLETE else 5)
