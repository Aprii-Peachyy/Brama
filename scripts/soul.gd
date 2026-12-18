class_name Soul
extends Area3D

@export var speed: float = 2.0
var direction := Vector3(0, 0, 1)  # до брами, позаду гравця
var _dead := false

@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var light: OmniLight3D = $OmniLight3D
@onready var col: CollisionShape3D = $CollisionShape3D
@onready var particles: GPUParticles3D = $GPUParticles3D

func _physics_process(delta: float) -> void:
	if _dead:
		return
	global_position += direction * speed * delta

func hit(sword_type: int, velocity: Vector3) -> void:
	if _dead:
		return
	_dead = true
	mesh.hide()
	light.hide()
	col.set_deferred("disabled", true)
	particles.restart()
	particles.emitting = true
	await get_tree().create_timer(particles.lifetime).timeout
	queue_free()
