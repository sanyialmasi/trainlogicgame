class_name ClickHint
extends Node2D

const OUTLINE_WIDTH := 3.5
const OUTLINE_CODE := """
shader_type canvas_item;
uniform float width = 12.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float outline = 0.0;
	for (int i = 0; i < 16; i++) {
		float angle = float(i) * TAU / 16.0;
		vec2 step_uv = vec2(cos(angle), sin(angle)) * width * TEXTURE_PIXEL_SIZE;
		outline = max(outline, texture(TEXTURE, UV + step_uv).a);
		outline = max(outline, texture(TEXTURE, UV + step_uv * 0.5).a);
	}
	float pulse = 0.55 + 0.45 * sin(TIME * 3.5);
	vec3 glow_color = vec3(1.0, 0.82, 0.25);
	COLOR = mix(vec4(glow_color, outline * pulse), tex, tex.a);
}
"""

var _sprite: Sprite2D
var _anchor: Vector2
var _time: float = 0.0

static func attach(target: Area2D, parent: Node) -> ClickHint:
	var hint := ClickHint.new()
	hint._sprite = target.get_node("Sprite2D")
	parent.add_child(hint)
	return hint

func _ready() -> void:
	z_index = 30
	var shader := Shader.new()
	shader.code = OUTLINE_CODE
	var outline := ShaderMaterial.new()
	outline.shader = shader
	outline.set_shader_parameter("width", OUTLINE_WIDTH / absf(_sprite.global_scale.x))
	_sprite.material = outline

	var used := Rect2(_sprite.texture.get_image().get_used_rect())
	var size := _sprite.texture.get_size()
	var top := Vector2(used.get_center().x - size.x / 2.0, used.position.y - size.y / 2.0)
	if _sprite.flip_h:
		top.x = -top.x
	_anchor = _sprite.to_global(top)
	global_position = _anchor

func _process(delta: float) -> void:
	_time += delta
	global_position = _anchor + Vector2(0, -14.0 - absf(sin(_time * 2.8)) * 6.0)

func _draw() -> void:
	var bg_color := Color(0.11, 0.16, 0.13, 0.92)     
	var border_color := Color(0.95, 0.78, 0.25, 0.95) 
	var shadow_color := Color(0.0, 0.0, 0.0, 0.35)
	var text_color := Color(1.0, 0.95, 0.80)         

	var box_w := 148.0
	var box_h := 44.0
	var box_rect := Rect2(-box_w / 2.0, -62.0, box_w, box_h)

	var shadow_style := StyleBoxFlat.new()
	shadow_style.bg_color = shadow_color
	shadow_style.set_corner_radius_all(12)
	draw_style_box(shadow_style, Rect2(box_rect.position + Vector2(0, 4), box_rect.size))

	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	draw_style_box(style, box_rect)

	var arrow := PackedVector2Array([
		Vector2(-10, -19),
		Vector2(10, -19),
		Vector2(0, -6)
	])
	draw_colored_polygon(arrow, bg_color)
	draw_polyline(PackedVector2Array([
		Vector2(-10, -18),
		Vector2(0, -6),
		Vector2(10, -18)
	]), border_color, 2.0, true)

	var font := ThemeDB.fallback_font
	var font_size := 22
	var text := "Kattints!"
	var baseline_y := box_rect.position.y + (box_h + font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
	draw_string(font, Vector2(box_rect.position.x, baseline_y), text, HORIZONTAL_ALIGNMENT_CENTER, box_w, font_size, text_color)

func remove() -> void:
	_sprite.material = null
	queue_free()
