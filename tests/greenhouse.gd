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
	level.set_physics_process(true)
	for tick in 12: await physics_frame
	check(scanner.exposure>0 and scanner.mode == scanner.Mode.SUSPICIOUS, "Warning")
	for tick in 28: await physics_frame
	check(absf(level.player.position.x-level.spawn.x)<.01, "Respawn after exposure")
	print("Greenhouse failures: ",failures)
	quit(1 if failures else 0)
