class_name RacingHUD
extends CanvasLayer

@onready var speed_label: Label = $MarginContainer/BottomRight/VBox/SpeedLabel
@onready var nitro_bar: ProgressBar = $MarginContainer/BottomRight/VBox/NitroBar
@onready var zone_label: Label = $MarginContainer/TopLeft/ZoneLabel


func update_telemetry(speed_kmh: float, nitro_ratio: float) -> void:
	speed_label.text = "%d km/h" % int(round(speed_kmh))
	nitro_bar.value = nitro_ratio * 100.0


func set_zone_name(zone_name: String) -> void:
	zone_label.text = "Zona: %s" % zone_name
