class_name WorldManager
extends Node3D

## Administra el mundo abierto por zonas (World Streaming), el HUD, el Taller y las Carreras.

@export var stream_radius: float = 260.0

var progress: PlayerProgress

var _zones := [
	{
		"name": "Centro Urbano",
		"scene_path": "res://scenes/world/zones/zone_downtown.tscn",
		"center": Vector3(0, 0, 0),
		"instance": null
	},
	{
		"name": "Autopista Sur",
		"scene_path": "res://scenes/world/zones/zone_highway.tscn",
		"center": Vector3(0, 0, 260),
		"instance": null
	},
	{
		"name": "Puerto Industrial",
		"scene_path": "res://scenes/world/zones/zone_port.tscn",
		"center": Vector3(-220, 0, 0),
		"instance": null
	},
	{
		"name": "Montaña (Touge)",
		"scene_path": "res://scenes/world/zones/zone_mountain.tscn",
		"center": Vector3(220, 0, 0),
		"instance": null
	}
]

@onready var player_car: CarController = $CarBase
@onready var zones_container: Node3D = $Zones
@onready var hud: RacingHUD = $HUD
@onready var garage_ui: GarageUI = $GarageUI
@onready var race_manager: RaceManager = $RaceManager


func _ready() -> void:
	progress = PlayerProgress.load_or_create()
	hud.update_progress(progress.money, progress.reputation)
	hud.update_race_idle()

	player_car.telemetry_updated.connect(hud.update_telemetry)
	player_car.drift_updated.connect(hud.update_drift)
	player_car.drift_banked.connect(_on_drift_banked)
	garage_ui.garage_closed.connect(_on_garage_closed)
	garage_ui.progress_changed.connect(hud.update_progress)

	race_manager.race_started.connect(_on_race_started)
	race_manager.race_updated.connect(hud.update_race_active)
	race_manager.race_finished.connect(_on_race_finished)

	_update_world_streaming()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("toggle_garage"):
		_toggle_garage()

	_update_world_streaming()
	hud.update_minimap(player_car.global_position, player_car.global_rotation.y)


func _toggle_garage() -> void:
	if player_car.is_in_garage:
		garage_ui._on_save_and_close_pressed()
	else:
		player_car.is_in_garage = true
		garage_ui.open_for_car(player_car, progress)


func _on_garage_closed() -> void:
	player_car.is_in_garage = false


func _on_drift_banked(earned_money: int, earned_rep: int) -> void:
	progress.money += earned_money
	progress.reputation += earned_rep
	progress.save_to_disk()
	hud.update_progress(progress.money, progress.reputation)
	hud.show_banner("DRIFT +$%d  |  +%d REP" % [earned_money, earned_rep], 2.0)


func _on_race_started(_total_laps: int) -> void:
	hud.show_banner("¡CARRERA INICIADA!", 1.8)


func _on_race_finished(elapsed_time: float, place: int, reward_money: int, reward_rep: int) -> void:
	progress.money += reward_money
	progress.reputation += reward_rep
	progress.save_to_disk()
	hud.update_progress(progress.money, progress.reputation)
	hud.update_race_idle()
	hud.show_banner("¡%dº LUGAR! %.1fs  |  +$%d  +%d REP" % [place, elapsed_time, reward_money, reward_rep], 3.8)


func _update_world_streaming() -> void:
	var car_pos := player_car.global_position
	var closest_zone_name := "Mundo Abierto"
	var closest_dist := INF

	for zone in _zones:
		var dist := car_pos.distance_to(zone["center"])
		if dist < closest_dist:
			closest_dist = dist
			closest_zone_name = zone["name"]

		if dist <= stream_radius and zone["instance"] == null:
			var packed := load(zone["scene_path"]) as PackedScene
			if packed:
				var inst := packed.instantiate()
				zones_container.add_child(inst)
				zone["instance"] = inst
				_setup_zone_races(inst)
		elif dist > stream_radius + 45.0 and zone["instance"] != null:
			zone["instance"].queue_free()
			zone["instance"] = null

	hud.set_zone_name(closest_zone_name)


func _setup_zone_races(zone_node: Node) -> void:
	var speed_trap := zone_node.get_node_or_null("SpeedTrap") as SpeedTrap
	if speed_trap and not speed_trap.speed_recorded.is_connected(_on_speed_trap_recorded):
		speed_trap.speed_recorded.connect(_on_speed_trap_recorded)

	var circuit := zone_node.get_node_or_null("RaceCircuit")
	if not circuit:
		return
	var cps: Array[RaceCheckpoint] = []
	for child in circuit.get_children():
		if child is RaceCheckpoint:
			cps.append(child)
	if cps.size() > 1:
		race_manager.setup_checkpoints(cps)


func _on_speed_trap_recorded(speed_kmh: float, is_record: bool, reward_money: int) -> void:
	progress.money += reward_money
	progress.reputation += 40
	progress.save_to_disk()
	hud.update_progress(progress.money, progress.reputation)
	var tag := "¡NUEVO RÉCORD!" if is_record else "RADAR"
	hud.show_banner("%s %d km/h  |  +$%d" % [tag, int(round(speed_kmh)), reward_money], 2.8)
