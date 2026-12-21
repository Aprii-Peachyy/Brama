extends Control

const GAME_PATH := "res://scenes/Main.tscn"
const START_PATH := "res://scenes/start.tscn"

const PAGES := [
	"Ти — охоронець брами раю.\n\nДуші виходять з туману й летять до воріт. Твоє завдання: протриматися якомога довше й набрати якомога більше очок.",
	"У твоїх руках два мечі.\n\nКара (правий) рубає Гнів, Жадібність і Заздрість.\nМука (лівий) рубає Лінь, Хіть і Ненажерливість.\nГординя падає лише від двох мечів одночасно.",
	"Грішників треба рубати, поки вони не дійшли до воріт.\n\nЧисту душу рубати не можна: це мінус очок і одне життя воріт.\nГрішник, що проник у браму, теж забирає життя.",
	"Життя воріт обмежені. Коли вони закінчуються, гра завершується.\n\nХвилі стають швидшими, а події змінюють правила.\nПротримайся якнайдовше!",
]

var _page := 0

@onready var text: Label = find_child("Text", true, false) as Label
@onready var next_btn: Button = find_child("Next", true, false) as Button
@onready var skip_btn: Button = find_child("Skip", true, false) as Button

func _ready() -> void:
	next_btn.pressed.connect(_next)
	skip_btn.pressed.connect(_finish)
	_show()

func _show() -> void:
	text.text = PAGES[_page]
	var last := _page == PAGES.size() - 1
	next_btn.text = "Грати" if last else "Далі"
	skip_btn.visible = not last
	next_btn.grab_focus()

func _next() -> void:
	_page += 1
	if _page >= PAGES.size():
		_finish()
	else:
		_show()

func _finish() -> void:
	if Engine.get_meta("intro_from_menu", false):
		# прийшли з меню «Як грати» — повертаємось назад у меню
		Engine.remove_meta("intro_from_menu")
		get_tree().change_scene_to_file(START_PATH)
	else:
		# перший запуск — інтро пройдено, далі гра
		Engine.set_meta("intro_seen", true)
		get_tree().change_scene_to_file(GAME_PATH)
