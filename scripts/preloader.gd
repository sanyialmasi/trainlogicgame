extends Node

const FOLDERS: Array[String] = [
	"res://assets/textures/trains/",
	"res://assets/textures/objects/",
]

var _pending: Array[String] = []
var _cache: Array[Resource] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for folder in FOLDERS:
		for file in ResourceLoader.list_directory(folder):
			if file.ends_with(".png"):
				_pending.append(folder + file)
				ResourceLoader.load_threaded_request(folder + file)

func _process(_delta: float) -> void:
	for path in _pending.duplicate():
		var status := ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			_cache.append(ResourceLoader.load_threaded_get(path))
		_pending.erase(path)
	if _pending.is_empty():
		set_process(false)
