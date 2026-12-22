class_name IncomingTrainIndicator
extends Node2D

@export var warning_duration: float = 3.0 
@export var indicator_text: String = "🚂 ▶"
@export var arrow_color: Color = Color(1.0, 0.85, 0.2)

@onready var panel: PanelContainer = $PanelContainer
@onready var label: Label = $PanelContainer/MarginContainer/Label

var _pulse_tween: Tween = null

func _ready() -> void:
	label.text = indicator_text
	label.modulate = arrow_color
	visible = false

func start_warning(duration: float = warning_duration) -> void:
	visible = true
	if is_instance_valid(_pulse_tween):
		_pulse_tween.kill()

	_pulse_tween = create_tween().set_loops()
	_pulse_tween.tween_property(panel, "modulate:a", 0.35, 0.4)
	_pulse_tween.tween_property(panel, "modulate:a", 1.0, 0.4)

	await get_tree().create_timer(duration).timeout
	stop_warning()

func stop_warning() -> void:
	if is_instance_valid(_pulse_tween):
		_pulse_tween.kill()
	panel.modulate.a = 1.0
	visible = false
