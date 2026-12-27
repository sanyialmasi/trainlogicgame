class_name DialogBox
extends PanelContainer

signal next_pressed

const MAIN_THEME := preload("res://ui/main_theme.tres")
const PORTRAIT_PATH := "res://assets/textures/ui-textures/bakter.png"

var _text := Label.new()
var _button := Button.new()

func _init() -> void:
	theme = MAIN_THEME
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = 30.0
	offset_top = -30.0
	offset_bottom = -30.0
	grow_vertical = Control.GROW_DIRECTION_BEGIN

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	margin.add_child(row)
	row.add_child(_create_portrait())

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	row.add_child(column)

	var name_label := Label.new()
	name_label.text = "Bakter bácsi"
	name_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	name_label.add_theme_font_size_override("font_size", 26)
	column.add_child(name_label)

	_text.custom_minimum_size = Vector2(620, 90)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_font_size_override("font_size", 28)
	column.add_child(_text)

	_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_button.custom_minimum_size = Vector2(180, 50)
	_button.add_theme_font_size_override("font_size", 24)
	_button.pressed.connect(func(): next_pressed.emit())
	column.add_child(_button)

func _create_portrait() -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = load(PORTRAIT_PATH)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(160, 160)
	return picture

func say(text: String, button_text: String = "") -> void:
	show()
	_text.text = text
	_button.text = button_text
	_button.visible = button_text != ""

func tell(lines: Array) -> void:
	for i in lines.size():
		say(lines[i], "Tovább ▶" if i < lines.size() - 1 else "Indulás!")
		await next_pressed
