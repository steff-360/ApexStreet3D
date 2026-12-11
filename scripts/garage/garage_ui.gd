class_name GarageUI
extends CanvasLayer

signal garage_closed
signal progress_changed(money: int, rep: int)

var _car: CarController
var _tuning: CarTuningData
var _progress: PlayerProgress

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

const ENGINE_PRICES := {1: 0, 2: 350, 3: 750}
const NITRO_PRICES := {1: 0, 2: 300, 3: 650}
const GT_WING_PRICE := 250
const DRIFT_TIRES_PRICE := 200

@onready var balance_label: Label = $Panel/Margin/VBox/BalanceLabel
@onready var status_label: Label = $Panel/Margin/VBox/StatusLabel
@onready var buy_button: Button = $Panel/Margin/VBox/BuyButton
@onready var paint_option: OptionButton = $Panel/Margin/VBox/PaintOption
@onready var rim_option: OptionButton = $Panel/Margin/VBox/RimOption
@onready var spoiler_option: OptionButton = $Panel/Margin/VBox/SpoilerOption
@onready var engine_option: OptionButton = $Panel/Margin/VBox/EngineOption
@onready var nitro_option: OptionButton = $Panel/Margin/VBox/NitroOption
@onready var tires_check: CheckButton = $Panel/Margin/VBox/DriftTiresCheck

var _pending_cost: int = 0
var _pending_unlock_type: String = ""
var _pending_unlock_value: int = 0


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
	spoiler_option.add_item("Sin alerón (Gratis)")
	spoiler_option.add_item("Lip Deportivo (Gratis)")
	spoiler_option.add_item("GT Wing ($250)")

	engine_option.clear()
	engine_option.add_item("Motor Nv. 1 (Base)")
	engine_option.add_item("Motor Nv. 2 ($350)")
	engine_option.add_item("Motor Nv. 3 ($750)")

	nitro_option.clear()
	nitro_option.add_item("Nitro Nv. 1 (Base)")
	nitro_option.add_item("Nitro Nv. 2 ($300)")
	nitro_option.add_item("Nitro Nv. 3 ($650)")


func open_for_car(car: CarController, progress: PlayerProgress) -> void:
	_car = car
	_tuning = car.tuning
	_progress = progress
	spoiler_option.selected = _tuning.spoiler_style
	engine_option.selected = _tuning.engine_level - 1
	nitro_option.selected = _tuning.nitro_level - 1
	tires_check.button_pressed = _tuning.drift_tires
	_refresh_shop_state()
	visible = true


func _refresh_shop_state() -> void:
	if not _progress:
		return
	balance_label.text = "Saldo: $%d  |  %d REP" % [_progress.money, _progress.reputation]
	_pending_cost = 0
	_pending_unlock_type = ""

	var wanted_spoiler := spoiler_option.selected
	var wanted_engine := engine_option.selected + 1
	var wanted_nitro := nitro_option.selected + 1
	var wanted_drift := tires_check.button_pressed

	if wanted_spoiler == 2 and not _progress.unlocked_gt_wing:
		_pending_cost = GT_WING_PRICE
		_pending_unlock_type = "gt_wing"
		status_label.text = "GT Wing bloqueado. Cuesta $%d" % GT_WING_PRICE
	elif wanted_engine > _progress.unlocked_engine_level:
		_pending_cost = ENGINE_PRICES[wanted_engine]
		_pending_unlock_type = "engine"
		_pending_unlock_value = wanted_engine
		status_label.text = "Motor Nv.%d bloqueado. Cuesta $%d" % [wanted_engine, _pending_cost]
	elif wanted_nitro > _progress.unlocked_nitro_level:
		_pending_cost = NITRO_PRICES[wanted_nitro]
		_pending_unlock_type = "nitro"
		_pending_unlock_value = wanted_nitro
		status_label.text = "Nitro Nv.%d bloqueado. Cuesta $%d" % [wanted_nitro, _pending_cost]
	elif wanted_drift and not _progress.unlocked_drift_tires:
		_pending_cost = DRIFT_TIRES_PRICE
		_pending_unlock_type = "drift_tires"
		status_label.text = "Llantas Drift bloqueadas. Cuestan $%d" % DRIFT_TIRES_PRICE
	else:
		status_label.text = "Pieza desbloqueada y lista."

	buy_button.visible = (_pending_cost > 0)
	buy_button.text = "Comprar Mejora ($%d)" % _pending_cost
	buy_button.disabled = (_progress.money < _pending_cost)


func _apply_preview() -> void:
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
	_refresh_shop_state()


func _on_buy_button_pressed() -> void:
	if not _progress or _pending_cost <= 0 or _progress.money < _pending_cost:
		return
	_progress.money -= _pending_cost
	match _pending_unlock_type:
		"gt_wing":
			_progress.unlocked_gt_wing = true
		"engine":
			_progress.unlocked_engine_level = maxi(_progress.unlocked_engine_level, _pending_unlock_value)
		"nitro":
			_progress.unlocked_nitro_level = maxi(_progress.unlocked_nitro_level, _pending_unlock_value)
		"drift_tires":
			_progress.unlocked_drift_tires = true
	_progress.save_to_disk()
	progress_changed.emit(_progress.money, _progress.reputation)
	_refresh_shop_state()


func _enforce_unlocked_limits() -> void:
	if not _tuning or not _progress:
		return
	if _tuning.spoiler_style == 2 and not _progress.unlocked_gt_wing:
		_tuning.spoiler_style = 1
	if _tuning.engine_level > _progress.unlocked_engine_level:
		_tuning.engine_level = _progress.unlocked_engine_level
	if _tuning.nitro_level > _progress.unlocked_nitro_level:
		_tuning.nitro_level = _progress.unlocked_nitro_level
	if _tuning.drift_tires and not _progress.unlocked_drift_tires:
		_tuning.drift_tires = false
	_car.apply_tuning(_tuning)


func _on_paint_selected(_index: int) -> void:
	_apply_preview()


func _on_rim_selected(_index: int) -> void:
	_apply_preview()


func _on_spoiler_selected(_index: int) -> void:
	_apply_preview()


func _on_engine_selected(_index: int) -> void:
	_apply_preview()


func _on_nitro_selected(_index: int) -> void:
	_apply_preview()


func _on_drift_tires_toggled(_pressed: bool) -> void:
	_apply_preview()


func _on_save_and_close_pressed() -> void:
	_enforce_unlocked_limits()
	if _tuning:
		_tuning.save_to_disk()
	visible = false
	garage_closed.emit()
