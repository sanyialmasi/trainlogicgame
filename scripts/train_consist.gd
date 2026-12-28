class_name TrainConsist
extends Node2D

const SCALE := 0.1
const SOURCE_WIDTH := 2688.0
const WHEEL_LINE := 1174.0
const FOLDER := "res://assets/textures/trains/"

const V43 := ["V43.png", 97, 2591]
const M41 := ["M41.png", 97, 2591]
const KOCSI_KEK := ["Kocsi1.png", 98, 2590]
const KOCSI_START := ["Kocsi2.png", 98, 2590]
const KOCSI_IC := ["Kocsi3.png", 99, 2590]
const FLIRT_ELEJE := ["Flirt1.png", 206, 2636]
const FLIRT_KOZEP := ["Flirt2.png", 206, 2481]
const FLIRT_VEGE := ["Flirt3.png", 55, 2481]

var train: Train
var _sprites: Array[Sprite2D] = []
var _lengths: Array[float] = []
var _distances: Array[float] = []
var _trail: Array[Vector2] = []

static func create(leader: Train, units: Array) -> TrainConsist:
	var consist := TrainConsist.new()
	consist.train = leader
	consist._build(units)
	return consist

func _build(units: Array) -> void:
	var total := 0.0
	for unit in units:
		var width: float = unit[2] - unit[1]
		var sprite := Sprite2D.new()
		sprite.texture = load(FOLDER + unit[0])
		var ratio: float = sprite.texture.get_width() / SOURCE_WIDTH
		sprite.region_enabled = true
		sprite.region_rect = Rect2(unit[1] * ratio, 0, width * ratio, sprite.texture.get_height())
		sprite.centered = false
		sprite.offset = Vector2(-width / 2.0, -(WHEEL_LINE - 8.0 / SCALE)) * ratio
		sprite.scale = Vector2.ONE * SCALE / ratio
		_sprites.append(sprite)
		_lengths.append(width * SCALE)
		_distances.append(total + width * SCALE * 0.5 - _lengths[0] * 0.5)
		total += width * SCALE

func _ready() -> void:
	z_index = 10
	process_priority = 1
	for i in range(_sprites.size() - 1, -1, -1):
		add_child(_sprites[i])
	train.get_node("Sprite2D").visible = false
	var head := _leader_position()
	for i in range(200, -1, -1):
		_trail.append(head - Vector2(i * 10.0, 0))
	_place_units()

func _process(_delta: float) -> void:
	var head := _leader_position()
	if head.distance_to(_trail.back()) >= 2.0:
		_trail.append(head)
		if _trail.size() > 1500:
			_trail.pop_front()
	_place_units()

func _leader_position() -> Vector2:
	return (get_parent() as Node2D).to_local(train.global_position)

func _point_behind(distance: float) -> Vector2:
	var last := _trail.size() - 1
	if distance < 0.0:
		return _trail[last] + (_trail[last] - _trail[last - 8]).normalized() * -distance
	for i in range(last, 0, -1):
		var step := _trail[i].distance_to(_trail[i - 1])
		if distance <= step:
			return _trail[i].lerp(_trail[i - 1], distance / step)
		distance -= step
	return _trail[0]

func _place_units() -> void:
	for i in _sprites.size():
		var front := _point_behind(_distances[i] - _lengths[i] * 0.3)
		var back := _point_behind(_distances[i] + _lengths[i] * 0.3)
		_sprites[i].position = (front + back) / 2.0
		_sprites[i].rotation = (front - back).angle()
