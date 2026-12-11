class_name CarController
extends VehicleBody3D

## Controlador principal del vehículo con soporte de derrape, nitro y tuning modular.

signal telemetry_updated(speed_kmh: float, nitro_ratio: float)
signal drift_updated(points: int, is_drifting: bool)
signal drift_banked(earned_money: int, earned_rep: int)

@export var base_engine_force: float = 280.0
@export var max_steer_angle: float = 0.46
@export var steer_speed: float = 6.5
@export var brake_power: float = 18.0
@export var nitro_bonus_force: float = 340.0

var tuning: CarTuningData
var nitro_amount: float = 100.0
var max_nitro: float = 100.0
var is_in_garage: bool = false

@onready var wheel_fl: VehicleWheel3D = $WheelFL
@onready var wheel_fr: VehicleWheel3D = $WheelFR
@onready var wheel_rl: VehicleWheel3D = $WheelRL
@onready var wheel_rr: VehicleWheel3D = $WheelRR

@onready var chassis_mesh: MeshInstance3D = $BodyVisuals/ChassisMesh
@onready var spoiler_lip: Node3D = $BodyVisuals/SpoilerLip
@onready var spoiler_gt: Node3D = $BodyVisuals/SpoilerGT
@onready var camera_rig: Node3D = $CameraRig
@onready var chase_camera: Camera3D = $CameraRig/SpringArm3D/Camera3D

var _paint_material: StandardMaterial3D
var _rim_material: StandardMaterial3D
var _current_steer: float = 0.0
var _base_fov: float = 72.0
var _drift_points: float = 0.0
var _drift_grace_timer: float = 0.0
var _is_drifting: bool = false


func _ready() -> void:
	_setup_materials()
	tuning = CarTuningData.load_or_create()
	apply_tuning(tuning)
	camera_rig.top_level = true
	camera_rig.global_position = global_position


func _setup_materials() -> void:
	_paint_material = StandardMaterial3D.new()
	_paint_material.metallic = 0.45
	_paint_material.roughness = 0.25
	chassis_mesh.material_override = _paint_material

	_rim_material = StandardMaterial3D.new()
	_rim_material.metallic = 0.8
	_rim_material.roughness = 0.2

	for wheel in [wheel_fl, wheel_fr, wheel_rl, wheel_rr]:
		var rim := wheel.get_node_or_null("RimMesh") as MeshInstance3D
		if rim:
			rim.material_override = _rim_material


func apply_tuning(data: CarTuningData) -> void:
	tuning = data
	if _paint_material:
		_paint_material.albedo_color = tuning.paint_color
	if _rim_material:
		_rim_material.albedo_color = tuning.rim_color

	spoiler_lip.visible = (tuning.spoiler_style == 1)
	spoiler_gt.visible = (tuning.spoiler_style == 2)

	max_nitro = 100.0 + (tuning.nitro_level - 1) * 40.0
	nitro_amount = min(nitro_amount, max_nitro)

	var base_rear_grip := 1.75 if tuning.drift_tires else 2.5
	wheel_rl.wheel_friction_slip = base_rear_grip
	wheel_rr.wheel_friction_slip = base_rear_grip


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("reset_car") and not is_in_garage:
		reset_car()

	var speed_kmh := linear_velocity.length() * 3.6
	var throttle := 0.0
	var steer_target := 0.0
	var braking := 0.0
	var using_nitro := false

	if not is_in_garage:
		throttle = Input.get_action_strength("accelerate") - Input.get_action_strength("brake_reverse")
		steer_target = Input.get_action_strength("steer_left") - Input.get_action_strength("steer_right")

		# Reducir ángulo máximo a alta velocidad para mejor control
		var speed_factor := clampf(1.0 - (speed_kmh / 220.0) * 0.55, 0.4, 1.0)
		steer_target *= max_steer_angle * speed_factor

		if Input.is_action_pressed("nitro") and nitro_amount > 1.0 and throttle > 0.1:
			using_nitro = true
			nitro_amount = maxf(0.0, nitro_amount - 28.0 * delta)
		else:
			nitro_amount = minf(max_nitro, nitro_amount + (8.0 + tuning.nitro_level * 2.0) * delta)

		# Freno de mano / derrape
		var handbrake := Input.is_action_pressed("handbrake")
		var normal_rear_grip := 1.75 if tuning.drift_tires else 2.5
		var target_grip := 0.85 if handbrake else normal_rear_grip
		wheel_rl.wheel_friction_slip = lerpf(wheel_rl.wheel_friction_slip, target_grip, 12.0 * delta)
		wheel_rr.wheel_friction_slip = lerpf(wheel_rr.wheel_friction_slip, target_grip, 12.0 * delta)
		if handbrake:
			braking = brake_power * 0.55
	else:
		braking = brake_power

	_current_steer = lerpf(_current_steer, steer_target, steer_speed * delta)
	steering = _current_steer

	var engine_multiplier := 1.0 + (tuning.engine_level - 1) * 0.25
	var current_force := throttle * base_engine_force * engine_multiplier
	if using_nitro:
		current_force += nitro_bonus_force * (1.0 + (tuning.nitro_level - 1) * 0.2)

	engine_force = current_force
	brake = braking

	_update_camera(delta, using_nitro)
	_update_drift(delta, speed_kmh)
	telemetry_updated.emit(speed_kmh, nitro_amount / max_nitro)


