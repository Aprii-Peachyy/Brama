extends Node3D

@export var soul_scene: PackedScene

func _ready() -> void:
	var t := Timer.new()
	t.wait_time = 1.5
	t.autostart = true
	add_child(t)
	t.timeout.connect(_spawn)

func _spawn() -> void:
	var s := soul_scene.instantiate()
	add_child(s)
	s.global_position = Vector3(randf_range(-0.5, 0.5), randf_range(1.0, 1.6), -6.0)
