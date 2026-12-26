extends SceneTree

# Targeted fixtures only. The separate traversal test walks the entire route.
func _initialize():
	call_deferred("run")

func run():
	var level = load("res://scenes/orchard.tscn").instantiate()
	root.add_child(level)
	for section in [level.layout.starts[2],level.layout.pursuit]:
		level.player.position = Vector3(section+1,.01,0)
		for i in 8: await physics_frame
		var before: int = level.deaths
		if section == level.layout.pursuit:
			level.player.position.x = section + 5
		else:
			var chunk = level.chunks[level.current]
			level.player.position.x = chunk.cover[0]
			for i in 500: await physics_frame
			if level.deaths!=before:
				push_error("Cover failed")
				quit(1)
				return
			var lamp = chunk.lights[0]
			level.player.position.x = lamp.position.x + 3.2
		for i in 600:
			await physics_frame
			if level.deaths > before: break
		if level.deaths != before+1 or absf(level.player.position.x-section)>.1:
			push_error("Failed to detect or recover at " + str(section))
			quit(1)
			return
		print("Recovered at ", section)
	quit(0)
