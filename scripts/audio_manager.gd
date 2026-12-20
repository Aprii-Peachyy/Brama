extends Node

@export var sfx_hit: AudioStream
@export var sfx_die: AudioStream
@export var sfx_gate: AudioStream
@export var sfx_gameover: AudioStream
@export var sfx_lock: AudioStream

func play_at(stream: AudioStream, pos: Vector3) -> void:
	if stream == null:
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.unit_size = 4.0
	add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.play()

func play_ui(stream: AudioStream) -> void:
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
