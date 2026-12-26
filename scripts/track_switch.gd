class_name TrackSwitch
extends Area2D

signal switched(is_branching: bool)

@export var is_branching: bool = false
@export var straight_path: Path2D
@export var branch_path: Path2D

const MAIN_THEME := preload("res://ui/main_theme.tres")
var _active_bubble: PanelContainer = null

func _ready() -> void:
	add_to_group("switches")
	update_visuals()

func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var local_pos: Vector2 = $Sprite2D.get_local_mouse_position()
		if $Sprite2D.get_rect().has_point(local_pos):
			toggle_switch()
			get_viewport().set_input_as_handled()

func toggle_switch() -> void:
	is_branching = not is_branching
	switched.emit(is_branching)
	update_visuals()
	show_floating_message("Váltó állapota: kitérő" if is_branching else "Váltó állapota: egyenes")
	
	
func update_visuals() -> void:
	$Sprite2D.flip_h = not is_branching
	$Sprite2D.modulate = Color.WHITE

func get_junction_position() -> Vector2:
	return branch_path.to_global(branch_path.curve.get_point_position(0))

func get_active_path() -> Path2D:
	return branch_path if is_branching else straight_path
	
func show_floating_message(text: String) -> void:
	if is_instance_valid(_active_bubble):
		_active_bubble.queue_free()

	var panel := PanelContainer.new()
	panel.theme = MAIN_THEME
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.z_index = 20

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	panel.add_child(margin)

	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 20)
	margin.add_child(label)


	panel.top_level = true 
	add_child(panel)
	panel.global_position = global_position + Vector2(10, -90)
	_active_bubble = panel

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(panel, "position:y", panel.position.y - 25.0, 2.0)
	tween.tween_property(panel, "modulate:a", 0.0, 0.5).set_delay(1.5)
	tween.chain().tween_callback(panel.queue_free)
