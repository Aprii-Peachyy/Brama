extends Node3D

signal gate_breached
signal soul_reached(soul)
signal lives_changed(lives: int)
signal lock_broken(pos: Vector3)

@export var zone: Area3D
@export var label: Label3D
@export var max_lives: int = 5
@export var lock_area_center: Vector3 = Vector3(0, 2.0, -0.8)   # де відбувається вибух
@export var lock_area_size: Vector3 = Vector3(4.0, 2.4, 0.1)
@export var burst_color: Color = Color(1.0, 0.8, 0.3)

var lives: int

func _ready() -> void:
	if zone == null:
		zone = find_child("GateZone", true, false)
	if label == null:
		label = find_child("LivesLabel", true, false)
	lives = max_lives
	_update_label()
	zone.area_entered.connect(_on_zone_entered)

func lose_life() -> void:
	if lives <= 0:
		return
	lives -= 1
	var p := lock_area_center + Vector3(
		randf_range(-0.5, 0.5) * lock_area_size.x,
		randf_range(-0.5, 0.5) * lock_area_size.y,
		randf_range(-0.5, 0.5) * lock_area_size.z)
	_burst(p)
	lock_broken.emit(to_global(p))
	_update_label()
	if lives <= 0:
		gate_breached.emit()

func _burst(local_pos: Vector3) -> void:
	var holder := Node3D.new()
	add_child(holder)
	holder.position = local_pos

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = burst_color
	var shard := SphereMesh.new()
	shard.radius = 0.025
	shard.height = 0.05
	shard.material = mat

	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 180.0
	pm.initial_velocity_min = 1.5
	pm.initial_velocity_max = 3.5
	pm.gravity = Vector3(0, -6, 0)

	var p := GPUParticles3D.new()
	p.amount = 36
	p.lifetime = 0.9
	p.one_shot = true
	p.explosiveness = 1.0
	p.process_material = pm
	p.draw_pass_1 = shard
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(p)
	p.emitting = true

	var l := OmniLight3D.new()
	l.light_color = burst_color
	l.light_energy = 4.0
	l.omni_range = 2.5
	holder.add_child(l)
	create_tween().tween_property(l, "light_energy", 0.0, 0.35)

	get_tree().create_timer(p.lifetime + 0.2).timeout.connect(holder.queue_free)

func _on_zone_entered(area: Area3D) -> void:
	if area is Soul:
		if not area.data.is_pure():
			lose_life()
		area.queue_free()
		soul_reached.emit(area)

func _update_label() -> void:
	if label != null:
		label.text = "Брама: %d" % lives
	lives_changed.emit(lives)
