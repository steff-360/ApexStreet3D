class_name WorldManager
extends Node3D

## Administra el mundo abierto por zonas (World Streaming), el HUD y el Taller.
## Cargar y descargar zonas por distancia permite crear un mapa gigante sin saturar 8 GB de RAM.

@export var stream_radius: float = 260.0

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
	}
]

@onready var player_car: CarController = $CarBase
@onready var zones_container: Node3D = $Zones
@onready var hud: RacingHUD = $HUD
@onready var garage_ui: GarageUI = $GarageUI


func _ready() -> void:
	player_car.telemetry_updated.connect(hud.update_telemetry)
	garage_ui.garage_closed.connect(_on_garage_closed)
	_update_world_streaming()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("toggle_garage"):
		_toggle_garage()

	_update_world_streaming()


func _toggle_garage() -> void:
	if player_car.is_in_garage:
		garage_ui._on_save_and_close_pressed()
	else:
		player_car.is_in_garage = true
		garage_ui.open_for_car(player_car)


func _on_garage_closed() -> void:
	player_car.is_in_garage = false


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
		elif dist > stream_radius + 45.0 and zone["instance"] != null:
			zone["instance"].queue_free()
			zone["instance"] = null

	hud.set_zone_name(closest_zone_name)
