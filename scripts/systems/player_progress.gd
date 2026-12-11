class_name PlayerProgress
extends Resource

## Guarda el dinero ($), reputación (REP) y piezas desbloqueadas del jugador.

@export var money: int = 500
@export var reputation: int = 0
@export var unlocked_engine_level: int = 1
@export var unlocked_nitro_level: int = 1
@export var unlocked_gt_wing: bool = false
@export var unlocked_drift_tires: bool = false

const SAVE_PATH := "user://player_progress.tres"


func save_to_disk() -> void:
	ResourceSaver.save(self, SAVE_PATH)


static func load_or_create() -> PlayerProgress:
	if ResourceLoader.exists(SAVE_PATH):
		var loaded := ResourceLoader.load(SAVE_PATH)
		if loaded is PlayerProgress:
			return loaded
	return PlayerProgress.new()
