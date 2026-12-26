@tool
extends EditorScript

# Run on an empty Node3D scene. Keep preview scenery separate from gameplay.
func _run() -> void:
	var root := get_scene()
	if not root is Node3D or root.get_child_count() != 0:
		push_warning("Chọn cảnh Node3D trống để dựng mẫu nhà kính.")
		return
	var group := Node3D.new()
	group.name = "GreenhousePreview"
	root.add_child(group)
	group.owner = root
	for i in range(-2, 3):
		var rib := preload("res://assets/models/glass_rib.glb").instantiate()
		group.add_child(rib, true)
		rib.owner = root
		rib.position = Vector3(8 * i, 0, -4)
		for side in [-1, 1]:
			var tree := preload("res://assets/models/orchard_tree.glb").instantiate()
			group.add_child(tree, true)
			tree.owner = root
			tree.position = Vector3(8 * i + side * 2, 0, -6)
		var lamp := SpotLight3D.new()
		group.add_child(lamp, true)
		lamp.owner = root
		lamp.position = Vector3(8 * i, 7, 0)
		lamp.rotation.x = -PI / 2
		lamp.spot_range = 10
		lamp.spot_angle = 14
		lamp.shadow_enabled = false
	EditorInterface.mark_scene_as_unsaved()
