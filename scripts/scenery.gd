class_name Scenery
extends Node2D

const HORIZON := 216.0
const BACKGROUND := preload("res://assets/textures/environment/background.png")

func _ready() -> void:
	z_index = -9
	top_level = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _draw() -> void:
	draw_texture_rect(BACKGROUND, Rect2(Vector2.ZERO, get_viewport_rect().size), false)
