class_name MovementStrategy
extends Resource

func get_velocity(soul: Soul, base_dir: Vector3) -> Vector3:
	return base_dir * soul.data.speed
