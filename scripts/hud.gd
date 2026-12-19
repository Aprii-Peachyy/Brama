extends Control

func _ready() -> void:
	print("HUD ready, лейблів: ", find_children("*", "Label", true, false).size())
	add_to_group("hud")
	var m := find_child("MessageLabel", true, false) as Label
	if m:
		m.text = ""
