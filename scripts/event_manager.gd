class_name EventManager
extends Node

signal event_started(ev: GameEvent)
signal event_ended(ev: GameEvent)

@export var first_event: GameEvent
@export var events: Array[GameEvent] = []
@export var spawner: Node3D
@export var manager: GameManager
@export var environment: WorldEnvironment
@export var sun: DirectionalLight3D

var current: GameEvent
var _last: GameEvent
var _tint_now := Color.WHITE
var _sat_now := 1.0
var _from_tint := Color.WHITE
var _from_sat := 1.0
var _to_tint := Color.WHITE
var _to_sat := 1.0
var _tween: Tween
var _announce_tween: Tween
var _end_timer: Timer

var _base_fog := Color.WHITE
var _base_sun := Color.WHITE
var _sky: ProceduralSkyMaterial
var _base_sky := {}

func _ready() -> void:
	_end_timer = Timer.new()
	_end_timer.one_shot = true
	add_child(_end_timer)
	_end_timer.timeout.connect(end_event)

	spawner.wave_changed.connect(_on_wave_changed)
	manager.game_over.connect(_on_game_over)
	if environment and environment.environment:
		var env := environment.environment
		_base_fog = env.fog_light_color
		if env.sky and env.sky.sky_material is ProceduralSkyMaterial:
			_sky = env.sky.sky_material
			_base_sky = {
				"top": _sky.sky_top_color,
				"horizon": _sky.sky_horizon_color,
				"ground_h": _sky.ground_horizon_color,
				"ground_b": _sky.ground_bottom_color,
			}
	if sun:
		_base_sun = sun.light_color
	_apply(0.0)

func _exit_tree() -> void:
	_from_tint = Color.WHITE
	_to_tint = Color.WHITE
	_from_sat = 1.0
	_to_sat = 1.0
	_apply(1.0)

func _on_wave_changed(w: int) -> void:
	end_event()
	if w == 1 and first_event:
		start_event(first_event)
		return
	var options: Array[GameEvent] = []
	for e in events:
		if e.min_wave <= w:
			options.append(e)
	if options.size() > 1 and _last in options:
		options.erase(_last)
	if options.is_empty():
		return
	start_event(_pick_weighted(options))

func _pick_weighted(options: Array[GameEvent]) -> GameEvent:
	var total := 0.0
	for e in options:
		total += maxf(e.weight, 0.0)
	var r := randf() * total
	for e in options:
		r -= maxf(e.weight, 0.0)
		if r <= 0.0:
			return e
	return options[0]

func start_event(ev: GameEvent) -> void:
	current = ev
	_last = ev
	spawner.set_event(ev)
	manager.event_points = ev.points_mult
	manager.event_bonus_souls = ev.bonus_souls
	manager.event_bonus_mult = ev.bonus_mult
	_grade_to(ev.tint, ev.saturation)
	_show_banner(ev)
	_announce(ev)
	if ev.duration > 0.0:
		_end_timer.start(ev.duration)
	event_started.emit(ev)

func end_event() -> void:
	if current == null:
		return
	_end_timer.stop()
	var ev := current
	current = null
	spawner.clear_event()
	manager.event_points = 1.0
	manager.event_bonus_souls = []
	manager.event_bonus_mult = 1.0
	_grade_to(Color.WHITE, 1.0)
	_clear_banner()
	event_ended.emit(ev)

func _on_game_over(_final_score: int) -> void:
	end_event()

func _announce(ev: GameEvent) -> void:
	await get_tree().create_timer(0.6).timeout
	if current != ev or manager.is_over:
		return
	var l := _hud_find("EventPopup") as Label
	if l == null:
		return
	var desc := ev.description if ev.description != "" else _auto_description(ev)
	l.text = ev.display_name + ("\n" + desc if desc != "" else "")
	l.modulate = Color(ev.banner_color, 0.0)
	if _announce_tween:
		_announce_tween.kill()
	_announce_tween = create_tween()
	_announce_tween.tween_property(l, "modulate:a", 1.0, 0.4)
	_announce_tween.tween_interval(3.0)
	_announce_tween.tween_property(l, "modulate:a", 0.0, 1.0)

func _auto_description(ev: GameEvent) -> String:
	var parts: Array[String] = []
	if not is_equal_approx(ev.speed_mult, 1.0):
		parts.append("Швидкість душ ×%.1f" % ev.speed_mult)
	if not is_equal_approx(ev.spawn_rate_mult, 1.0):
		parts.append("Частота появи ×%.1f" % ev.spawn_rate_mult)
	if not is_equal_approx(ev.points_mult, 1.0):
		parts.append("Очки ×%.1f" % ev.points_mult)
	if not ev.boosted_souls.is_empty():
		var names: Array[String] = []
		for s in ev.boosted_souls:
			names.append(s.display_name)
		parts.append("Частіше: " + ", ".join(names))
	if not ev.only_souls.is_empty():
		var names2: Array[String] = []
		for s in ev.only_souls:
			names2.append(s.display_name)
		parts.append("Лише: " + ", ".join(names2))
	return "\n".join(parts)

func _grade_to(tint: Color, sat: float) -> void:
	_from_tint = _tint_now
	_from_sat = _sat_now
	_to_tint = tint
	_to_sat = sat
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_apply, 0.0, 1.0, 1.0)

func _graded(base: Color) -> Color:
	var c := base
	c.s *= _sat_now
	return c * _tint_now

func _apply(t: float) -> void:
	_tint_now = _from_tint.lerp(_to_tint, t)
	_sat_now = lerpf(_from_sat, _to_sat, t)
	RenderingServer.global_shader_parameter_set("event_tint", _tint_now)
	RenderingServer.global_shader_parameter_set("event_saturation", _sat_now)
	if environment and environment.environment:
		environment.environment.fog_light_color = _graded(_base_fog)
	if sun:
		sun.light_color = _graded(_base_sun)
	if _sky:
		_sky.sky_top_color = _graded(_base_sky["top"])
		_sky.sky_horizon_color = _graded(_base_sky["horizon"])
		_sky.ground_horizon_color = _graded(_base_sky["ground_h"])
		_sky.ground_bottom_color = _graded(_base_sky["ground_b"])

func _hud_find(node_name: String) -> Node:
	var h := get_tree().get_first_node_in_group("hud")
	if h == null:
		return null
	return h.find_child(node_name, true, false)

func _show_banner(ev: GameEvent) -> void:
	var l := _hud_find("EventLabel") as Label
	if l == null:
		await get_tree().create_timer(0.5).timeout
		if current != ev:
			return
		l = _hud_find("EventLabel") as Label
	if l:
		l.text = ev.display_name
		l.modulate = ev.banner_color

func _clear_banner() -> void:
	var l := _hud_find("EventLabel") as Label
	if l:
		l.text = ""
