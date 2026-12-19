extends Node3D

@export var distance: float = 2.5
@export var height_offset: float = 0.4
@export var follow_speed: float = 3.0

func _ready() -> void:
	top_level = true

func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var cam_t := cam.global_transform
	var fwd := -cam_t.basis.z
	fwd.y = 0.0
	if fwd.length() < 0.01:
		return
	fwd = fwd.normalized()
	var yaw := atan2(-fwd.x, -fwd.z)
	var target := cam_t.origin + fwd * distance + Vector3(0.0, height_offset, 0.0)
	global_position = global_position.lerp(target, follow_speed * delta)
	rotation.y = lerp_angle(rotation.y, yaw, follow_speed * delta)
