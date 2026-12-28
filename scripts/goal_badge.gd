class_name GoalBadge
extends Node2D

const RADIUS := 16.0
const RING_WIDTH := 3.0

var number: int = 1
var color: Color = Color(0.25, 0.65, 0.95)
var target: Node2D
var offset := Vector2.ZERO

func _ready() -> void:
	z_index = 25
	_follow_target()

func _process(_delta: float) -> void:
	_follow_target()

func _follow_target() -> void:
	if not is_instance_valid(target):
		return
	var pos := target.global_position + offset
	if offset == Vector2.ZERO:
		var sprite := target.get_node_or_null("Sprite2D") as Sprite2D
		if sprite != null:
			pos = sprite.global_position
	var screen := get_viewport_rect().size
	var margin := Vector2(RADIUS + 8.0, RADIUS + 8.0)
	global_position = pos.clamp(margin, screen - margin)

func _draw() -> void:
	draw_circle(Vector2(0, 2.5), RADIUS + 1.0, Color(0.0, 0.0, 0.0, 0.35))
	draw_arc(Vector2.ZERO, RADIUS, 0.0, TAU, 36, color, RING_WIDTH, true)
	var bg_color := Color(0.11, 0.16, 0.13, 0.92)
	draw_circle(Vector2.ZERO, RADIUS - RING_WIDTH * 0.5, bg_color)
	var inner_tint := Color(color.r, color.g, color.b, 0.22)
	draw_circle(Vector2.ZERO, RADIUS - RING_WIDTH * 0.5, inner_tint)
	var font := ThemeDB.fallback_font
	var font_size := 18
	var text := str(number)
	var baseline_y := (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
	var text_color := Color(1.0, 0.97, 0.90) # Törtfehér / krém
	draw_string(font, Vector2(-RADIUS, baseline_y), text, HORIZONTAL_ALIGNMENT_CENTER, RADIUS * 2.0, font_size, text_color)
	if is_instance_valid(target) and target.has_meta("electric"):
		PowerIcon.paint(self, Vector2(RADIUS * 2.1, 0), RADIUS * 0.85, target.get_meta("electric"))
