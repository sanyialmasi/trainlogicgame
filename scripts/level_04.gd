extends "res://scripts/level_01.gd"

const TOP_Y := 600.0
const BOTTOM_Y := 820.0
const SWITCH_X := 1250.0
const START_X := -150.0
const END_X := 3800.0

var _diesel: Train
var _electric: Train
var _diesel_consist: TrainConsist
var _electric_consist: TrainConsist
var _electric_badge: GoalBadge
var _encyclopedia_read: bool = false
var _electric_started: bool = false
var _signal_reset: bool = false
var _arrived: int = 0
var _ended: bool = false

func _ready() -> void:
	_build_tracks()
	_build_trains()
	add_child(Catenary.create(TOP_Y))
	_add_encyclopedia_pages()

	$TrackSwitch.is_branching = false
	$TrackSwitch.update_visuals()
	_switch_straight = _create_rail_highlights($StraightPath, $TrackSwitch.global_position)
	_switch_branch = _create_rail_highlights($BranchPath, $TrackSwitch.global_position)
	$TrackSwitch.switched.connect(_on_switch_changed)
	_on_switch_changed($TrackSwitch.is_branching)

	game_hud.setup_goals([_diesel, _electric])
	for child in get_children():
		if child is GoalBadge and child.target == _electric:
			_electric_badge = child
			_electric_badge.visible = false
	_run_story()

func _build_tracks() -> void:
	_set_curve($EntryPath, [Vector2(START_X, TOP_Y), Vector2(SWITCH_X, TOP_Y)])
	_set_curve($StraightPath, [Vector2(SWITCH_X, TOP_Y), Vector2(END_X, TOP_Y)])
	var branch := Curve2D.new()
	var handle := Vector2(230, 0)
	branch.add_point(Vector2(SWITCH_X, TOP_Y), Vector2.ZERO, handle)
	branch.add_point(Vector2(SWITCH_X + 500, BOTTOM_Y), -handle, Vector2.ZERO)
	branch.add_point(Vector2(END_X, BOTTOM_Y))
	$BranchPath.position = Vector2.ZERO
	$BranchPath.curve = branch
	for path in [$EntryPath, $StraightPath, $BranchPath]:
		TrackPainter.build(path)
		path.get_node("Line2D").visible = false
	add_child(Scenery.new())

func _set_curve(path: Path2D, points: Array) -> void:
	var curve := Curve2D.new()
	for point in points:
		curve.add_point(point)
	path.position = Vector2.ZERO
	path.curve = curve

func _build_trains() -> void:
	_diesel = $EntryPath/Train
	_electric = $EntryPath/Train2
	_diesel.assigned_goal = $ExitGoal
	_electric.assigned_goal = $StationGoal
	_diesel.set_meta("title", "M41")
	_diesel.set_meta("electric", false)
	_electric.set_meta("title", "V43")
	_electric.set_meta("electric", true)
	$ExitGoal.set_meta("electric", false)
	$StationGoal.set_meta("electric", true)

	for train in [_diesel, _electric]:
		train.progress = 0.0
		train.level_completed.connect(_on_train_arrived)
		train.level_failed.connect(_on_failed)

	_diesel_consist = TrainConsist.create(_diesel, [TrainConsist.M41, TrainConsist.KOCSI_KEK, TrainConsist.KOCSI_START])
	_electric_consist = TrainConsist.create(_electric, [TrainConsist.V43, TrainConsist.KOCSI_IC, TrainConsist.KOCSI_IC])
	add_child(_diesel_consist)
	add_child(_electric_consist)

	_electric.remove_from_group("trains")
	_electric.set_process(false)
	_electric_consist.visible = false

