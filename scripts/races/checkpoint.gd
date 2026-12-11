class_name RaceCheckpoint
extends Area3D

signal checkpoint_entered(checkpoint_index: int, body: Node3D)

@export var checkpoint_index: int = 0
@onready var visual_ring: Node3D = $VisualRing


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func set_active(active: bool) -> void:
	visible = active
	monitoring = active


func _on_body_entered(body: Node3D) -> void:
	if body is CarController:
		checkpoint_entered.emit(checkpoint_index, body)
