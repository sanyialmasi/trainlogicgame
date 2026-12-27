extends "res://scripts/level_02.gd"

signal barriers_changed(is_closed: bool)

const TOP_Y := 560.0
const BOTTOM_Y := 900.0
const START_X := 2800.0
const END_X := -350.0

@onready var barrier_top: RailBarrier = $RailBarrierTop
@onready var barrier_bottom: RailBarrier = $RailBarrierBottom
var road := RoadCrossing.new()

func _ready() -> void:
	_set_track($TopPath, TOP_Y)
	_set_track($BottomPath, BOTTOM_Y)
	_set_crossover($MergePath, Vector2(1550, TOP_Y), Vector2(1100, BOTTOM_Y))
	_set_crossover($MergePath2, Vector2(2100, BOTTOM_Y), Vector2(1650, TOP_Y))
	$TopPath/Train1.progress = 0.0
	$BottomPath/Train2.progress = 0.0

	barrier_top.state_changed.connect(_on_barrier_changed.bind(barrier_bottom))
	barrier_bottom.state_changed.connect(_on_barrier_changed.bind(barrier_top))
	
	$StationGoal.z_index = 6
	barrier_top.get_node("Sprite2D").flip_h = true
	barrier_top.get_node("CollisionShape2D").position.x = 390.0
	
	super()
	road.barrier = barrier_top
	add_child(road)

func _set_track(path: Path2D, y: float) -> void:
	var curve := Curve2D.new()
	curve.add_point(Vector2(START_X, y))
	curve.add_point(Vector2(END_X, y))
	path.position = Vector2.ZERO
	path.curve = curve


func _set_crossover(path: Path2D, from: Vector2, to: Vector2) -> void:
	var handle := Vector2(230, 0)
	var curve := Curve2D.new()
	curve.add_point(from, Vector2.ZERO, -handle)
	curve.add_point(to, handle, Vector2.ZERO)
	curve.add_point(Vector2(END_X, to.y))
	path.position = Vector2.ZERO
	path.curve = curve

func _get_story() -> Array:
	return [
		"Történet1",
		"Történet2",
	]

func _after_story() -> void:
	game_hud.dialog.say("Sorompó szöveg")
	var hint := ClickHint.attach(barrier_top, self)
	await barriers_changed
	hint.remove()
	game_hud.dialog.say("Siker szöveg")


func _on_barrier_changed(is_closed: bool, other: RailBarrier) -> void:
	other.is_closed = is_closed
	other.update_visuals()
	barriers_changed.emit(is_closed)

func _process(delta: float) -> void:
	super(delta)
	if barrier_top.is_closed:
		return
	for train in get_tree().get_nodes_in_group("trains"):
		if road.is_on_crossing(to_local(train.global_position).x):
			_on_level_failed("A sorompó nyitva volt")
