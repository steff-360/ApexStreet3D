class_name CarTuningData
extends Resource

## Datos de personalización visual y mecánica de un vehículo.
## Se guarda como recurso (.tres) para persistir la configuración del jugador.

@export var paint_color: Color = Color(0.88, 0.14, 0.18, 1.0)
@export var rim_color: Color = Color(0.82, 0.84, 0.88, 1.0)
@export_range(0, 2) var spoiler_style: int = 1 # 0: Ninguno, 1: Lip Deportivo, 2: GT Wing
@export_range(1, 3) var engine_level: int = 1
@export_range(1, 3) var nitro_level: int = 1
@export var drift_tires: bool = false

const SAVE_PATH := "user://car_tuning.tres"


func save_to_disk() -> void:
	ResourceSaver.save(self, SAVE_PATH)


static func load_or_create() -> CarTuningData:
	if ResourceLoader.exists(SAVE_PATH):
		var loaded := ResourceLoader.load(SAVE_PATH)
		if loaded is CarTuningData:
			return loaded
	return CarTuningData.new()
