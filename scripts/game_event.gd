class_name GameEvent
extends Resource

@export var display_name: String = ""
@export var banner_color: Color = Color.WHITE
@export var tint: Color = Color.WHITE        # колір усього світу під час події
@export var duration: float = 20.0
@export var min_wave: int = 2

@export_group("Модифікатори")
@export var speed_mult: float = 1.0          # швидкість душ
@export var spawn_rate_mult: float = 1.0     # >1 = спавн частіший
@export var points_mult: float = 1.0         # лише на плюсові очки
@export var boosted_souls: Array[SoulData] = []
@export var boost_factor: float = 3.0        # у скільки разів частіші boosted_souls
@export var only_souls: Array[SoulData] = [] # якщо не порожній, спавняться лише ці
@export_range(0.0, 1.0) var saturation: float = 1.0   # 1 = без змін, 0 = чорно-біле
@export var weight: float = 1.0                       # як часто випадає серед подій
@export_multiline var description: String = ""
@export var disguise_all: bool = false                 # усі душі маскуються під інших
@export var bonus_souls: Array[SoulData] = []          # за яких душ платять більше
@export var bonus_mult: float = 1.0
@export_group("Особливі правила")
@export var force_movement: MovementStrategy     # усі душі рухаються цією стратегією
@export var all_eat: bool = false                # усі грішники можуть їсти одне одного
@export var force_any_lane: bool = false         # спавн з будь-якої позиції
