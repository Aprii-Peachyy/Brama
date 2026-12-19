class_name GameManager
extends Node

signal score_changed(score: int)
signal game_over(final_score: int)

@export var gate: Node3D
@export var spawner: Node3D
@export var audio: Node
@export var auto_restart_delay: float = 10.0   # через скільки секунд перезапуститись самому

var score := 0
var wave := 1
var is_over := false

func _ready() -> void:
	add_to_group("game_manager")
	gate.gate_breached.connect(_on_gate_breached)
	gate.lives_changed.connect(_on_lives_changed)
	gate.soul_reached.connect(_on_soul_reached)
	spawner.wave_changed.connect(_on_wave_changed)
	await get_tree().create_timer(0.3).timeout   # даємо HUD створитися
	_refresh()

func _hud() -> Node:
	return get_tree().get_first_node_in_group("hud")

func _text(label_name: String, t: String) -> void:
	var h := _hud()
	if h == null:
		return
	var l := h.find_child(label_name, true, false) as Label
	if l:
		l.text = t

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
	score = maxi(score + pts, 0)
	if soul.data.is_pure():
		gate.lose_life()
	_refresh()

func _on_soul_reached(soul) -> void:
	if not soul.data.is_pure():
		_play_at("sfx_gate", soul.global_position)

func _on_wave_changed(w: int) -> void:
	wave = w
	_refresh()

func _on_lives_changed(l: int) -> void:
	_text("LivesLabel", "Брама: %d" % l)

func _on_gate_breached() -> void:
	if is_over:
		return
	is_over = true
	_play_ui("sfx_gameover")
	spawner.stop()
	for s in get_tree().get_nodes_in_group("souls"):
		s.queue_free()
	_text("MessageLabel", "КІНЕЦЬ ГРИ\nОчки: %d\nКнопка контролера або R" % score)
	game_over.emit(score)
	await get_tree().create_timer(auto_restart_delay).timeout
	restart()

func _refresh() -> void:
	score_changed.emit(score)
	_text("ScoreLabel", "Очки: %d" % score)
	_text("WaveLabel", "Хвиля: %d" % wave)
	_text("LivesLabel", "Брама: %d" % gate.lives)

func _unhandled_input(event: InputEvent) -> void:
	if is_over and event is InputEventKey and event.pressed and event.keycode == KEY_R:
		restart()

func restart() -> void:
	get_tree().reload_current_scene()
