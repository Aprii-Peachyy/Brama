class_name SoulData
extends Resource

enum SwordReq { NONE, KARA, MUKA, BOTH }
enum Lane { CENTER, SIDE, ANY }

@export var lane: Lane = Lane.CENTER
@export var display_name: String = ""
@export var color: Color = Color.WHITE
@export var required_sword: SwordReq = SwordReq.NONE
@export var speed: float = 2.0
@export var hp: int = 1
@export var points: int = 10
@export var weight: float = 1.0      # шанс появи
@export var min_wave: int = 1        # з якої хвилі з'являється
@export_range(0.0, 1.0) var dodge_chance: float = 0.0
@export var dodge_speed: float = 6.0   # сила ривка вбік
@export var dodge_boost: float = 1.0   # множник швидкості після ухилення (1 = без прискорення)
@export var size: float = 1.0            # множник розміру (візуал і колізія)
@export var hit_speedup: float = 0.0     # на скільки % прискорюється після кожного удару (0.3 = +30%)
@export var shrink_per_hit: float = 0.0   # на скільки зменшується після кожного удару (0.2 = -20% від поточного)
@export var mimic: bool = false
@export var mimic_as: SoulData   # чию зовнішність копіює (для Заздрості: pure.tres)
@export var distance_scaling: bool = false
@export var max_point_mult: float = 3.0   # множник очок у самій близькій точці
@export var movement: MovementStrategy
@export var eats_souls: bool = false
@export_range(0.0, 1.0) var eat_chance: float = 0.5
@export var eat_radius: float = 0.7      # з якої відстані вона може з'їсти
@export var seek_range: float = 2.5      # з якої відстані підпливає до цілі
@export var seek_speed: float = 1.5      # швидкість підпливання вбік
@export var eat_growth: float = 1.25     # множник розміру після з'їдання
@export var eat_hp_gain: int = 1         # скільки ударів додає з'їдена душа
@export var show_core: bool = true

func is_pure() -> bool:
	return required_sword == SwordReq.NONE
