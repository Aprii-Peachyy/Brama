extends Node3D

signal wave_changed(wave: int)

@export var wave_duration: float = 25.0     # скільки секунд триває хвиля
@export var min_spawn_interval: float = 0.7 # швидше за це спавн не стане
@export var interval_step: float = 0.1      # на скільки пришвидшується спавн за хвилю

var _wave_timer: Timer

@export var pool: Array[SoulData] = []
@export var manager: GameManager
@export var spawn_z: float = -12.0
@export_range(0.0, 1.0) var converge: float = 0.5
@export var spawn_interval: float = 1.5

var wave := 1
var _timer: Timer

func _ready() -> void:
	_timer = Timer.new()
	_timer.wait_time = spawn_interval
	_timer.autostart = true
	add_child(_timer)
	_timer.timeout.connect(_spawn)
	_wave_timer = Timer.new()
	_wave_timer.wait_time = wave_duration
	_wave_timer.autostart = true
	add_child(_wave_timer)
	_wave_timer.timeout.connect(_next_wave)
	wave_changed.emit(wave)

func _next_wave() -> void:
	wave += 1
	_timer.wait_time = maxf(min_spawn_interval, spawn_interval - interval_step * (wave - 1))
	wave_changed.emit(wave)

func stop() -> void:
	_timer.stop()
	_wave_timer.stop()

func _spawn() -> void:
	var data := SoulFactory.pick(pool, wave)
	if data == null:
		return
	var pos = _find_spawn_pos(data.lane)
	if pos == null:
		return
	var s := SoulFactory.create(data)
	s.spawn_z = spawn_z
	s.direction = (Vector3(pos.x * (1.0 - converge), pos.y, 0.0) - pos).normalized()
	s.slashed.connect(_on_soul_slashed)
	add_child(s)
	s.global_position = pos

func _find_spawn_pos(lane: int):
	for i in 8:
		var x: float
		match lane:
			SoulData.Lane.CENTER:
				x = randf_range(-0.6, 0.6)
			SoulData.Lane.SIDE:
				x = (1.0 if randf() < 0.5 else -1.0) * randf_range(1.5, 2.0)
			_:
				x = randf_range(-2.0, 2.0)
		var y := randf_range(1.0, 1.6)
		var free := true
		for c in get_children():
			if c is Soul and Vector2(c.global_position.x - x, c.global_position.y - y).length() < 0.8:
				free = false
				break
		if free:
			return Vector3(x, y, spawn_z)
	return null

func _on_soul_slashed(soul: Soul) -> void:
	manager.on_soul_slashed(soul)

func wave_progress() -> float:
	if _wave_timer == null or _wave_timer.is_stopped():
		return 0.0
	return 1.0 - _wave_timer.time_left / _wave_timer.wait_time
