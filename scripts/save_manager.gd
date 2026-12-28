extends Node

const SAVE_PATH := "user://save.cfg"
const LEVELS: Array[String] = [
	"res://scenes/levels/level_01.tscn",
	"res://scenes/levels/level_02.tscn",
	"res://scenes/levels/level_03.tscn",
	"res://scenes/levels/level_04.tscn"
]

var unlocked_level: int = 1
var seen_stories: Dictionary = {}

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		unlocked_level = config.get_value("progress", "unlocked_level", 1)

func complete_level(level: int) -> void:
	if level + 1 > unlocked_level:
		unlocked_level = level + 1
		_save()

func is_unlocked(level: int) -> bool:
	return level <= unlocked_level

func get_continue_scene() -> String:
	return LEVELS[clampi(unlocked_level, 1, LEVELS.size()) - 1]

func reset_progress() -> void:
	unlocked_level = 1
	_save()

func _save() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "unlocked_level", unlocked_level)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("A mentés nem sikerült, hibakód: %d" % error)
