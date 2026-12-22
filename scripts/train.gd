class_name Train
extends PathFollow2D

@export var train_texture: Texture2D

@export var assigned_signal: RailSignal
@export var assigned_switch: TrackSwitch
@export var assigned_goal: StationGoal

signal level_completed(message: String)
signal level_failed(reason: String)

@export var speed: float = 120.0
var is_stopped: bool = false
var current_signal: RailSignal = null

func _ready() -> void:
	add_to_group("trains")
	if train_texture != null:
		$Sprite2D.texture = train_texture
	$SensorArea.area_entered.connect(_on_area_entered)
	$SensorArea.area_exited.connect(_on_area_exited)


func _process(delta: float) -> void:
	for other in get_tree().get_nodes_in_group("trains"):
		if other != self and global_position.distance_to(other.global_position) < 130.0:
			is_stopped = true
			level_failed.emit("A két vonat összeütközött!")
			return
		
	if current_signal != null:
		is_stopped = not current_signal.is_green

	if is_stopped:
		return

	progress += speed * delta

func _on_area_entered(area: Area2D) -> void:
	if area is RailSignal:
		current_signal = area
		if not area.is_green:
			is_stopped = true
	elif area is TrackSwitch and (assigned_switch == null or area == assigned_switch):
		var next_path: Path2D = area.get_active_path()
		if next_path != null:
			call_deferred("_switch_to_path", next_path)
	elif area is RailBarrier:
		if not area.is_closed:
			is_stopped = true
			level_failed.emit("sorompó nyitva az átjáróban")
	elif area is StationGoal:
		is_stopped = true
		var correct: bool = area == assigned_goal if assigned_goal != null else area.is_correct_destination
		if correct:
			remove_from_group("trains")
			set_process(false)
			level_completed.emit("vonat megérkezett: " + area.station_name)
		else:
			level_failed.emit("rossz vágány")

func _on_area_exited(area: Area2D) -> void:
	if area == current_signal:
		current_signal = null
		
func _switch_to_path(next_path: Path2D) -> void:
	var current_global_pos: Vector2 = global_position
	reparent(next_path, false)
	var local_pos: Vector2 = next_path.to_local(current_global_pos)
	progress = next_path.curve.get_closest_offset(local_pos)
