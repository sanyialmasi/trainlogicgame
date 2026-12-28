class_name Catenary
extends Node2D

const CONTACT := 78.0
const CARRIER := 128.0
const SAG := 6.0
const SPAN := 420.0
const FIRST := 60.0

var rail_y: float = 600.0
var from_x: float = -200.0
var to_x: float = 3800.0
var _wires := Node2D.new()

static func create(y: float) -> Catenary:
	var catenary := Catenary.new()
	catenary.rail_y = y
	return catenary

func _ready() -> void:
	z_index = 6
	_wires.z_as_relative = false
	_wires.z_index = 12
	_wires.draw.connect(_draw_wires)
	add_child(_wires)

func _draw() -> void:
	var x := FIRST
	while x < to_x:
		var base := rail_y - 34.0
		var top := rail_y - CARRIER - 8.0
		var contact_y := rail_y - CONTACT
		var arm := contact_y - 14.0

		draw_line(Vector2(x + 4, base + 3), Vector2(x + 28, base + 10), Color(0, 0, 0, 0.22), 7.0)
		draw_rect(Rect2(x - 10, base - 6, 20, 14), Color(0.55, 0.54, 0.50))
		draw_rect(Rect2(x - 10, base + 4, 20, 4), Color(0.34, 0.33, 0.30))

		draw_line(Vector2(x, base), Vector2(x, top), Color(0.24, 0.26, 0.28), 10.0)
		draw_line(Vector2(x - 2, base), Vector2(x - 2, top), Color(0.48, 0.52, 0.54), 3.0)

		draw_line(Vector2(x, arm), Vector2(x + 46, contact_y), Color(0.20, 0.22, 0.25), 4.0)
		draw_line(Vector2(x, top + 6), Vector2(x + 46, rail_y - CARRIER), Color(0.20, 0.22, 0.25), 2.5)
		draw_line(Vector2(x + 46, rail_y - CARRIER), Vector2(x + 46, contact_y), Color(0.20, 0.22, 0.25), 2.0)

		draw_circle(Vector2(x + 12, arm + 3), 4.0, Color(0.50, 0.20, 0.12))

		x += SPAN

func _draw_wires() -> void:
	var contact_y := rail_y - CONTACT
	var carrier_y := rail_y - CARRIER
	var x := FIRST - SPAN
	while x < to_x:
		var start_x := x + 46.0
		var end_x := x + SPAN + 46.0
		var carrier := PackedVector2Array()
		var segments := 6
		for i in segments + 1:
			var t := float(i) / float(segments)
			var px := lerpf(start_x, end_x, t)
			var py := carrier_y + SAG * 4.0 * t * (1.0 - t)
			carrier.append(Vector2(px, py))
			if i > 0 and i < segments:
				_wires.draw_line(Vector2(px, py), Vector2(px, contact_y), Color(0.14, 0.14, 0.16), 1.5)
		_wires.draw_polyline(carrier, Color(0.12, 0.12, 0.14), 2.0)
		x += SPAN

	_wires.draw_line(Vector2(from_x, contact_y), Vector2(to_x, contact_y), Color(0.10, 0.10, 0.12), 2.5)
