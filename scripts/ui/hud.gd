class_name RacingHUD
extends CanvasLayer

@onready var speed_label: Label = $MarginContainer/BottomRight/VBox/SpeedLabel
@onready var nitro_bar: ProgressBar = $MarginContainer/BottomRight/VBox/NitroBar
@onready var zone_label: Label = $MarginContainer/TopLeft/ZoneLabel
@onready var money_label: Label = $MarginContainer/TopRight/MoneyLabel
@onready var race_label: Label = $MarginContainer/TopRight/RaceLabel
@onready var drift_label: Label = $MarginContainer/CenterTop/DriftLabel
@onready var minimap: MinimapUI = $MarginContainer/BottomLeft/Minimap

var _banner_timer: float = 0.0


func _process(delta: float) -> void:
	if _banner_timer > 0.0:
		_banner_timer -= delta
		if _banner_timer <= 0.0:
			drift_label.visible = false


func update_telemetry(speed_kmh: float, nitro_ratio: float) -> void:
	speed_label.text = "%d km/h" % int(round(speed_kmh))
	nitro_bar.value = nitro_ratio * 100.0


func set_zone_name(zone_name: String) -> void:
	zone_label.text = "Zona: %s" % zone_name


func update_progress(money: int, rep: int) -> void:
	money_label.text = "$%d  |  %d REP" % [money, rep]


func update_drift(points: int, is_drifting: bool) -> void:
	if is_drifting and points > 5:
		_banner_timer = 0.0
		drift_label.visible = true
		drift_label.text = "DRIFT: +%d pts" % points
	elif not is_drifting and _banner_timer <= 0.0:
		drift_label.visible = false


func show_banner(text: String, duration: float = 2.6) -> void:
	drift_label.text = text
	drift_label.visible = true
	_banner_timer = duration


func update_race_idle() -> void:
	race_label.text = "Circuito Neón: Cruza el arco cian para iniciar"


func update_race_active(lap: int, total_laps: int, elapsed: float, cp: int, total_cp: int) -> void:
	var mins := int(elapsed) / 60
	var secs := fmod(elapsed, 60.0)
	race_label.text = "Vuelta %d/%d  |  %02d:%04.1f  |  CP %d/%d" % [lap, total_laps, mins, secs, cp, total_cp]


func update_minimap(world_pos: Vector3, yaw: float) -> void:
	if minimap:
		minimap.update_player(world_pos, yaw)
