class_name RoadCrossing
extends Node2D


const CROSS_X := 930.0    
const BACK_Y := 375.0       
const WIDTH := 110.0
const SQUASH := 0.72  
const TRACKS: Array[float] = [560.0, 900.0]
const STOP_TOP := 458.0     
const STOP_BOTTOM := 1035.0
const CAR_SPEED := 110.0
const CAR_LENGTH := 100.0

const CAR_TEXTURES: Array[Texture2D] = [
	preload("res://assets/textures/cars/auto1.png"),
	preload("res://assets/textures/cars/auto2.png"),
	preload("res://assets/textures/cars/auto3.png"),
	preload("res://assets/textures/cars/auto4.png")
]

var barrier: RailBarrier
var _curve := Curve2D.new()
var _car_layer := Node2D.new()
var _cars: Array[Dictionary] = []

func _ready() -> void:
	z_index = 2 
	_curve.add_point(Vector2(-220, BACK_Y))
	_curve.add_point(Vector2(CROSS_X - 170, BACK_Y), Vector2.ZERO, Vector2(95, 0))
	_curve.add_point(Vector2(CROSS_X, BACK_Y + 170), Vector2(0, -95), Vector2.ZERO)
	_curve.add_point(Vector2(CROSS_X, 1580))

	var length := _curve.get_baked_length()
	var starts := [760.0, 330.0, length - 320.0, length + 160.0]
	for i in CAR_TEXTURES.size():
		_cars.append({"s": starts[i], "dir": 1.0 if i < 2 else -1.0, "texture": CAR_TEXTURES[i]})

	_car_layer.z_as_relative = false
	_car_layer.z_index = 5 
	_car_layer.draw.connect(_draw_cars)
	add_child(_car_layer)

func is_on_crossing(x: float) -> bool:
	return absf(x - CROSS_X) < WIDTH * 0.5 + 130.0

func _process(delta: float) -> void:
	var length := _curve.get_baked_length()
	for car in _cars:
		var step := CAR_SPEED * delta
		if not _must_wait(car, step):
			car.s += car.dir * step
		if car.dir > 0.0 and car.s > length:
			car.s = -200.0
		elif car.dir < 0.0 and car.s < 0.0:
			car.s = length + 200.0
	_car_layer.queue_redraw()

func _must_wait(car: Dictionary, step: float) -> bool:
	for other in _cars:
		if other != car and other.dir == car.dir:
			var gap: float = (other.s - car.s) * car.dir
			if gap > 0.0 and gap < CAR_LENGTH + 25.0:
				return true
	if barrier == null or not barrier.is_closed:
		return false
	if car.s < 0.0 or car.s > _curve.get_baked_length():
		return false
	var dir: float = car.dir
	var front: float = _curve.sample_baked(car.s).y + dir * CAR_LENGTH * 0.5
	var line := STOP_TOP if dir > 0.0 else STOP_BOTTOM
	return front * dir <= line * dir and (front + dir * step) * dir > line * dir

func _edge(s: float, side: float, width: float) -> Vector2:
	var length := _curve.get_baked_length()
	var tangent := (_curve.sample_baked(minf(s + 4.0, length)) - _curve.sample_baked(maxf(s - 4.0, 0.0))).normalized()
	var normal := tangent.orthogonal()
	normal.y *= SQUASH
	return _curve.sample_baked(s) + normal * side * width * 0.5

func _draw_strip(width: float, color: Color, offset: Vector2 = Vector2.ZERO) -> void:
	var length := _curve.get_baked_length()
	var steps := int(length / 10.0)
	for i in steps:
		var a := length * i / steps
		var b := length * (i + 1) / steps
		draw_primitive(PackedVector2Array([
			_edge(a, -1.0, width) + offset, _edge(a, 1.0, width) + offset,
			_edge(b, 1.0, width) + offset, _edge(b, -1.0, width) + offset]),
			PackedColorArray([color]), PackedVector2Array())

func _draw_border(width: float, color: Color, thickness: float) -> void:
	var length := _curve.get_baked_length()
	for side in [-1.0, 1.0]:
		var points := PackedVector2Array()
		var s := 0.0
		while s < length:
			points.append(_edge(s, side, width))
			s += 10.0
		draw_polyline(points, color, thickness, true)

func _draw() -> void:
	_draw_strip(WIDTH + 24.0, Color(0, 0, 0, 0.22), Vector2(0, 11))
	_draw_strip(WIDTH + 18.0, Color(0.28, 0.25, 0.22), Vector2(0, 7))
	_draw_strip(WIDTH + 18.0, Color(0.58, 0.55, 0.50))
	_draw_strip(WIDTH, Color(0.31, 0.31, 0.33))
	_draw_border(WIDTH + 18.0, Color(0.72, 0.69, 0.62), 2.0)
	_draw_border(WIDTH - 14.0, Color(0.86, 0.84, 0.76, 0.8), 2.5)
	var distance := 0.0
	var length := _curve.get_baked_length()
	while distance < length:
		var a := _curve.sample_baked(distance)
		var b := _curve.sample_baked(distance + 22.0)
		if TRACKS.all(func(y: float): return absf(a.y - y) > 60.0 and absf(b.y - y) > 40.0):
			draw_line(a, b, Color(0.95, 0.92, 0.80), 4.0, true)
		distance += 46.0
	for y in TRACKS:
		draw_rect(Rect2(CROSS_X - WIDTH * 0.5, y - 26.0, WIDTH, 58.0), Color(0.20, 0.12, 0.07))
		for i in 4:
			draw_rect(Rect2(CROSS_X - WIDTH * 0.5, y - 25.0 + i * 14.0, WIDTH, 11.0), Color(0.52, 0.34, 0.20))

func _draw_cars() -> void:
	var length := _curve.get_baked_length()
	for car in _cars:
		if car.s < 0.0 or car.s > length:
			continue
		var p := _curve.sample_baked(car.s)
		var forward := (_curve.sample_baked(minf(car.s + 20.0, length)) - _curve.sample_baked(maxf(car.s - 20.0, 0.0))).normalized()
		var lane := forward.orthogonal()
		lane.y *= SQUASH
		var pos: Vector2 = p - lane * car.dir * WIDTH * 0.23
		var squeeze := Vector2(lerpf(1.0, SQUASH, absf(forward.x)), 1.0)
		var angle: float = (forward * car.dir).angle() - PI / 2.0
		var texture: Texture2D = car.texture
		var size := texture.get_size() * (CAR_LENGTH / texture.get_size().y)
		var rect := Rect2(-size / 2.0, size)
		_car_layer.draw_set_transform(pos + Vector2(5, 7), angle, squeeze)
		_car_layer.draw_texture_rect(texture, rect, false, Color(0, 0, 0, 0.35))
		_car_layer.draw_set_transform(pos, angle, squeeze)
		_car_layer.draw_texture_rect(texture, rect, false)
	_car_layer.draw_set_transform(Vector2.ZERO)
