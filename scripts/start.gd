extends Control

const INTRO_PATH := "res://scenes/intro.tscn"
const GAME_PATH := "res://scenes/Main.tscn"

func _ready() -> void:
	var play := _btn("PlayButton")
	var how := _btn("HowButton")
	var quit := _btn("QuitButton")
	if play == null or how == null or quit == null:
		return
	play.pressed.connect(_on_play)
	how.pressed.connect(_on_how)
	quit.pressed.connect(_on_quit)
	play.grab_focus()

func _btn(node_name: String) -> Button:
	var b := find_child(node_name, true, false) as Button
	if b == null:
		push_error("start.gd: не знайдено кнопку '%s'. Перевір назву вузла." % node_name)
	return b

func _on_play() -> void:
	if Engine.has_meta("intro_seen"):
		get_tree().change_scene_to_file(GAME_PATH)
	else:
		get_tree().change_scene_to_file(INTRO_PATH)

func _on_how() -> void:
	Engine.set_meta("intro_from_menu", true)
	get_tree().change_scene_to_file(INTRO_PATH)

func _on_quit() -> void:
	get_tree().quit()
