class_name Sword
extends Area3D

enum SwordType { KARA, MUKA }

@export var sword_type: SwordType = SwordType.KARA
@export var min_hit_speed: float = 1.0
@export var model_scene: PackedScene
@export var tip: Marker3D

const HIT_LOCKOUT_MS := 500

var velocity := Vector3.ZERO
var _prev_pos := Vector3.ZERO
var _last_hit := {}

func _ready() -> void:
	if model_scene:
		var model := model_scene.instantiate()
		$ModelHolder.add_child(model)
	_prev_pos = tip.global_position

func _physics_process(delta: float) -> void:
	var tip_pos := tip.global_position
	velocity = (tip_pos - _prev_pos) / delta
	_prev_pos = tip_pos

	if velocity.length() < min_hit_speed:
		return
	var now := Time.get_ticks_msec()
	for area in get_overlapping_areas():
		area.hit(sword_type, velocity)
		var ctrl := get_parent() as XRController3D
		if ctrl:
			ctrl.trigger_haptic_pulse("haptic", 0.0, 0.8, 0.1, 0.0)
		if not area.has_method("hit"):
			continue
		if now - _last_hit.get(area, -100000) < HIT_LOCKOUT_MS:
			continue
		_last_hit[area] = now
		area.hit(sword_type, velocity)
