extends CanvasLayer

var box := VBoxContainer.new()
var panel := PanelContainer.new()
var start := Button.new()
var ended := false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(panel)
	panel.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	panel.position = Vector2(46, -178)
	panel.set_anchor_and_offset(SIDE_TOP, .5, -178)
	panel.set_anchor_and_offset(SIDE_BOTTOM, .5, 178)
	panel.custom_minimum_size.x = 310
	var style := StyleBoxFlat.new()
	style.bg_color = Color("142123ed")
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	panel.add_child(box)
	box.add_theme_constant_override("separation", 8)
	label("V Ư Ờ N   T R Ắ N G", 23)
	start.text = "Chơi"
	box.add_child(start)
	start.pressed.connect(resume)
	label("Âm lượng", 14)
	var volume := HSlider.new()
	volume.value = db_to_linear(AudioServer.get_bus_volume_db(0))*100
	volume.value_changed.connect(func(v): AudioServer.set_bus_volume_db(0,linear_to_db(v/100)))
	box.add_child(volume)
	var resolution := OptionButton.new()
	for s in ["1152 × 648", "1280 × 720", "1600 × 900", "1920 × 1080"]:
		resolution.add_item(s)
	resolution.item_selected.connect(func(i):
		var w = [1152,1280,1600,1920][i]
		get_window().size = Vector2i(w,w*9/16)
		get_window().move_to_center())
	box.add_child(resolution)
	var exit := Button.new()
	exit.text = "Thoát"
	exit.pressed.connect(get_tree().quit)
	box.add_child(exit)
	label("hieune-ui   /   The White Orchard", 13)
	label("Mô hình & âm thanh tạo cho dự án", 12)
	show_menu()

func label(text: String, size: int):
	var item := Label.new()
	item.text = text
	item.add_theme_font_size_override("font_size", size)
	box.add_child(item)

func show_menu():
	visible = true
	get_tree().paused = true
	start.grab_focus()

func resume():
	visible = false
	get_tree().paused = false
	if ended:
		get_tree().reload_current_scene.call_deferred()
	else:
		start.text = "Tiếp tục"

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel") and not ended:
		if visible: resume()
		else: show_menu()

func finish():
	ended = true
	start.text = "Chơi lại"
	show_menu()