func _update_drift(delta: float, speed_kmh: float) -> void:
	if is_in_garage:
		return

	var horiz_vel := Vector3(linear_velocity.x, 0.0, linear_velocity.z)
	var on_ground := wheel_rl.is_in_contact() or wheel_rr.is_in_contact()
	var drifting_now := false

	if on_ground and speed_kmh > 22.0 and horiz_vel.length() > 1.0:
		var forward := Vector3(global_transform.basis.z.x, 0.0, global_transform.basis.z.z).normalized()
		var vel_dir := horiz_vel.normalized()
		var slip_angle := forward.angle_to(vel_dir)
		if slip_angle > deg_to_rad(16.0) and slip_angle < deg_to_rad(115.0):
			drifting_now = true
			_drift_points += speed_kmh * slip_angle * 1.4 * delta
			_drift_grace_timer = 0.85

	if drifting_now:
		_is_drifting = true
		drift_updated.emit(int(_drift_points), true)
	elif _is_drifting:
		_drift_grace_timer -= delta
		if _drift_grace_timer <= 0.0:
			_is_drifting = false
			if _drift_points >= 25.0:
				var earned_money := maxi(10, int(_drift_points / 4.0))
				var earned_rep := maxi(5, int(_drift_points / 8.0))
				drift_banked.emit(earned_money, earned_rep)
			_drift_points = 0.0
			drift_updated.emit(0, false)


func _update_camera(delta: float, using_nitro: bool) -> void:
	if is_in_garage:
		# Cámara orbital suave alrededor del auto en el taller
		camera_rig.global_position = camera_rig.global_position.lerp(global_position + Vector3(0, 1.1, 0), 8.0 * delta)
		camera_rig.rotate_y(0.35 * delta)
		chase_camera.fov = lerpf(chase_camera.fov, 60.0, 6.0 * delta)
		return

	camera_rig.global_position = camera_rig.global_position.lerp(global_position + Vector3(0, 1.25, 0), 14.0 * delta)
	var target_yaw := global_rotation.y
	camera_rig.rotation.y = lerp_angle(camera_rig.rotation.y, target_yaw, 6.0 * delta)
	camera_rig.rotation.x = lerpf(camera_rig.rotation.x, -0.18, 6.0 * delta)

	var target_fov := _base_fov + (10.0 if using_nitro else 0.0)
	chase_camera.fov = lerpf(chase_camera.fov, target_fov, 6.0 * delta)


func reset_car() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_position += Vector3(0, 1.5, 0)
	rotation = Vector3(0, rotation.y, 0)
