extends Label3D

func _ready() -> void:
	get_parent().lives_changed.connect(_on_lives_changed)

func _on_lives_changed(lives: int) -> void:
	text = "Брама: %d" % lives
