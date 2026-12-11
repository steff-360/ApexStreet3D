class_name RaceManager
extends Node

## Administra carreras por checkpoints, vueltas, cronómetro y recompensas.

signal race_started(total_laps: int)
signal race_updated(current_lap: int, total_laps: int, elapsed_time: float, next_cp: int, total_cp: int)
signal race_finished(elapsed_time: float, reward_money: int, reward_rep: int)

@export var total_laps: int = 2
@export var reward_money: int = 600
@export var reward_rep: int = 150

var is_racing: bool = false
var current_lap: int = 1
var current_cp_index: int = 0
var elapsed_time: float = 0.0
var _checkpoints: Array[RaceCheckpoint] = []


func setup_checkpoints(checkpoints: Array[RaceCheckpoint]) -> void:
	_checkpoints = checkpoints
	for i in range(_checkpoints.size()):
		var cp := _checkpoints[i]
		cp.checkpoint_index = i
		if not cp.checkpoint_entered.is_connected(_on_checkpoint_entered):
			cp.checkpoint_entered.connect(_on_checkpoint_entered)
		cp.set_active(i == 0) # Solo el arco de inicio está activo al explorar


func _process(delta: float) -> void:
	if is_racing:
		elapsed_time += delta
		race_updated.emit(current_lap, total_laps, elapsed_time, current_cp_index, _checkpoints.size())


func _on_checkpoint_entered(index: int, _body: Node3D) -> void:
	if not is_racing:
		if index == 0 and _checkpoints.size() > 1:
			_start_race()
		return

	if index != current_cp_index:
		return

	_checkpoints[current_cp_index].set_active(false)
	current_cp_index += 1

	if current_cp_index >= _checkpoints.size():
		current_cp_index = 0
		if current_lap >= total_laps:
			_finish_race()
			return
		current_lap += 1

	_checkpoints[current_cp_index].set_active(true)


func _start_race() -> void:
	is_racing = true
	current_lap = 1
	current_cp_index = 1
	elapsed_time = 0.0
	_checkpoints[0].set_active(false)
	_checkpoints[1].set_active(true)
	race_started.emit(total_laps)


func _finish_race() -> void:
	is_racing = false
	for i in range(_checkpoints.size()):
		_checkpoints[i].set_active(i == 0)
	race_finished.emit(elapsed_time, reward_money, reward_rep)
