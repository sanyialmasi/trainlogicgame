extends CanvasLayer

@export var level_number_text: String = "1. Pálya"
@export var start_popup_title: String = "1. Pálya: Gyakorló"
@export_multiline var start_popup_description: String = "1. Pálya leírása"
@export_multiline var bullet_tasks: String = "• Zárd le a sorompót\n• Állítsd a váltót egyenesbe\n• Engedd be a vonatot az 1-es peronra"
@export_file("*.tscn") var next_level_scene: String = ""

@onready var dimmer: ColorRect = $Control/DarkOverlay

@onready var level_title_label: Label = $Control/TopCenterBar/PanelContainer/LevelTitleLabel


@onready var start_popup: CenterContainer = $Control/StartPopup

@onready var encyclopedia_popup: CenterContainer = $Control/EncyclopediaPopup
@onready var end_popup: CenterContainer = $Control/EndPopup
@onready var result_title: Label = $Control/EndPopup/PanelContainer/MarginContainer/VBoxContainer/ResultTitle
@onready var result_message: Label = $Control/EndPopup/PanelContainer/MarginContainer/VBoxContainer/ResultMessage

@onready var game_hud: CanvasLayer = $"."
@onready var task_list_label: Label = $Control/TaskCheckList/PanelContainer/MarginContainer/VBoxContainer/HeaderBox/TaskListLabel
@onready var start_title: Label = $Control/StartPopup/PanelContainer2/PanelContainer/VBoxContainer/StartTitle
@onready var start_description: Label = $Control/StartPopup/PanelContainer2/PanelContainer/VBoxContainer/StartDescription

@onready var next_level_button: Button = $Control/EndPopup/PanelContainer/MarginContainer/VBoxContainer/PopupButtons/NextLevelButton


var dialog: DialogBox
var _story_active: bool = false

func _ready() -> void:
	level_title_label.text = level_number_text
	task_list_label.text = "Menetrend"
	start_title.text = start_popup_title
	start_description.text = start_popup_description
	
	start_popup.visible = true
	_update_dimmer()
	encyclopedia_popup.visible = false
	end_popup.visible = false
	get_tree().paused = true
	

func tell_story(lines: Array) -> void:
	start_popup.visible = false
	_update_dimmer()
	dialog = DialogBox.new()
	$Control.add_child(dialog)
	$Control.move_child(dialog, dimmer.get_index())
	dialog.hide()

	var key: String = get_parent().scene_file_path
	if not SaveManager.seen_stories.has(key):
		get_tree().paused = true
		_story_active = true
		await dialog.tell(lines)
		_story_active = false
		SaveManager.seen_stories[key] = true
		dialog.hide()
	get_tree().paused = false


const GOAL_COLORS: Array[Color] = [Color(0.1, 0.45, 0.95), Color(0.92, 0.45, 0.0)]

func setup_goals(trains: Array) -> void:
	var list: Node = task_list_label.get_parent().get_parent()
	for i in trains.size():
		var train: Train = trains[i]
		var color: Color = GOAL_COLORS[i % GOAL_COLORS.size()]
		_add_badge(train, i + 1, color, Vector2.ZERO)
		_add_badge(train.assigned_goal, i + 1, color)

		var row := Label.new()
		row.text = "%d. %s  ➜  %s" % [i + 1, train.get_meta("title", "vonat"), train.assigned_goal.station_name]
		row.add_theme_color_override("font_color", color.lightened(0.35))
		row.add_theme_color_override("font_outline_color", Color.BLACK)
		row.add_theme_constant_override("outline_size", 6)
		row.add_theme_font_size_override("font_size", 24)
		if train.has_meta("electric"):
			var box := HBoxContainer.new()
			box.add_child(PowerIcon.new(train.get_meta("electric")))
			box.add_child(row)
			list.add_child(box)
		else:
			list.add_child(row)
		train.level_completed.connect(func(_message: String): row.text += "  Kész")

func _add_badge(target: Node2D, number: int, color: Color, badge_offset: Vector2 = Vector2.ZERO) -> void:
	var badge := GoalBadge.new()
	badge.target = target
	badge.number = number
	badge.color = color
	badge.offset = badge_offset
	get_parent().add_child(badge)


func _on_start_level_button_pressed() -> void:
	start_popup.visible = false
	get_tree().paused = false
	_update_dimmer()

func _on_encyclopedia_button_pressed() -> void:
	encyclopedia_popup.visible = true
	get_tree().paused = true
	_update_dimmer()

func _on_close_encyclopedia_button_pressed() -> void:
	encyclopedia_popup.visible = false
	if not start_popup.visible and not end_popup.visible and not _story_active:
		get_tree().paused = false
	_update_dimmer()


func show_end_popup(success: bool, message: String) -> void:
	result_title.text = "Sikerült!" if success else "Próbáld újra!"
	result_title.modulate = Color.LIGHT_GREEN if success else Color.SALMON
	result_message.text = message
	if success:
		SaveManager.complete_level(level_number_text.to_int())
	next_level_button.visible = success and next_level_scene != ""
	if dialog != null:
		dialog.hide()
	end_popup.visible = true
	get_tree().paused = true
	_update_dimmer()

func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")


func _on_popup_restart_button_pressed() -> void:
	_on_restart_button_pressed()


func _on_popup_menu_button_pressed() -> void:
	_on_menu_button_pressed()
	
func _update_dimmer() -> void:
	var should_show: bool = start_popup.visible or encyclopedia_popup.visible or end_popup.visible
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	
	if should_show:
		if not dimmer.visible:
			dimmer.modulate.a = 0.0
			dimmer.visible = true
		tween.tween_property(dimmer, "modulate:a", 1.0, 0.2)
	else:
		tween.tween_property(dimmer, "modulate:a", 0.0, 0.15)
		tween.tween_callback(func(): dimmer.visible = false)


func _on_next_level_button_pressed() -> void:
	if next_level_scene != "":
		get_tree().paused = false
		get_tree().change_scene_to_file(next_level_scene)
