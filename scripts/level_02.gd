extends Node2D


@onready var game_hud: CanvasLayer = $GameHud
@onready var incoming_top: IncomingTrainIndicator = $IncomingIndicatorTop
@onready var incoming_bottom: IncomingTrainIndicator = $IncomingIndicatorBottom

const HIGHLIGHT_ACTIVE_COLOR := Color(0.0, 0.95, 1.0, 0.85)
const HIGHLIGHT_INACTIVE_COLOR := Color(0.0, 0.0, 0.0, 0.0)

var _active_highlight_line1: Line2D = null
var _active_highlight_line2: Line2D = null
var _pulse_time: float = 0.0

var _total_trains: int = 2
var _finished_trains: int = 0
var _level_ended: bool = false

func _ready() -> void:
	for path in [$TopPath, $BottomPath, $MergePath, $MergePath2]:
		TrackPainter.build(path)
	add_child(Scenery.new())
	
	$TrackSwitch.switched.connect(_on_switch1_changed)
	_on_switch1_changed($TrackSwitch.is_branching)
	
	$TrackSwitch2.switched.connect(_on_switch2_changed)
	_on_switch2_changed($TrackSwitch2.is_branching)

	for train in [$TopPath/Train1, $BottomPath/Train2]:
		train.level_completed.connect(_on_single_train_completed)
		train.level_failed.connect(_on_level_failed)

	game_hud.setup_goals([$TopPath/Train1, $BottomPath/Train2])
	
	await game_hud.tell_story([
		"Történet1",
		"Történet2",
		"Történet3",
	])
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
	
func _process(delta: float) -> void:
	_pulse_time += delta * 3.0
	var alpha := lerpf(0.55, 0.95, (sin(_pulse_time) + 1.0) * 0.5)
	var c := HIGHLIGHT_ACTIVE_COLOR
	c.a = alpha

	if _active_highlight_line1 != null:
		_active_highlight_line1.default_color = c
	if _active_highlight_line2 != null:
		_active_highlight_line2.default_color = c

func _build_pixel_style_track(path: Path2D) -> void:
	var baked_points: PackedVector2Array = path.curve.get_baked_points()
	var highlight_line: Line2D = path.get_node("Line2D")
	
	highlight_line.points = baked_points
	highlight_line.width = 48.0
	highlight_line.z_index = 0
	highlight_line.begin_cap_mode = Line2D.LINE_CAP_NONE
	highlight_line.end_cap_mode = Line2D.LINE_CAP_NONE
	highlight_line.default_color = HIGHLIGHT_INACTIVE_COLOR
	highlight_line.antialiased = false
	
	var ballast_border := Line2D.new()
	ballast_border.points = baked_points
	ballast_border.width = 42.0
	ballast_border.default_color = Color(0.18, 0.17, 0.15)
	ballast_border.z_index = 1
	ballast_border.begin_cap_mode = Line2D.LINE_CAP_NONE
	ballast_border.end_cap_mode = Line2D.LINE_CAP_NONE
	ballast_border.antialiased = false
	path.add_child(ballast_border)
	
	var ballast_outer := Line2D.new()
	ballast_outer.points = baked_points
	ballast_outer.width = 38.0
	ballast_outer.default_color = Color(0.38, 0.35, 0.32)
	ballast_outer.z_index = 1
	ballast_outer.begin_cap_mode = Line2D.LINE_CAP_NONE
	ballast_outer.end_cap_mode = Line2D.LINE_CAP_NONE
	ballast_outer.antialiased = false
	path.add_child(ballast_outer)
	
	var ballast_inner := Line2D.new()
	ballast_inner.points = baked_points
	ballast_inner.width = 28.0
	ballast_inner.default_color = Color(0.52, 0.49, 0.45)
	ballast_inner.z_index = 1
	ballast_inner.begin_cap_mode = Line2D.LINE_CAP_NONE
	ballast_inner.end_cap_mode = Line2D.LINE_CAP_NONE
	ballast_inner.antialiased = false
	path.add_child(ballast_inner)
	
	var rail_half_gauge: float = 8.0
	var length: float = path.curve.get_baked_length()
	var distance: float = 0.0
	var sleeper_spacing: float = 14.0
	
	
	while distance <= length:
		var pos: Vector2 = path.curve.sample_baked(distance)
		var xform: Transform2D = path.curve.sample_baked_with_rotation(distance)
		var normal: Vector2 = xform.y.normalized()

		var sleeper_shadow := Line2D.new()
		sleeper_shadow.width = 8.0
		sleeper_shadow.default_color = Color(0.16, 0.11, 0.08)
		sleeper_shadow.z_index = 2
		sleeper_shadow.begin_cap_mode = Line2D.LINE_CAP_BOX
		sleeper_shadow.end_cap_mode = Line2D.LINE_CAP_BOX
		sleeper_shadow.antialiased = false
		sleeper_shadow.points = PackedVector2Array([pos - normal * 14.5, pos + normal * 14.5])
		path.add_child(sleeper_shadow)

		var sleeper := Line2D.new()
		sleeper.width = 5.0
		sleeper.default_color = Color(0.42, 0.25, 0.15)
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
		rail_shadow.width = 6.0
		rail_shadow.default_color = Color(0.20, 0.22, 0.25)
		rail_shadow.z_index = 3
		rail_shadow.begin_cap_mode = Line2D.LINE_CAP_NONE
		rail_shadow.end_cap_mode = Line2D.LINE_CAP_NONE
		path.add_child(rail_shadow)

		var rail_shine := Line2D.new()
		rail_shine.points = pts
		rail_shine.width = 2.0
		rail_shine.default_color = Color(0.82, 0.86, 0.90)
		rail_shine.z_index = 4
		rail_shine.begin_cap_mode = Line2D.LINE_CAP_NONE
		rail_shine.end_cap_mode = Line2D.LINE_CAP_NONE
		path.add_child(rail_shine)
			

func _on_switch1_changed(is_branching: bool) -> void:
	var straight_line: Line2D = $TopPath/Line2D
	var branch_line: Line2D = $MergePath/Line2D

	if is_branching:
		straight_line.default_color = HIGHLIGHT_INACTIVE_COLOR
		_active_highlight_line1 = branch_line
	else:
		branch_line.default_color = HIGHLIGHT_INACTIVE_COLOR
		_active_highlight_line1 = straight_line

	_active_highlight_line1.default_color = HIGHLIGHT_ACTIVE_COLOR


func _on_switch2_changed(is_branching: bool) -> void:
	var straight_line: Line2D = $BottomPath/Line2D
	var branch_line: Line2D = $MergePath2/Line2D

	if is_branching:
		straight_line.default_color = HIGHLIGHT_INACTIVE_COLOR
		_active_highlight_line2 = branch_line
	else:
		branch_line.default_color = HIGHLIGHT_INACTIVE_COLOR
		_active_highlight_line2 = straight_line

	_active_highlight_line2.default_color = HIGHLIGHT_ACTIVE_COLOR
	


func _on_level_finished(message: String, is_win: bool) -> void:
	$GameHud.show_end_popup(is_win, message)
	
	
