extends Node3D

const ALERT_GAIN := 1.4

enum Mode { PATROL, SUSPICIOUS, CHASE }

@export_range(0.5, 20.0) var cycle := 6.0
@export var radius := 4.0
@export var floor_height := 0.0
@export_range(0.05, 2.0) var warning_time := 0.5
@export var phase_offset := 0.0
@onready var lamp: SpotLight3D = $SpotLight3D
@onready var cone: MeshInstance3D = $Cone
var mode := Mode.PATROL
var exposure := 0.0
var base_energy: float
var applied_energy: float


func _ready() -> void:
	base_energy = lamp.light_energy
	applied_energy = base_energy
	align_cone()


func align_cone() -> void:
	# Map the mesh's -Y axis to the spotlight's -Z axis and keep its apex at the lens.
	cone.visible = lamp.visible and lamp.light_energy > 0.0
	var mesh := cone.mesh as CylinderMesh
	var slope := tan(deg_to_rad(lamp.spot_angle))
	var axis := -lamp.global_basis.z.normalized()
	var lowest := -axis.y - slope * Vector2(axis.x, axis.z).length()
	var length := minf(lamp.spot_range, (lamp.global_position.y - floor_height + 0.25) / maxf(.01, lowest))
	var radial := length * slope / mesh.bottom_radius
	var basis_local := lamp.transform.basis * Basis(Vector3.RIGHT, PI / 2)
	cone.transform = Transform3D(
		basis_local * Basis.from_scale(Vector3(radial, length / mesh.height, radial)),
		lamp.position - basis_local.y * length * .5)
	cone.set_instance_shader_parameter("mesh_height", mesh.height)
	cone.set_instance_shader_parameter("floor_y", floor_height)
	cone.set_instance_shader_parameter("light_range", lamp.spot_range)


func illuminates(point: Vector3, exclude: Array[RID] = []) -> bool:
	if not lamp.is_visible_in_tree() or lamp.light_energy <= 0 or point.y < floor_height:
		return false
	var local := lamp.to_local(point)
	if local.z >= 0 or local.length_squared() >= lamp.spot_range * lamp.spot_range:
		return false
	var width := -local.z * tan(deg_to_rad(lamp.spot_angle))
	if local.x * local.x + local.y * local.y > width * width:
		return false
	var ray := PhysicsRayQueryParameters3D.create(lamp.global_position, point, 3, exclude)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func scan(route, delta: float) -> bool:
	var offset := radius * sin(TAU * route.elapsed / cycle + phase_offset)
	rotation.z = atan2(offset, maxf(.01, global_position.y - floor_height))
	align_cone()
	var origin: Vector3 = route.player.global_position
	var exclude: Array[RID] = [route.player.get_rid()]
	var hit: bool = route.hidden_count == 0 and (
		illuminates(origin + Vector3.UP * .95, exclude)
		or illuminates(origin + Vector3.UP * 1.4, exclude))
	# Inspector edits apply to the displayed energy of the previous frame.
	if not is_equal_approx(applied_energy, lamp.light_energy):
		base_energy = lamp.light_energy / (ALERT_GAIN if mode != Mode.PATROL else 1.0)
	exposure = exposure + delta if hit else maxf(0.0, exposure - delta * 2.0)
	mode = Mode.CHASE if exposure >= warning_time else (Mode.SUSPICIOUS if hit else Mode.PATROL)
	applied_energy = base_energy * (ALERT_GAIN if hit else 1.0)
	lamp.light_energy = applied_energy
	return mode == Mode.CHASE
