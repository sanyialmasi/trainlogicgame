class_name TrackPainter
extends RefCounted

const SKEW := 0.45     
const SQUASH := 0.8    
const HEIGHT := 11.0    

static func build(path: Path2D) -> void:
	var curve := path.curve
	var points := curve.get_baked_points()

	var highlight: Line2D = path.get_node("Line2D")
	highlight.points = points
	highlight.width = 74.0
	highlight.z_index = 0
	highlight.default_color.a = 0.0

	_line(path, _shift(points, Vector2(0, HEIGHT + 6.0)), 60.0, Color(0, 0, 0, 0.22), -1)
	_line(path, _shift(points, Vector2(0, HEIGHT)), 56.0, Color(0.28, 0.25, 0.22), 1)
	_line(path, _shift(points, Vector2(0, HEIGHT * 0.5)), 56.0, Color(0.36, 0.33, 0.29), 1)
	_line(path, points, 56.0, Color(0.58, 0.55, 0.50), 1)

	var length := curve.get_baked_length()
	var distance := 0.0
	while distance <= length:
		var pos := curve.sample_baked(distance)
		var side := _side(curve, distance)
		var sleeper := PackedVector2Array([pos - side * 24.0, pos + side * 24.0])
		_line(path, _shift(sleeper, Vector2(0, 3)), 9.0, Color(0.20, 0.12, 0.07), 2)
		_line(path, sleeper, 8.0, Color(0.52, 0.34, 0.20), 2)
		distance += 20.0

	for direction in [-1.0, 1.0]: 
		var rail := PackedVector2Array()
		distance = 0.0
		while distance <= length + 5.0:
			var d := minf(distance, length)
			rail.append(curve.sample_baked(d) + _side(curve, d) * 14.0 * direction)
			distance += 5.0
		_line(path, _shift(rail, Vector2(0, 2)), 5.0, Color(0.22, 0.20, 0.20), 3)
		_line(path, _shift(rail, Vector2(0, -2)), 3.5, Color(0.55, 0.58, 0.63), 4)
		_line(path, _shift(rail, Vector2(0, -3)), 1.5, Color(0.95, 0.97, 1.0), 4)

static func _side(curve: Curve2D, distance: float) -> Vector2:
	var normal := curve.sample_baked_with_rotation(distance).y.normalized()
	return Vector2(normal.x - normal.y * SKEW, normal.y * SQUASH)

static func _shift(points: PackedVector2Array, offset: Vector2) -> PackedVector2Array:
	return Transform2D(0.0, offset) * points

static func _line(parent: Node, points: PackedVector2Array, width: float, color: Color, z: int) -> void:
	var line := Line2D.new()
	line.points = points
	line.width = width
	line.default_color = color
	line.z_index = z
	line.antialiased = true
	parent.add_child(line)
