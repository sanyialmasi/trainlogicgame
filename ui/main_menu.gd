extends Control

@onready var buttons: VBoxContainer = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer
@onready var start_button: Button = buttons.get_node("StartButton")
@onready var level_2_button: Button = buttons.get_node("HBoxContainer/Level2Button")
@onready var reset_button: Button = buttons.get_node("ResetButton")


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	var has_progress: bool = SaveManager.unlocked_level > 1
	start_button.text = "▶ Folytatás" if has_progress else "▶ Játék indítása"
	level_2_button.disabled = not SaveManager.is_unlocked(2)
	level_2_button.text = "🔒 2. pálya" if level_2_button.disabled else "2. pálya"
	reset_button.text = "Haladás törlése"
	reset_button.visible = has_progress


func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file(SaveManager.get_continue_scene())

func _on_level_1_button_pressed() -> void:
	get_tree().change_scene_to_file(SaveManager.LEVELS[0])
	
func _on_level_2_button_pressed() -> void:
	get_tree().change_scene_to_file(SaveManager.LEVELS[1])

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_reset_button_pressed() -> void:
	if reset_button.text == "Haladás törlése":
		reset_button.text = "Biztosan törölni szeretnéd? Kattints újra!"
		return
	SaveManager.reset_progress()
	_refresh()
