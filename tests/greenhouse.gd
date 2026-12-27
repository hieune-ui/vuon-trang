extends SceneTree

var failures := 0


func check(ok: bool, note: String):
	if not ok:
		failures += 1
		push_error(note)


func _initialize():
	call_deferred("run")


func run():
	var level = preload("res://scenes/vertical_slice_greenhouse.tscn").instantiate()
	root.add_child(level)
	await physics_frame
	await physics_frame
	var scanner = level.scanner
	var lamp: SpotLight3D = scanner.lamp
	var cone: MeshInstance3D = scanner.cone
	var mesh: CylinderMesh = cone.mesh
	for shape in level.shelters:
		var edge: float = shape.shape.size.x * .5
		for side in [-1, 1]:
			check(level.in_cover(shape.to_global(Vector3(side * (edge-.01), -1, 0))) == 1, "Inside pillar")
			check(level.in_cover(shape.to_global(Vector3(side * (edge+.01), -1, 0))) == 0, "Outside pillar")
		level.player.position.x = shape.global_position.x
		for tick in 470: await physics_frame
		check(absf(level.player.position.x-shape.global_position.x)<.01 and scanner.exposure==0, "Full sweep under cover")

	level.set_physics_process(false)
	scanner.position.y = 8.8
	lamp.spot_range = 10.0
	for angle in [7.0, 17.0, 24.0]:
		scanner.rotation.z = deg_to_rad(angle)
		lamp.spot_angle = angle
		scanner.align_cone()
		var r := 4.0*tan(deg_to_rad(angle))
		check(scanner.illuminates(lamp.to_global(Vector3(r-.02,0,-4))), "Inside beam")
		check(not scanner.illuminates(lamp.to_global(Vector3(r+.02,0,-4))), "Outside beam")
		check(not scanner.illuminates(lamp.to_global(Vector3(0,0,-10.1))), "Beyond range")
		var rim := lamp.to_local(cone.to_global(Vector3(mesh.bottom_radius,-mesh.height/2,0)))
		check(is_equal_approx(rim.x/-rim.z, tan(deg_to_rad(angle))), "Rendered slope")
		check(lamp.global_position.distance_to(cone.to_global(Vector3.UP*mesh.height/2))<.001, "Lens position")

	scanner.rotation.z = 0
	var wall := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = Vector3(2,.2,2)
	wall.position = lamp.to_global(Vector3(0,0,-2))
	wall.add_child(collider)
	root.add_child(wall)
	await physics_frame
	check(not scanner.illuminates(lamp.to_global(Vector3(0,0,-4))), "Occluded")
	wall.queue_free()
	await physics_frame
	await physics_frame
	level.player.position = Vector3(scanner.position.x,.01,0)
	scanner.radius = 0
	level.hidden_count = 0
	# Only the head is within range at this distance.
	lamp.spot_range = 7.6
	scanner.scan(level, .1)
	check(is_equal_approx(scanner.exposure, .1), "Head alone detected")
	# At the cone rim only the lower sample is inside.
	lamp.spot_range = 10.0
	level.player.position.x += (scanner.position.y - 1.18) * tan(deg_to_rad(lamp.spot_angle))
	lamp.light_energy = 21.0
	scanner.scan(level, .1)
	check(is_equal_approx(scanner.exposure, .2), "Chest alone detected")
	check(is_equal_approx(lamp.light_energy, 21.0), "Live edit keeps alert energy")
	level.player.global_position = level.spawn
	scanner.scan(level, .04)
	check(is_equal_approx(scanner.exposure, .12), "Exposure decays at double speed")
	check(is_equal_approx(lamp.light_energy, 15.0), "Alert gain removed once")
	scanner.scan(level, .1)
	check(scanner.exposure == 0.0, "Decay clamps to zero")

	level.player.position = Vector3(scanner.position.x,.01,0)
	level.set_physics_process(true)
	for tick in 12: await physics_frame
	check(scanner.exposure>0 and scanner.mode == scanner.Mode.SUSPICIOUS, "Warning")
	for tick in 28:
		await physics_frame
		if absf(level.player.position.x-level.spawn.x)<.01: break
	check(scanner.mode == scanner.Mode.PATROL and scanner.exposure == 0.0, "Immediate patrol")
	check(is_equal_approx(lamp.light_energy, 15.0) and is_equal_approx(scanner.applied_energy, 15.0),
		"Immediate light reset")
	check(absf(level.player.position.x-level.spawn.x)<.01, "Respawn after exposure")
	print("Greenhouse failures: ",failures)
	quit(1 if failures else 0)
