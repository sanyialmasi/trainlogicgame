class_name PowerIcon
extends Control

var electric: bool = true

func _init(is_electric: bool = true) -> void:
	electric = is_electric
	custom_minimum_size = Vector2(34, 34)

func _draw() -> void:
	paint(self, size / 2.0, 14.0, electric)

static func paint(canvas: CanvasItem, center: Vector2, radius: float, is_electric: bool) -> void:
	canvas.draw_circle(center, radius + 2.5, Color(0.08, 0.08, 0.10))
	canvas.draw_circle(center, radius, Color(1.0, 0.83, 0.15) if is_electric else Color(0.82, 0.82, 0.84))
	var bolt := PackedVector2Array()
	for p in [Vector2(0.18, -0.82), Vector2(-0.46, 0.12), Vector2(-0.04, 0.12), Vector2(-0.22, 0.82), Vector2(0.48, -0.16), Vector2(0.04, -0.16)]:
		bolt.append(center + p * radius)
	canvas.draw_colored_polygon(bolt, Color(0.12, 0.10, 0.05))
	if not is_electric:
		var diagonal := Vector2(0.72, 0.72) * radius
		canvas.draw_line(center - diagonal, center + diagonal, Color(0.90, 0.12, 0.10), radius * 0.26, true)
