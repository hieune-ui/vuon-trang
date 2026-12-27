extends Node3D

signal footstep
@onready var body = get_parent()
@onready var coat: Node3D = $Model/Coat
@onready var head: Node3D = $Model/Coat/Head
@onready var thighs := [$Model/Coat/ThighNear, $Model/Coat/ThighFar]
@onready var shins := [$Model/Coat/ThighNear/ShinNear, $Model/Coat/ThighFar/ShinFar]
@onready var arms := [$Model/Coat/ArmNear, $Model/Coat/ArmFar]
@onready var hands := [$Model/Coat/ArmNear/HandNear, $Model/Coat/ArmFar/HandFar]
var sheltered := false
var grip_side := 1.0
var facing := 1.0
var stride := 0.0
var breath := 0.0
var amount := 0.0


func _process(delta: float) -> void:
	var weight := 1.0 - exp(-17.0 * delta)
	var hanging: bool = body.state == body.State.HANG
	var climbing: bool = body.state == body.State.CLIMB
	var grounded: bool = body.is_on_floor() and not (hanging or climbing)
	var speed: float = absf(body.velocity.x)
	if body.grabbing:
		facing = grip_side
		speed = 2.1 * absf(Input.get_axis("move_left", "move_right"))
	elif absf(body.velocity.x) > .08:
		facing = signf(body.velocity.x)
	rotation.y = lerp_angle(rotation.y, PI if facing < 0 else 0.0, weight)
	var rest: bool = sheltered and grounded and speed < .05 and not body.grabbing
	amount = lerpf(amount, clampf(speed / 5.0, 0, 1) if grounded else 0.0, weight)
	breath += delta * 2.6
	var previous := int(stride / PI)
	if grounded and speed > .08:
		stride += delta * (3.1 + speed * 1.85)
		if int(stride / PI) != previous: footstep.emit()
	var lift := .075 * absf(sin(stride)) * amount + .009 * sin(breath)
	coat.position.y = lerpf(coat.position.y, .69 + lift - (.105 if rest else 0.0), weight)
	coat.rotation.z = lerpf(coat.rotation.z, -.18 if rest or climbing or body.grabbing else -.12*amount, weight)
	head.rotation.z = lerpf(head.rotation.z, .23 if hanging else .08 + .035*sin(breath), weight)
	for i in 2:
		var swing := sin(stride+i*PI)
		var hip := (.26 + .73*swing)*amount
		var knee := -maxf(0,cos(stride+i*PI))*.95*amount
		var shoulder := -swing*.7*amount + .045*sin(breath+i)
		var elbow := amount*.8+.15
		if not grounded:
			hip = .72 if i==0 else -.16
			knee = -.82 if i==0 else -.42
			shoulder = 2.55 if hanging else (2.06 if climbing else .72-swing)
			elbow = .5 if climbing else -.23
		elif rest:
			hip = .64 if i==0 else .31
			knee = -1.06
			shoulder = .78 if i==0 else -.15
			elbow = .6
		elif body.grabbing:
			shoulder = 1.32
			elbow = .54
		thighs[i].rotation.z = lerpf(thighs[i].rotation.z, hip, weight)
		shins[i].rotation.z = lerpf(shins[i].rotation.z, knee, weight)
		arms[i].rotation.z = lerpf(arms[i].rotation.z, shoulder, weight)
		hands[i].rotation.z = lerpf(hands[i].rotation.z, elbow, weight)
