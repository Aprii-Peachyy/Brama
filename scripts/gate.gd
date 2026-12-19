extends Node3D

@export var zone: Area3D
@export var label: Label3D
@export var max_lives: int = 5

signal gate_breached
signal soul_reached(soul)
signal lives_changed(lives: int)

var lives: int

func _ready() -> void:
	if zone == null:
		zone = find_child("GateZone", true, false)
	if label == null:
		label = find_child("GateLabel", true, false)
	lives = max_lives
	_update_label()
	zone.area_entered.connect(_on_zone_entered)

func _on_zone_entered(area: Area3D) -> void:
	if area is Soul:
		soul_reached.emit(area)
		if not area.data.is_pure():
			lives -= 1
			_update_label()
			if lives <= 0:
				gate_breached.emit()
		area.queue_free()

func _update_label() -> void:
	if label != null:
		label.text = "Брама: %d" % lives
	lives_changed.emit(lives)
	
func lose_life() -> void:
	lives -= 1
	_update_label()
	if lives <= 0:
		gate_breached.emit()
