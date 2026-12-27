extends Node2D


@onready var game_hud: CanvasLayer = $GameHud
@onready var incoming_indicator: IncomingTrainIndicator = $IncomingTrainIndicator

var _active_highlight_line: Line2D = null
var _pulse_time: float = 0.0

const HIGHLIGHT_ACTIVE_COLOR := Color(0.0, 0.95, 1.0, 0.85)
const HIGHLIGHT_INACTIVE_COLOR := Color(0.0, 0.0, 0.0, 0.0)

const HIGHLIGHT_RADIUS := 200.0
const HIGHLIGHT_WIDTH := 6.0

var _active_highlights: Array[Line2D] = []
var _switch_straight: Array[Line2D] = []
var _switch_branch: Array[Line2D] = []

func _ready() -> void:
	for path in [$EntryPath, $StraightPath, $BranchPath]:
		TrackPainter.build(path)
	add_child(Scenery.new())
	
	for path in [$EntryPath, $StraightPath, $BranchPath]:
		path.get_node("Line2D").visible = false
		
	_switch_straight = _create_rail_highlights($StraightPath, $TrackSwitch.global_position)
	_switch_branch = _create_rail_highlights($BranchPath, $TrackSwitch.global_position)
	
	$TrackSwitch.switched.connect(_on_switch_changed)
	_on_switch_changed($TrackSwitch.is_branching)

	var train: Train = $EntryPath/Train
	train.level_completed.connect(_on_level_finished.bind(true))
	train.level_failed.connect(_on_level_finished.bind(false))
	
	game_hud.setup_goals([train])
	incoming_indicator.start_warning(3.0)
	
	_run_intro()

func _run_intro() -> void:
	var track_switch: TrackSwitch = $TrackSwitch
	var rail_signal: RailSignal = $RailSignal
	track_switch.input_pickable = false
	rail_signal.input_pickable = false

	await game_hud.tell_story([
		"Szervusz ifjú Tanonc! Most megtanulhatod, hogyan működik a vasút világa és hogyan működnek a vasúti rendszerek!"
	])
	incoming_indicator.start_warning(3.0)

	game_hud.dialog.say("Meg is érkezett a vonat. Szeretnénk, ha az állomáshoz érkezne, amihez a váltót át kell állítanod egyenes irányba.")
	track_switch.input_pickable = true
	var hint := ClickHint.attach(track_switch, self)
	await track_switch.switched
	hint.remove()
	track_switch.input_pickable = false

	game_hud.dialog.say("Ügyes vagy! Még nem vagyunk készen.")
	rail_signal.input_pickable = true
	hint = ClickHint.attach(rail_signal, self)
	await rail_signal.state_changed
	hint.remove()
	rail_signal.input_pickable = false

	game_hud.dialog.say("Remek! Sikerült átállítanod, de még a jelzőt zöldre, szabadra kell állítanod, hogy elindulhasson a vonat!")

func _process(delta: float) -> void:
	_pulse_time += delta * 3.0
	var alpha := lerpf(0.55, 0.95, (sin(_pulse_time) + 1.0) * 0.5)
	var c := HIGHLIGHT_ACTIVE_COLOR
	c.a = alpha
	for line in _active_highlights:
		line.default_color = c

func _on_switch_changed(is_branching: bool) -> void:
	for line in _switch_straight:
		line.default_color = HIGHLIGHT_INACTIVE_COLOR
	for line in _switch_branch:
		line.default_color = HIGHLIGHT_INACTIVE_COLOR

	_active_highlights = _switch_branch if is_branching else _switch_straight
	for line in _active_highlights:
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
	
	