func _add_encyclopedia_pages() -> void:
	var tabs: TabContainer = game_hud.get_node("Control/EncyclopediaPopup/PanelContainer/MarginContainer/VBoxContainer/TabContainer2")
	tabs.custom_minimum_size = Vector2(900, 320)
	var first_new := tabs.get_tab_count()
	_add_page(tabs, "FLIRT", TrainConsist.FLIRT_ELEJE,
		"Flirt leírás")
	_add_page(tabs, "M41", TrainConsist.M41,
		"M41 leírás")
	_add_page(tabs, "V43", TrainConsist.V43,
		"V43 leírás")
	tabs.current_tab = first_new

func _add_page(tabs: TabContainer, title: String, unit: Array, text: String) -> void:
	var page := MarginContainer.new()
	page.name = title
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	page.add_child(row)

	var atlas := AtlasTexture.new()
	atlas.atlas = load(TrainConsist.FOLDER + unit[0])
	var ratio: float = atlas.atlas.get_width() / TrainConsist.SOURCE_WIDTH
	atlas.region = Rect2(unit[1] * ratio, 250 * ratio, (unit[2] - unit[1]) * ratio, 950 * ratio)
	var picture := TextureRect.new()
	picture.texture = atlas
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(360, 160)
	row.add_child(picture)

	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(460, 0)
	label.add_theme_font_size_override("font_size", 24)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	tabs.add_child(page)

func _run_story() -> void:
	var track_switch: TrackSwitch = $TrackSwitch
	var rail_signal: RailSignal = $RailSignal
	track_switch.input_pickable = false
	rail_signal.input_pickable = false

	await game_hud.tell_story([
		"Történet1",
		"Történet2",
	])

	game_hud.dialog.say("Vasúti Tudástár")
	var button: Button = game_hud.get_node("Control/BottomRightBar/EncyclopediaButton")
	await button.pressed
	await game_hud.encyclopedia_popup.visibility_changed
	_encyclopedia_read = true

	track_switch.input_pickable = true
	rail_signal.input_pickable = true
	game_hud.dialog.say("Történet1")
	incoming_indicator.start_warning(3.0)

func _process(delta: float) -> void:
	super(delta)
	_diesel.set_process(_encyclopedia_read and _diesel.is_in_group("trains"))
	if _ended:
		return

	var diesel_x: float = to_local(_diesel.global_position).x
	if not _signal_reset and diesel_x > $RailSignal.position.x + 650.0:
		_signal_reset = true
		$RailSignal.is_green = false
		$RailSignal.update_visuals()
	if not _electric_started and diesel_x > SWITCH_X + 600.0:
		_start_electric()

	if _electric_started and _electric.get_parent() == $BranchPath and _electric.progress > 420.0:
		_power_failure()

func _start_electric() -> void:
	_electric_started = true
	game_hud.dialog.say("Történet1")
	incoming_indicator.start_warning(3.0)
	_electric_consist.visible = true
	_electric_badge.visible = true
	_electric.add_to_group("trains")
	_electric.set_process(true)

func _power_failure() -> void:
	_ended = true
	_electric.set_process(false)
	_electric.remove_from_group("trains")
	var warning := PowerIcon.new(true)
	warning.size = Vector2(90, 90)
	warning.z_index = 30
	warning.position = to_local(_electric.global_position) + Vector2(-45, -200)
	warning.draw.connect(func(): PowerIcon.paint(warning, warning.size / 2.0, 36.0, true))
	add_child(warning)
	var tween := create_tween().set_loops(4)
	tween.tween_property(warning, "modulate:a", 0.2, 0.25)
	tween.tween_property(warning, "modulate:a", 1.0, 0.25)
	game_hud.dialog.say("Történet1")
	await tween.finished
	game_hud.show_end_popup(false, "Történet1")

func _on_train_arrived(_message: String) -> void:
	_arrived += 1
	if _arrived == 2 and not _ended:
		_ended = true
		game_hud.show_end_popup(true, "Történet1")

func _on_failed(message: String) -> void:
	if _ended:
		return
	_ended = true
	if message == "rossz vágány":
		message = "Ez a vonat rossz helyre ment."
	game_hud.show_end_popup(false, message)
