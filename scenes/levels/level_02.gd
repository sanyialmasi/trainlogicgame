extends Node2D


@onready var game_hud: CanvasLayer = $GameHud
@onready var incoming_top: IncomingTrainIndicator = $IncomingIndicatorTop
@onready var incoming_bottom: IncomingTrainIndicator = $IncomingIndicatorBottom

var _total_trains: int = 2
var _finished_trains: int = 0
var _level_ended: bool = false

func _ready() -> void:
	for path in [$TopPath, $BottomPath, $MergePath, $MergePath2]:
		_build_realistic_track(path)
	
	$TrackSwitch.switched.connect(_on_switch_changed)
	_on_switch_changed($TrackSwitch.is_branching)
	
	$TrackSwitch2.switched.connect(_on_switch2_changed)
	_on_switch2_changed($TrackSwitch2.is_branching)

	for train in [$TopPath/Train1, $BottomPath/Train2]:
		train.level_completed.connect(_on_single_train_completed)
		train.level_failed.connect(_on_level_failed)

	incoming_top.start_warning(3.0)
	incoming_bottom.start_warning(4.5)
	
	
func _on_single_train_completed(_message: String) -> void:
	if _level_ended:
		return
	_finished_trains += 1
	if _finished_trains >= _total_trains:
		_level_ended = true
		game_hud.show_end_popup(true, "Mindkét vonat biztonságosan leközlekedett.")

func _on_level_failed(message: String) -> void:
	if _level_ended:
		return
	_level_ended = true
	game_hud.show_end_popup(false, message)

func _build_realistic_track(path: Path2D) -> void:
	var baked_points: PackedVector2Array = path.curve.get_baked_points()
	var highlight_line: Line2D = path.get_node("Line2D")
	
	highlight_line.points = baked_points
	highlight_line.width = 46.0
	highlight_line.z_index = 0
	highlight_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	highlight_line.end_cap_mode = Line2D.LINE_CAP_ROUND
	highlight_line.default_color = Color(1.0, 0.85, 0.2, 0.0)
	
	var ballast_outer := Line2D.new()
	ballast_outer.points = baked_points
	ballast_outer.width = 38.0
	ballast_outer.default_color = Color(0.45, 0.43, 0.40)
	ballast_outer.z_index = 1
	ballast_outer.begin_cap_mode = Line2D.LINE_CAP_ROUND
	ballast_outer.end_cap_mode = Line2D.LINE_CAP_ROUND
	path.add_child(ballast_outer)
	
	var ballast_inner := Line2D.new()
	ballast_inner.points = baked_points
	ballast_inner.width = 30.0
	ballast_inner.default_color = Color(0.62, 0.59, 0.55)
	ballast_inner.z_index = 1
	ballast_inner.begin_cap_mode = Line2D.LINE_CAP_ROUND
	ballast_inner.end_cap_mode = Line2D.LINE_CAP_ROUND
	path.add_child(ballast_inner)
	
	var rail_half_gauge: float = 8.0
	var length: float = path.curve.get_baked_length()
	var distance: float = 0.0
	var sleeper_spacing: float = 18.0
	
	
	while distance <= length:
		var pos: Vector2 = path.curve.sample_baked(distance)
		var xform: Transform2D = path.curve.sample_baked_with_rotation(distance)
		var normal: Vector2 = xform.y.normalized()

		var sleeper := Line2D.new()
		sleeper.width = 6.0
		sleeper.default_color = Color(0.46, 0.29, 0.16)
		sleeper.z_index = 2
		sleeper.begin_cap_mode = Line2D.LINE_CAP_BOX
		sleeper.end_cap_mode = Line2D.LINE_CAP_BOX
		sleeper.points = PackedVector2Array([pos - normal * 14.0, pos + normal * 14.0])
		path.add_child(sleeper)

		distance += sleeper_spacing
		
	var left_points := PackedVector2Array()
	var right_points := PackedVector2Array()
	distance = 0.0
	
	while distance <= length:
		var pos: Vector2 = path.curve.sample_baked(distance)
		var xform: Transform2D = path.curve.sample_baked_with_rotation(distance)
		var normal: Vector2 = xform.y.normalized()

		left_points.append(pos - normal * rail_half_gauge)
		right_points.append(pos + normal * rail_half_gauge)
		distance += 5.0
		
	for pts in [left_points, right_points]:
		var rail_shadow := Line2D.new()
		rail_shadow.points = pts
		rail_shadow.width = 5.5
		rail_shadow.default_color = Color(0.32, 0.36, 0.40)
		rail_shadow.z_index = 3
		rail_shadow.begin_cap_mode = Line2D.LINE_CAP_ROUND
		rail_shadow.end_cap_mode = Line2D.LINE_CAP_ROUND
		path.add_child(rail_shadow)

		var rail_shine := Line2D.new()
		rail_shine.points = pts
		rail_shine.width = 2.5
		rail_shine.default_color = Color(0.88, 0.91, 0.95)
		rail_shine.z_index = 4
		rail_shine.begin_cap_mode = Line2D.LINE_CAP_ROUND
		rail_shine.end_cap_mode = Line2D.LINE_CAP_ROUND
		path.add_child(rail_shine)
			

func _on_switch_changed(is_branching: bool) -> void:
	if has_node("MergePath/Line2D"):
		$MergePath/Line2D.default_color = Color(1.0, 0.85, 0.2, 0.55) if is_branching else Color(1.0, 0.85, 0.2, 0.0)
	if has_node("TopPath/Line2D"):
		$TopPath/Line2D.default_color = Color(1.0, 0.85, 0.2, 0.0) if is_branching else Color(1.0, 0.85, 0.2, 0.55)
	
func _on_switch2_changed(is_branching: bool) -> void:
	if has_node("MergePath2/Line2D"):
		$MergePath2/Line2D.default_color = Color(1.0, 0.85, 0.2, 0.55) if is_branching else Color(1.0, 0.85, 0.2, 0.0)
	if has_node("BottomPath/Line2D"):
		$BottomPath/Line2D.default_color = Color(1.0, 0.85, 0.2, 0.0) if is_branching else Color(1.0, 0.85, 0.2, 0.55)

func _on_level_finished(message: String, is_win: bool) -> void:
	$GameHud.show_end_popup(is_win, message)
	
	
