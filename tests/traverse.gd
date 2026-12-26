extends SceneTree

func _initialize():
	call_deferred("run")

func hold(action, down):
	if down: Input.action_press(action)
	else: Input.action_release(action)

func run():
	var level = load("res://scenes/orchard.tscn").instantiate()
	root.add_child(level)
	var p = level.player
	var retry := OS.get_cmdline_user_args().has("--retry")
	var resets := [1130,2210,2955,4145,5680]
	var waiting := false
	var section := -1
	var cue := 0
	var deaths := 0
	var since := 0
	var chapter := 0
	var start := 0
	hold("climb",true)
	for tick in 144000:
		await physics_frame
		var x: float = p.position.x
		hold("restart", false)
		if retry and not resets.is_empty() and x >= resets.front() and not waiting:
			resets.pop_front()
			waiting = true
			hold("restart", true)
			continue
		if waiting and deaths != level.deaths:
			waiting = false
			if absf(x - level.checkpoint) > .15 or p.state != 0:
				push_error("Bad checkpoint " + str(x))
				quit(1)
				return
			for body in level.chunks[level.current].pots:
				if body.position.distance_to(body.home)>.08:
					push_error("Planter did not reset")
					quit(1)
					return
		if level.chapter != chapter or level.completed:
			print("CHAPTER ", chapter+1," seconds ",(tick-start)/60.0)
			chapter = level.chapter
			start = tick
		if level.completed:
			print("END seconds=",tick/60.0," deaths=",deaths)
			quit(0 if not retry or (resets.is_empty() and deaths>=5) else 1)
			return
		if level.current != section or deaths != level.deaths:
			since = tick
			section = level.current
			deaths = level.deaths
			cue = 0
			print("section ",section," at ",tick/60.0," deaths ",deaths)
		var chunk = level.chunks[section]
		var right := true
		var grab := false
		var left := false
		var jump := false
		if cue < chunk.cues.size():
			var cmd = chunk.cues[cue]
			match cmd[0]:
				"jump":
					if x>=cmd[1] and p.is_on_floor():
						jump = true
						cue += 1
				"drag":
					var pot = cmd[1]
					var dx: float = cmd[2]-pot.position.x
					if absf(dx)<.04:
						cue += 1
						right = false
					elif x>=pot.position.x-1.28 and p.is_on_floor() and p.position.y<.1:
						grab = true
						left = dx<0
						right = not left
				"scan":
					var lamp = cmd[1]
					if x >= lamp.position.x-absf(lamp.radius)-1.35:
						var phase := fposmod(level.elapsed/lamp.cycle + (0.5 if lamp.radius<0 else 0.0),1.0)
						if phase>.21 and phase<.42:
							cue += 1
						else: right = false
		hold("move_right",right)
		hold("move_left",left)
		hold("grab",grab)
		hold("jump",jump)
		if tick-since>3600:
			print("STUCK ",p.position," state=",p.state," cue=",cue," ",chunk.cues)
			quit(1)
			return
	quit(1)
