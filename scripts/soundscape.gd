extends Node3D

# Imported OGG takes priority over WAV of the same name.
const BEDS := ["wind", "machine", "leaves"]
@export_range(0.1, 4.0) var fade_seconds := 0.85
var sounds := {}
var audible := DisplayServer.get_name() != "headless"
var forest := false
var mix := Vector3(1, 0, 0)
var player


func _ready() -> void:
	player = get_parent()
	player.get_node("Visual").footstep.connect(_step)
	for key in BEDS + ["step", "earth", "scrape", "gate", "breath", "bird"]:
		var speaker = AudioStreamPlayer.new() if key in BEDS else AudioStreamPlayer3D.new()
		speaker.name = key
		add_child(speaker)
		sounds[key] = speaker
		for ext in ["ogg", "wav"]:
			var path := "res://assets/audio/%s.%s" % [key, ext]
			if ResourceLoader.exists(path):
				speaker.stream = load(path)
				break
		speaker.volume_db = -9
		if key in BEDS and audible and speaker.stream:
			speaker.volume_db = -65
			speaker.finished.connect(speaker.play)
			speaker.play()
	var listener := AudioListener3D.new()
	add_child(listener)
	listener.make_current()


func _step() -> void:
	if not audible: return
	sounds["earth" if forest else "step"].play()
	if player.grabbing: sounds.scrape.play()


func blend(delta: float, danger: float, outside := 0.0, chase := false) -> void:
	if not audible: return
	forest = outside > .5
	var target := Vector3(maxf(0, 1-danger-outside), danger, outside)
	mix = mix.lerp(target, 1.0 - exp(-3.0*delta/fade_seconds))
	for i in BEDS.size():
		sounds[BEDS[i]].volume_db = linear_to_db(.001 + .45*sqrt(maxf(mix[i],0)))
	if chase and not sounds.breath.playing: sounds.breath.play()
	if forest and not sounds.bird.playing and randf()<delta*.25: sounds.bird.play()


func _exit_tree():
	for speaker in sounds.values():
		if not is_instance_valid(speaker): continue
		if speaker.finished.is_connected(speaker.play):
			speaker.finished.disconnect(speaker.play)
		speaker.stop()
