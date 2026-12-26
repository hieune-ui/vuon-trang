extends SceneTree

# Continuous traversal using input actions only. No teleport or invulnerability.
const EDGES := [8, 15, 31, 33, 49, 89, 110, 112, 125, 132, 140, 150, 159, 164]

func _initialize():
	call_deferred("test")

func hold(action: String, active: bool):
	if active:
		Input.action_press(action)
	else:
		Input.action_release(action)

func test():
	var level = load("res://scenes/orchard.tscn").instantiate()
	root.add_child(level)
	var player = level.player
	var pots = level.pots
	var rests := []
	if "--capture" in OS.get_cmdline_user_args():
		rests = [2, 20, 63.6, 96, 157, 171]
	var previous := 0.0
	for tick in 4800:
		await physics_frame
		var x: float = player.position.x
		if not rests.is_empty() and x >= rests.front() and player.is_on_floor():
			rests.pop_front()
			hold("move_right", false)
			hold("jump", false)
			for frame in 120: await physics_frame
		var pull = x > 45 and x < 55 and pots[1].position.x > 49.15 and x > pots[1].position.x - 1.29
		var push = (
			(x > 24 and x < 32 and pots[0].position.x < 31.85)
			or (x > 82 and x < 90 and pots[2].position.x < 88.95)
			or (x > 103 and x < 112 and pots[3].position.x < 110.9)
		)
		hold("move_left", pull)
		hold("move_right", not pull)
		hold("grab", push or pull)
		hold("climb", true)
		var jump := false
		for edge in EDGES:
			if edge == 49 and pots[1].position.x >= 50: continue
			if x > edge - 1.35 and x < edge + .6 and player.is_on_floor() and not push and not pull:
				jump = true
		hold("jump", jump)
		if x < previous - 1: print("Respawn ", level.checkpoint)
		previous = x
		if x > 179:
			print("END ", tick)
			hold("move_right", false)
			for frame in 240: await physics_frame
			for speaker in player.get_children():
				if speaker is AudioStreamPlayer3D: speaker.stop()
			for frame in 15: await physics_frame
			quit(0 if level.checkpoint == 156 else 1)
			return
	push_error("Traversal timed out at " + str(player.position))
	quit(1)
