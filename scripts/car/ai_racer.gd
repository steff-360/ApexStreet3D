class_name AIRacer
extends VehicleBody3D

## Auto rival controlado por IA que sigue los checkpoints de un circuito.

@export var engine_power: float = 265.0
@export var max_steer: float = 0.45
@export var waypoint_reach_dist: float = 10.0

var waypoints: Array[Vector3] = []
var current_wp: int = 0
var current_lap: int = 1
var total_laps: int = 2
var is_active: bool = false
var finished: bool = false
var lane_offset: Vector3 = Vector3.ZERO
var _paint_color: Color = Color(0.15, 0.55, 1.0, 1.0)

@onready var chassis_mesh: MeshInstance3D = $ChassisMesh


func setup(route: Array[Vector3], laps: int, color: Color, offset: Vector3) -> void:
	waypoints = route
	total_laps = laps
	_paint_color = color
	lane_offset = offset
	current_wp = 1 if waypoints.size() > 1 else 0
	current_lap = 1
	finished = false
	is_active = true
	if chassis_mesh:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = _paint_color
		mat.metallic = 0.45
		mat.roughness = 0.25
		chassis_mesh.material_override = mat


func _physics_process(_delta: float) -> void:
	if not is_active or finished or waypoints.is_empty():
		engine_force = 0.0
		brake = 12.0
		return

	var target := waypoints[current_wp] + lane_offset
	var to_target := target - global_position
	to_target.y = 0.0

	if to_target.length() < waypoint_reach_dist:
		current_wp += 1
		if current_wp >= waypoints.size():
			current_wp = 0
			current_lap += 1
			if current_lap > total_laps:
				finished = true
				return

	var forward := Vector3(global_transform.basis.z.x, 0.0, global_transform.basis.z.z).normalized()
	var dir := to_target.normalized()
	var cross_y := forward.cross(dir).y
	var dot := forward.dot(dir)

	var steer_dir := clampf(cross_y * 1.8, -1.0, 1.0)
	if dot < 0.0:
		steer_dir = 1.0 if cross_y >= 0.0 else -1.0
	steering = steer_dir * max_steer

	var speed_kmh := linear_velocity.length() * 3.6
	var corner_factor := clampf(dot, 0.35, 1.0)
	if speed_kmh > 110.0 and dot < 0.7:
		engine_force = 0.0
		brake = 6.0
	else:
		brake = 0.0
		engine_force = engine_power * corner_factor
