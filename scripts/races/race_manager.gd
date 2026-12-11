class_name RaceManager
extends Node

## Administra carreras por checkpoints, rivales IA, vueltas, cronómetro y recompensas.

signal race_started(total_laps: int)
signal race_updated(current_lap: int, total_laps: int, elapsed_time: float, next_cp: int, total_cp: int)
signal race_finished(elapsed_time: float, place: int, reward_money: int, reward_rep: int)

@export var total_laps: int = 2
@export var reward_money: int = 600
@export var reward_rep: int = 150

const AI_RACER_SCENE := preload("res://scenes/cars/ai_racer.tscn")

var is_racing: bool = false
var current_lap: int = 1
var current_cp_index: int = 0
var elapsed_time: float = 0.0
var _checkpoints: Array[RaceCheckpoint] = []
var _ai_racers: Array[AIRacer] = []


func setup_checkpoints(checkpoints: Array[RaceCheckpoint]) -> void:
	_checkpoints = checkpoints
	for i in range(_checkpoints.size()):
		var cp := _checkpoints[i]
		cp.checkpoint_index = i
		if not cp.checkpoint_entered.is_connected(_on_checkpoint_entered):
			cp.checkpoint_entered.connect(_on_checkpoint_entered)
		cp.set_active(i == 0)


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
	_spawn_ai_rivals()
	race_started.emit(total_laps)


func _spawn_ai_rivals() -> void:
	_clear_ai_rivals()
	if _checkpoints.size() < 2:
		return

	var route: Array[Vector3] = []
	for cp in _checkpoints:
		route.append(cp.global_position)

	var start_pos := _checkpoints[0].global_position
	var rival_configs := [
		{"color": Color(0.1, 0.55, 0.98, 1), "spawn_offset": Vector3(-3.5, 0.8, 3.0), "lane": Vector3(-2.5, 0, 0), "power": 255.0},
		{"color": Color(0.95, 0.72, 0.1, 1), "spawn_offset": Vector3(3.5, 0.8, 3.0), "lane": Vector3(2.5, 0, 0), "power": 240.0}
	]

	for cfg in rival_configs:
		var ai := AI_RACER_SCENE.instantiate() as AIRacer
		get_parent().add_child(ai)
		ai.global_position = start_pos + cfg["spawn_offset"]
		ai.look_at(_checkpoints[1].global_position, Vector3.UP, true)
		ai.engine_power = cfg["power"]
		ai.setup(route, total_laps, cfg["color"], cfg["lane"])
		_ai_racers.append(ai)


func _clear_ai_rivals() -> void:
	for ai in _ai_racers:
		if is_instance_valid(ai):
			ai.queue_free()
	_ai_racers.clear()


func _finish_race() -> void:
	is_racing = false
	var place := 1
	for ai in _ai_racers:
		if is_instance_valid(ai) and ai.finished:
			place += 1

	_clear_ai_rivals()
	for i in range(_checkpoints.size()):
		_checkpoints[i].set_active(i == 0)

	var final_money := reward_money if place == 1 else (350 if place == 2 else 200)
	var final_rep := reward_rep if place == 1 else 80
	race_finished.emit(elapsed_time, place, final_money, final_rep)
