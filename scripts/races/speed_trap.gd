class_name SpeedTrap
extends Area3D

signal speed_recorded(speed_kmh: float, is_record: bool, reward_money: int)

@export var min_speed_kmh: float = 75.0
var best_speed_kmh: float = 0.0
var _cooldown: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta


func _on_body_entered(body: Node3D) -> void:
	if _cooldown > 0.0:
		return
	if body is CarController:
		var speed_kmh := body.linear_velocity.length() * 3.6
		if speed_kmh >= min_speed_kmh:
			_cooldown = 8.0
			var is_record := speed_kmh > best_speed_kmh
			if is_record:
				best_speed_kmh = speed_kmh
			var reward := int(speed_kmh * 1.2) + (80 if is_record else 0)
			speed_recorded.emit(speed_kmh, is_record, reward)
