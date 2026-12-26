class_name Scenery
extends Node2D

const HORIZON := 235.0

func _ready() -> void:
	z_index = -9  

func _draw() -> void:
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(1920, 0), Vector2(1920, HORIZON), Vector2(0, HORIZON)]),
		PackedColorArray([Color(0.52, 0.78, 0.95), Color(0.52, 0.78, 0.95), Color(0.85, 0.94, 0.98), Color(0.85, 0.94, 0.98)]))
	for cloud in [Vector2(330, 90), Vector2(700, 75), Vector2(1300, 130)]:
		for part in [Vector3(-45, 8, 28), Vector3(0, -6, 42), Vector3(48, 8, 30)]:
			draw_circle(cloud + Vector2(part.x, part.y), part.z, Color(1, 1, 1, 0.9))
	_draw_hill(48.0, 0.0047, 0.6, Color(0.55, 0.71, 0.60))
	_draw_hill(30.0, 0.0071, 2.4, Color(0.44, 0.66, 0.36))

	var far := Color(0.75, 0.9, 0.45, 0.45)
	var near := Color(0.75, 0.9, 0.45, 0.0)
	draw_polygon(
		PackedVector2Array([Vector2(0, HORIZON), Vector2(1920, HORIZON), Vector2(1920, 1080), Vector2(0, 1080)]),
		PackedColorArray([far, far, near, near]))

	var random := RandomNumberGenerator.new()
	random.seed = 7  
	for i in 220:
		var p := Vector2(random.randf_range(0, 1920), random.randf_range(HORIZON + 25.0, 1060))
		var size := remap(p.y, HORIZON, 1080.0, 0.6, 1.4) 
		var green := Color(0.22, 0.45, 0.20, 0.7)
		for x in [-6.0, 0.0, 6.0]:
			draw_line(p, p + Vector2(x, -10) * size, green, 2.0 * size)
		if i % 7 == 0:
			draw_circle(p + Vector2(0, -10) * size, 4.0 * size, Color(1.0, 0.97, 0.75))
			draw_circle(p + Vector2(0, -10) * size, 1.8 * size, Color(1.0, 0.7, 0.1))

func _draw_hill(height: float, frequency: float, phase: float, color: Color) -> void:
	var points := PackedVector2Array()
	for x in range(0, 1921, 40):
		points.append(Vector2(x, HORIZON - height + sin(x * frequency + phase) * height * 0.7))
	points.append(Vector2(1920, HORIZON + 12.0))
	points.append(Vector2(0, HORIZON + 12.0))
	draw_colored_polygon(points, color)
