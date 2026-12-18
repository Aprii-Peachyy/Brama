class_name Sword
extends Area3D

enum SwordType { KARA, MUKA }

@export var sword_type: SwordType = SwordType.KARA
@export var min_hit_speed: float = 2.5  # м/с
@export var tip: Marker3D
@export var model_scene: PackedScene

var velocity := Vector3.ZERO
var _prev_pos := Vector3.ZERO

func _ready() -> void:
	if model_scene:
		var model := model_scene.instantiate()
		$ModelHolder.add_child(model)
	_prev_pos = tip.global_position
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	var p := tip.global_position
	velocity = (p - _prev_pos) / delta
	_prev_pos = p

func _on_area_entered(area: Area3D) -> void:
	if area.has_method("hit") and velocity.length() >= min_hit_speed:
		area.hit(sword_type, velocity)
