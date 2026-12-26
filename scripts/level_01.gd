extends Node2D


@onready var game_hud: CanvasLayer = $GameHud
@onready var incoming_indicator: IncomingTrainIndicator = $IncomingTrainIndicator

var _active_highlight_line: Line2D = null
var _pulse_time: float = 0.0

const HIGHLIGHT_ACTIVE_COLOR := Color(0.0, 0.95, 1.0, 0.85)
const HIGHLIGHT_INACTIVE_COLOR := Color(0.0, 0.0, 0.0, 0.0)

func _ready() -> void:
	for path in [$EntryPath, $StraightPath, $BranchPath]:
		TrackPainter.build(path)
	add_child(Scenery.new())
	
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
	if _active_highlight_line != null:
		_pulse_time += delta * 3.0
		var alpha := lerpf(0.55, 0.95, (sin(_pulse_time) + 1.0) * 0.5)
		var c := HIGHLIGHT_ACTIVE_COLOR
		c.a = alpha
		_active_highlight_line.default_color = c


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
			

func _on_switch_changed(is_branching: bool) -> void:
	var straight_line: Line2D = $StraightPath/Line2D
	var branch_line: Line2D = $BranchPath/Line2D
	
	if is_branching:
		straight_line.default_color = HIGHLIGHT_INACTIVE_COLOR
		_active_highlight_line = branch_line
	else:
		branch_line.default_color = HIGHLIGHT_INACTIVE_COLOR
		_active_highlight_line = straight_line
	
	_pulse_time = 0.0
	_active_highlight_line.default_color = HIGHLIGHT_ACTIVE_COLOR
	

func _on_level_finished(message: String, is_win: bool) -> void:
	$GameHud.show_end_popup(is_win, message)
	
	
