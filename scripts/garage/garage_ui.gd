class_name GarageUI
extends CanvasLayer

signal garage_closed

var _car: CarController
var _tuning: CarTuningData

const PAINT_PRESETS := {
	"Rojo Racing": Color(0.88, 0.14, 0.18, 1.0),
	"Azul Neón": Color(0.1, 0.48, 0.95, 1.0),
	"Negro Mate": Color(0.1, 0.1, 0.12, 1.0),
	"Blanco Perla": Color(0.92, 0.93, 0.95, 1.0),
	"Amarillo GT": Color(0.95, 0.75, 0.1, 1.0),
	"Morado Midnight": Color(0.45, 0.14, 0.72, 1.0)
}

const RIM_PRESETS := {
	"Plata": Color(0.82, 0.84, 0.88, 1.0),
	"Dorado": Color(0.85, 0.68, 0.22, 1.0),
	"Negro": Color(0.12, 0.12, 0.13, 1.0),
	"Bronce": Color(0.55, 0.36, 0.2, 1.0)
}

@onready var paint_option: OptionButton = $Panel/Margin/VBox/PaintOption
@onready var rim_option: OptionButton = $Panel/Margin/VBox/RimOption
@onready var spoiler_option: OptionButton = $Panel/Margin/VBox/SpoilerOption
@onready var engine_option: OptionButton = $Panel/Margin/VBox/EngineOption
@onready var nitro_option: OptionButton = $Panel/Margin/VBox/NitroOption
@onready var tires_check: CheckButton = $Panel/Margin/VBox/DriftTiresCheck


func _ready() -> void:
	visible = false
	_populate_options()


func _populate_options() -> void:
	paint_option.clear()
	for name in PAINT_PRESETS.keys():
		paint_option.add_item(name)

	rim_option.clear()
	for name in RIM_PRESETS.keys():
		rim_option.add_item(name)

	spoiler_option.clear()
	spoiler_option.add_item("Sin alerón")
	spoiler_option.add_item("Lip Deportivo")
	spoiler_option.add_item("GT Wing")

	engine_option.clear()
	engine_option.add_item("Motor Nv. 1 (Calle)")
	engine_option.add_item("Motor Nv. 2 (Sport)")
	engine_option.add_item("Motor Nv. 3 (Pro)")

	nitro_option.clear()
	nitro_option.add_item("Nitro Nv. 1")
	nitro_option.add_item("Nitro Nv. 2")
	nitro_option.add_item("Nitro Nv. 3")


func open_for_car(car: CarController) -> void:
	_car = car
	_tuning = car.tuning
	spoiler_option.selected = _tuning.spoiler_style
	engine_option.selected = _tuning.engine_level - 1
	nitro_option.selected = _tuning.nitro_level - 1
	tires_check.button_pressed = _tuning.drift_tires
	visible = true


func _apply_changes() -> void:
	if not _car or not _tuning:
		return
	var paint_key := paint_option.get_item_text(paint_option.selected)
	var rim_key := rim_option.get_item_text(rim_option.selected)
	_tuning.paint_color = PAINT_PRESETS[paint_key]
	_tuning.rim_color = RIM_PRESETS[rim_key]
	_tuning.spoiler_style = spoiler_option.selected
	_tuning.engine_level = engine_option.selected + 1
	_tuning.nitro_level = nitro_option.selected + 1
	_tuning.drift_tires = tires_check.button_pressed
	_car.apply_tuning(_tuning)


func _on_paint_selected(_index: int) -> void:
	_apply_changes()


func _on_rim_selected(_index: int) -> void:
	_apply_changes()


func _on_spoiler_selected(_index: int) -> void:
	_apply_changes()


func _on_engine_selected(_index: int) -> void:
	_apply_changes()


func _on_nitro_selected(_index: int) -> void:
	_apply_changes()


func _on_drift_tires_toggled(_pressed: bool) -> void:
	_apply_changes()


func _on_save_and_close_pressed() -> void:
	if _tuning:
		_tuning.save_to_disk()
	visible = false
	garage_closed.emit()
