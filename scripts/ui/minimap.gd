class_name MinimapUI
extends Control

## Minimapa 2D ligero dibujado con _draw() para no consumir memoria de cámara extra.

var _player_pos: Vector2 = Vector2.ZERO
var _player_yaw: float = 0.0

const WORLD_SCALE := 0.22 # Escala mundo -> píxeles del minimapa

const DISTRICTS := [
	{"rect": Rect2(-110, -110, 220, 220), "color": Color(0.18, 0.35, 0.55, 0.65)}, # Centro
	{"rect": Rect2(-18, 110, 36, 300), "color": Color(0.32, 0.22, 0.48, 0.65)},   # Autopista
	{"rect": Rect2(-330, -110, 220, 220), "color": Color(0.45, 0.25, 0.2, 0.65)}, # Puerto
	{"rect": Rect2(110, -110, 220, 220), "color": Color(0.42, 0.35, 0.16, 0.65)}  # Montaña
]

const POIS := [
	{"pos": Vector2(0, 22), "color": Color(0.1, 0.95, 1.0, 1.0)},   # Inicio Circuito Neón
	{"pos": Vector2(0, 320), "color": Color(1.0, 0.2, 0.75, 1.0)}   # Radar Velocidad
]


func update_player(world_pos: Vector3, yaw: float) -> void:
	_player_pos = Vector2(world_pos.x, world_pos.z)
	_player_yaw = yaw
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.06, 0.1, 0.82), true)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.25, 0.8, 1.0, 0.5), false, 2.0)

	# Dibujar distritos centrados en el jugador
	for d in DISTRICTS:
		var r: Rect2 = d["rect"]
		var local_pos := (r.position - _player_pos) * WORLD_SCALE + center
		var local_size := r.size * WORLD_SCALE
		var clipped := Rect2(local_pos, local_size).intersection(Rect2(Vector2(2, 2), size - Vector2(4, 4)))
		if clipped.has_area():
			draw_rect(clipped, d["color"], true)

	# Dibujar puntos de interés (Circuito y Radar)
	for poi in POIS:
		var p: Vector2 = (poi["pos"] - _player_pos) * WORLD_SCALE + center
		if Rect2(Vector2(6, 6), size - Vector2(12, 12)).has_point(p):
			draw_circle(p, 4.5, poi["color"])

	# Flecha del jugador en el centro
	var dir := Vector2(sin(_player_yaw), cos(_player_yaw))
	var right := Vector2(dir.y, -dir.x)
	var tip := center + dir * 9.0
	var left_pt := center - dir * 6.0 - right * 5.5
	var right_pt := center - dir * 6.0 + right * 5.5
	draw_colored_polygon(PackedVector2Array([tip, left_pt, right_pt]), Color(1, 1, 1, 1))
