extends Node2D


@onready var game_hud: CanvasLayer = $GameHud
@onready var incoming_top: IncomingTrainIndicator = $IncomingIndicatorTop
@onready var incoming_bottom: IncomingTrainIndicator = $IncomingIndicatorBottom

const HIGHLIGHT_ACTIVE_COLOR := Color(0.0, 0.95, 1.0, 0.85)
const HIGHLIGHT_INACTIVE_COLOR := Color(0.0, 0.0, 0.0, 0.0)

const HIGHLIGHT_RADIUS := 120.0 
const HIGHLIGHT_WIDTH := 6.0 

var _active_highlights_1: Array[Line2D] = []
var _active_highlights_2: Array[Line2D] = []
var _switch1_straight: Array[Line2D] = []
var _switch1_branch: Array[Line2D] = []
var _switch2_straight: Array[Line2D] = []
var _switch2_branch: Array[Line2D] = []


var _pulse_time: float = 0.0

var _total_trains: int = 2
var _finished_trains: int = 0
var _level_ended: bool = false

func _ready() -> void:
	for path in [$TopPath, $BottomPath, $MergePath, $MergePath2]:
		TrackPainter.build(path)
	add_child(Scenery.new())
	
	for path in [$TopPath, $BottomPath, $MergePath, $MergePath2]:
		path.get_node("Line2D").visible = false

	_switch1_straight = _create_rail_highlights($TopPath, $TrackSwitch.global_position)
	_switch1_branch = _create_rail_highlights($MergePath, $TrackSwitch.global_position)

	_switch2_straight = _create_rail_highlights($BottomPath, $TrackSwitch2.global_position)
	_switch2_branch = _create_rail_highlights($MergePath2, $TrackSwitch2.global_position)
	
	$TrackSwitch.switched.connect(_on_switch1_changed)
	_on_switch1_changed($TrackSwitch.is_branching)
	
	$TrackSwitch2.switched.connect(_on_switch2_changed)
	_on_switch2_changed($TrackSwitch2.is_branching)

	for train in [$TopPath/Train1, $BottomPath/Train2]:
		train.level_completed.connect(_on_single_train_completed)
		train.level_failed.connect(_on_level_failed)

	game_hud.setup_goals([$TopPath/Train1, $BottomPath/Train2])
	
	await game_hud.tell_story(_get_story())
	incoming_top.start_warning(3.0)
	incoming_bottom.start_warning(4.5)
	_after_story()
	
func _get_story() -> Array:
	return ["Történet1", "Történet2", "Történet3"]
	
func _after_story() -> void:
	pass
	
	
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

	for line in _active_highlights_1:
		line.default_color = c
	for line in _active_highlights_2:
		line.default_color = c


func _on_switch1_changed(is_branching: bool) -> void:
	for line in _switch1_straight:
		line.default_color = HIGHLIGHT_INACTIVE_COLOR
	for line in _switch1_branch:
		line.default_color = HIGHLIGHT_INACTIVE_COLOR

	_active_highlights_1 = _switch1_branch if is_branching else _switch1_straight
	for line in _active_highlights_1:
		line.default_color = HIGHLIGHT_ACTIVE_COLOR


func _on_switch2_changed(is_branching: bool) -> void:
	for line in _switch2_straight:
		line.default_color = HIGHLIGHT_INACTIVE_COLOR
	for line in _switch2_branch:
		line.default_color = HIGHLIGHT_INACTIVE_COLOR

	_active_highlights_2 = _switch2_branch if is_branching else _switch2_straight
	for line in _active_highlights_2:
		line.default_color = HIGHLIGHT_ACTIVE_COLOR
	
func _create_rail_highlights(path: Path2D, switch_global_pos: Vector2) -> Array[Line2D]:
	var lines: Array[Line2D] = []
	var curve := path.curve
	var length := curve.get_baked_length()

	for direction in [-1.0, 1.0]:
		var pts := PackedVector2Array()
		var distance := 0.0
		while distance <= length + 5.0:
			var d := minf(distance, length)
			var base_pos := curve.sample_baked(d)
			var world_pos := path.to_global(base_pos)

			if world_pos.distance_to(switch_global_pos) <= HIGHLIGHT_RADIUS:
				var rail_pos: Vector2 = base_pos + TrackPainter._side(curve, d) * 14.0 * direction + Vector2(0, -2)
				pts.append(rail_pos)
			distance += 5.0

		var line := Line2D.new()
		line.points = pts
		line.width = HIGHLIGHT_WIDTH
		line.z_index = 5 
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		line.antialiased = true
		line.default_color = HIGHLIGHT_INACTIVE_COLOR
		path.add_child(line)
		lines.append(line)

	return lines

func _on_level_finished(message: String, is_win: bool) -> void:
	$GameHud.show_end_popup(is_win, message)
