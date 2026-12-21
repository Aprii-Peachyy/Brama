class_name GameManager
extends Node

signal score_changed(score: int)
signal game_over(final_score: int)

@export var gate: Node3D
@export var spawner: Node3D
@export var audio: Node
@export var auto_restart_delay: float = 10.0


var score := 0
var wave := 1
var is_over := false
var _popup_tween: Tween
var event_points := 1.0
var event_bonus_souls: Array[SoulData] = []
var event_bonus_mult := 1.0

func _ready() -> void:
	add_to_group("game_manager")
	gate.lock_broken.connect(_on_lock_broken)
	gate.lives_changed.connect(_on_lives_changed)
	gate.gate_breached.connect(_on_gate_breached)
	gate.soul_reached.connect(_on_soul_reached)
	spawner.wave_changed.connect(_on_wave_changed)
	await get_tree().create_timer(0.3).timeout   # даємо HUD створитися
	_refresh()

func _process(_delta: float) -> void:
	if is_over:
		return
	var bar := _find("WaveProgress") as ProgressBar
	if bar:
		bar.value = spawner.wave_progress()

func _hud() -> Node:
	return get_tree().get_first_node_in_group("hud")

func _find(node_name: String) -> Node:
	var h := _hud()
	if h == null:
		return null
	return h.find_child(node_name, true, false)

func _text(label_name: String, t: String) -> void:
	var l := _find(label_name) as Label
	if l:
		l.text = t

func _popup(t: String, color: Color) -> void:
	var l := _find("PopupLabel") as Label
	if l == null:
		return
	l.text = t
	l.modulate = Color(color, 1.0)
	if _popup_tween:
		_popup_tween.kill()
	_popup_tween = create_tween()
	_popup_tween.tween_interval(0.8)
	_popup_tween.tween_property(l, "modulate:a", 0.0, 0.7)

func _roman(n: int) -> String:
	var vals := [50, 40, 10, 9, 5, 4, 1]
	var syms := ["L", "XL", "X", "IX", "V", "IV", "I"]
	var res := ""
	for i in vals.size():
		while n >= vals[i]:
			res += syms[i]
			n -= vals[i]
	return res

func _play_at(stream_name: String, pos: Vector3) -> void:
	if audio and audio.get(stream_name):
		audio.play_at(audio.get(stream_name), pos)

func _play_ui(stream_name: String) -> void:
	if audio and audio.get(stream_name):
		audio.play_ui(audio.get(stream_name))

func on_soul_slashed(soul: Soul) -> void:
	if is_over:
		return
	_play_at("sfx_die", soul.global_position)
	var pts := int(soul.data.points * soul.points_mult) + soul.bonus_points
	if pts > 0:
		var m := event_points
		if event_bonus_souls.has(soul.data):
			m *= event_bonus_mult
		pts = int(pts * m)
	score = maxi(score + pts, 0)
	if soul.data.is_pure():
		gate.lose_life()
		if not is_over:
			_popup("Невинну душу вбито!\nБрама: %d" % gate.lives, Color(1.0, 0.1, 0.1))
	_refresh()

func _on_soul_reached(soul) -> void:
	if is_over:
		return
	if not soul.data.is_pure():
		_play_at("sfx_gate", soul.global_position)
		_popup("Грішник проник у браму!\nБрама: %d" % gate.lives, Color(1.0, 0.1, 0.1))

func _on_wave_changed(w: int) -> void:
	wave = w
	_refresh()

func _on_gate_breached() -> void:
	if is_over:
		return
	is_over = true
	_play_ui("sfx_gameover")
	spawner.stop()
	for s in get_tree().get_nodes_in_group("souls"):
		s.queue_free()
	_text("PopupLabel", "")
	_text("MessageLabel", "КІНЕЦЬ ГРИ\n%d\nКнопка контролера або R" % score)
	game_over.emit(score)
	await get_tree().create_timer(auto_restart_delay).timeout
	restart()

func _on_lives_changed(l: int) -> void:
	var bar := _find("GateBar") as ProgressBar
	if bar:
		bar.max_value = gate.max_lives
		bar.value = l
	_text("LivesLabel", str(l))

func _refresh() -> void:
	score_changed.emit(score)
	_text("ScoreLabel", str(score))
	_text("WaveLabel", _roman(wave))

func restart() -> void:
	get_tree().reload_current_scene()

func _unhandled_input(event: InputEvent) -> void:
	if is_over and event is InputEventKey and event.pressed and event.keycode == KEY_R:
		restart()

func _on_lock_broken(pos: Vector3) -> void:
	_play_at("sfx_lock", pos)
