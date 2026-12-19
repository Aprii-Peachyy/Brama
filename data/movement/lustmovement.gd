class_name LustMovement
extends MovementStrategy

@export var min_stops: int = 3
@export var max_stops: int = 4
@export var pause_time: float = 1.0       # скільки душа стоїть на зупинці
@export var stop_zone_end: float = -1.0   # остання зупинка не ближче за цей z
@export var sway_x: float = 0.6           # наскільки вбік може зміститися
@export var min_y: float = 1.0
@export var max_y: float = 1.6
@export var shift_speed: float = 4.0      # як різко зміщується між зупинками

var _inited := false
var _stops: Array[float] = []
var _next := 0
var _pause_left := 0.0
var _target := Vector2.ZERO

func get_velocity(soul: Soul, base_dir: Vector3) -> Vector3:
	var pos := soul.global_position
	if not _inited:
		_init_stops(pos)

	# Зупинка
	if _pause_left > 0.0:
		_pause_left -= soul.get_physics_process_delta_time()
		if _pause_left <= 0.0:
			_target = Vector2(randf_range(-sway_x, sway_x), randf_range(min_y, max_y))
		return Vector3.ZERO

	# Дійшла до наступної зупинки
	if _next < _stops.size() and pos.z >= _stops[_next]:
		_next += 1
		_pause_left = pause_time
		return Vector3.ZERO

	# Рух уперед + зміщення до нової цілі
	var v := super.get_velocity(soul, base_dir)
	v.x += (_target.x - pos.x) * shift_speed
	v.y += (_target.y - pos.y) * shift_speed
	return v

func _init_stops(pos: Vector3) -> void:
	_inited = true
	_target = Vector2(pos.x, pos.y)
	var count := randi_range(min_stops, max_stops)
	for i in count:
		# рівномірно по шляху, з випадковим зсувом
		var t := (i + randf_range(0.2, 0.8)) / count
		_stops.append(lerpf(pos.z + 0.8, stop_zone_end, t))
