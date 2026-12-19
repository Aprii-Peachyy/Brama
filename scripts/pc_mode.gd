extends XROrigin3D

@export var left_controller: XRController3D
@export var right_controller: XRController3D
@export var camera: XRCamera3D

var pc_mode := false
var _mouse_sens := 0.003
var _swinging := {}
var _aim := Vector2(0.0, 1.2)  # x, y спільної точки прицілу

const TURN_SPEED := 1.5  # радіан за секунду
const SIDE_OFFSET := 0.3
const FORWARD := -0.4

func _ready() -> void:
	camera.fov = 90.0
	var xr := XRServer.primary_interface
	left_controller.button_pressed.connect(_on_button)
	right_controller.button_pressed.connect(_on_button)
	pc_mode = xr == null or not xr.is_initialized()
	if pc_mode:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		camera.position = Vector3(0, 1.6, 0)
		_update_controllers()

func _update_controllers() -> void:
	left_controller.position = Vector3(_aim.x - SIDE_OFFSET, _aim.y, FORWARD)
	right_controller.position = Vector3(_aim.x + SIDE_OFFSET, _aim.y, FORWARD)

func _unhandled_input(event: InputEvent) -> void:
	if not pc_mode:
		return

	if event is InputEventMouseMotion:
		_aim.x = clamp(_aim.x + event.relative.x * _mouse_sens, -0.7, 0.7)
		_aim.y = clamp(_aim.y - event.relative.y * _mouse_sens, 0.3, 2.0)
		_update_controllers()

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_swing(right_controller)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_swing(left_controller)

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _swing(ctrl: XRController3D) -> void:
	if _swinging.get(ctrl, false):
		return
	_swinging[ctrl] = true
	ctrl.rotation.x = deg_to_rad(40)
	var tw := create_tween()
	tw.tween_property(ctrl, "rotation:x", deg_to_rad(-70), 0.12)
	tw.tween_property(ctrl, "rotation:x", 0.0, 0.2)
	tw.finished.connect(_end_swing.bind(ctrl))

func _end_swing(ctrl: XRController3D) -> void:
	_swinging[ctrl] = false

func _process(delta: float) -> void:
	if not pc_mode:
		return
	if Input.is_key_pressed(KEY_Q):
		rotation.y += TURN_SPEED * delta
	if Input.is_key_pressed(KEY_E):
		rotation.y -= TURN_SPEED * delta

func _on_button(button_name: String) -> void:
	var gm := get_tree().get_first_node_in_group("game_manager")
	if gm == null or not gm.is_over:
		return
	if button_name in ["ax_button", "by_button", "trigger_click", "grip_click"]:
		gm.restart()
