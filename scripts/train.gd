class_name Train
extends PathFollow2D

@export var train_texture: Texture2D

@export var assigned_signal: RailSignal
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
		$Sprite2D.scale = Vector2.ONE * 0.05 * (2688.0 / train_texture.get_width())
	$SensorArea.area_entered.connect(_on_area_entered)
	$SensorArea.area_exited.connect(_on_area_exited)


func _process(delta: float) -> void:
	var leftward := cos(rotation) < 0.0
	$Sprite2D.flip_v = leftward
	$Sprite2D.position.y = 18.0 if leftward else -18.0
	for other in get_tree().get_nodes_in_group("trains"):
		if other != self and global_position.distance_to(other.global_position) < 130.0:
			is_stopped = true
			level_failed.emit("A két vonat összeütközött!")
			return
		
	if current_signal != null:
		is_stopped = not current_signal.is_green

	if is_stopped:
		return
		
	var previous_progress := progress
	progress += speed * delta
	_check_switches(previous_progress)
	
func _check_switches(previous_progress: float) -> void:
	var path := get_parent() as Path2D
	for track_switch: TrackSwitch in get_tree().get_nodes_in_group("switches"):
		var junction: Vector2 = track_switch.get_junction_position()
		var local_junction := path.to_local(junction)
		var offset := path.curve.get_closest_offset(local_junction)
		if path.curve.sample_baked(offset).distance_to(local_junction) > 5.0:
			continue
		if previous_progress < offset - 1.0 and progress >= offset - 1.0:
			var next_path: Path2D = track_switch.get_active_path()
			if next_path != null and next_path != path:
				_switch_to_path(next_path, junction, maxf(progress - offset, 0.0))
			return

func _on_area_entered(area: Area2D) -> void:
	if area is RailSignal:
		current_signal = area
		if not area.is_green:
			is_stopped = true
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
		
func _switch_to_path(next_path: Path2D, junction: Vector2, overshoot: float) -> void:
	reparent(next_path, false)
	progress = next_path.curve.get_closest_offset(next_path.to_local(junction)) + overshoot
