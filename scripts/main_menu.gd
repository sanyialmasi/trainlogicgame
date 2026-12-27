extends Control

@onready var start_button: Button = %StartButton
@onready var reset_button: Button = %ResetButton
@onready var level_grid: GridContainer = %LevelGrid

const TOTAL_LEVELS := 10

func _ready() -> void:
	_refresh()


func _refresh() -> void:
	var has_progress: bool = SaveManager.unlocked_level > 1
	start_button.text = "▶ Folytatás" if has_progress else "▶ Játék indítása"
	reset_button.text = "Haladás törlése"
	reset_button.visible = has_progress
	_build_level_buttons()
	
func _build_level_buttons() -> void:
	for child in level_grid.get_children():
		child.queue_free()

	for i in range(1, TOTAL_LEVELS + 1):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(76, 76)
		btn.add_theme_font_size_override("font_size", 26)

		var is_unlocked: bool = SaveManager.is_unlocked(i)
		var is_completed: bool = i < SaveManager.unlocked_level

		if is_completed:
			btn.text = "%d\n" % i
			btn.modulate = Color(0.55, 1.0, 0.6)
			btn.disabled = false
		elif is_unlocked:
			btn.text = str(i)
			btn.modulate = Color(1.0, 1.0, 1.0)
			btn.disabled = false
		else:
			btn.text = "🔒\n%d" % i
			btn.modulate = Color(0.75, 0.75, 0.8)
			btn.disabled = true

		btn.pressed.connect(_on_level_button_pressed.bind(i))
		level_grid.add_child(btn)


func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file(SaveManager.get_continue_scene())

func _on_level_button_pressed(level_number: int) -> void:
	var idx := level_number - 1
	if idx >= 0 and idx < SaveManager.LEVELS.size():
		get_tree().change_scene_to_file(SaveManager.LEVELS[idx])
	else:
		print("A(z) %d. pálya még nincs felvéve a SaveManager.LEVELS listába." % level_number)

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_reset_button_pressed() -> void:
	if reset_button.text == "Haladás törlése":
		reset_button.text = "Biztosan törölni szeretnéd? Kattints újra!"
		return
	SaveManager.reset_progress()
	_refresh()
