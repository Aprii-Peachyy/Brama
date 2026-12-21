class_name Soul
extends Area3D

signal slashed(soul: Soul)

const BOTH_WINDOW_MS := 600
const DODGE_DUR := 0.3

var data: SoulData
var direction := Vector3(0, 0, 1)
var age := 0.0
var hp := 1
var _dead := false
var _cooldown := 0.0
var _last_hit := {}
var _movement: MovementStrategy
var _dodge_t := 0.0
var _dodge_dir := Vector3.ZERO
var _boost := 1.0
var _dash := Vector3.ZERO
var _base_scale := Vector3.ONE
var _speed_mult := 1.0
var _mat: StandardMaterial3D
var _revealed := false
var points_mult := 1.0
var bonus_points := 0
var _target: Soul = null
var _decided := {}
var spawn_z := -6.0
var _light_base := 1.0
var _flicker_phase := 0.0
var _flame_mat: StandardMaterial3D
var _quad: QuadMesh
var _flame_pm: ParticleProcessMaterial
var event_speed := 1.0
var disguised := false
var disguise_color := Color.WHITE
var reveal_z := -1.5
var event_eats := false
var movement_override: MovementStrategy

@onready var flame: GPUParticles3D = $Flame
@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var light: OmniLight3D = $OmniLight3D
@onready var col: CollisionShape3D = $CollisionShape3D
@onready var particles: GPUParticles3D = $DeadParticales

func _ready() -> void:
	_light_base = light.light_energy
	_flicker_phase = randf() * TAU
	hp = data.hp
	var src: MovementStrategy = movement_override if movement_override else data.movement
	_movement = src.duplicate() if src else MovementStrategy.new()

	_mat = StandardMaterial3D.new()
	_mat.emission_enabled = true
	_mat.emission_energy_multiplier = 1.2
	mesh.material_override = _mat
	_set_shown_color(_initial_shown())

	var pmesh := particles.draw_pass_1.duplicate() as PrimitiveMesh
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.albedo_color = data.color
	pmesh.material = pmat
	particles.draw_pass_1 = pmesh

	_base_scale = Vector3.ONE * data.size
	mesh.scale = _base_scale
	col.scale = _base_scale
	light.omni_range *= data.size
	add_to_group("souls")
	_setup_flame()
	if not data.show_core:
		mesh.visible = false

func _setup_flame() -> void:
	# м'яка кругла текстура: біла в центрі, прозора по краях
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 1))
	grad.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 64
	tex.height = 64

	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.albedo_texture = tex
	mat.albedo_color = _initial_shown()
	_flame_mat = mat

	var quad := QuadMesh.new()
	quad.size = Vector2(0.45, 0.45)
	quad.material = mat
	flame.draw_pass_1 = quad

	var shrink := Curve.new()
	shrink.add_point(Vector2(0.0, 1.0))
	shrink.add_point(Vector2(1.0, 0.0))
	var shrink_tex := CurveTexture.new()
	shrink_tex.curve = shrink

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.08
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 30.0
	pm.initial_velocity_min = 0.3
	pm.initial_velocity_max = 0.8
	pm.gravity = Vector3.ZERO
	pm.scale_curve = shrink_tex
	flame.process_material = pm

	flame.amount = 28
	flame.lifetime = 0.6
	flame.local_coords = false   # полум'я лишає за собою легкий шлейф
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flame.emitting = true
	
	_quad = quad
	_flame_pm = pm
	_apply_flame_scale()

func _apply_flame_scale() -> void:
	if _quad == null:
		return
	var k := _base_scale.x
	_quad.size = Vector2(0.45, 0.45) * k
	_flame_pm.emission_sphere_radius = 0.08 * k

func _initial_shown() -> Color:
	if disguised:
		return disguise_color
	if data.mimic and data.mimic_as:
		return data.mimic_as.color
	return data.color

func _set_shown_color(c: Color) -> void:
	_mat.albedo_color = c
	_mat.emission = c
	light.light_color = c
	if _flame_mat:
		_flame_mat.albedo_color = c

func reveal() -> void:
	if _revealed or not (data.mimic or disguised): return
	_revealed = true
	var from := _mat.albedo_color
	var tw := create_tween()
	tw.tween_method(func(t: float): _set_shown_color(from.lerp(data.color, t)), 0.0, 1.0, 0.4)

func _physics_process(delta: float) -> void:
	if _dead:
		return
	if global_position.z > 8.0:
		queue_free()
		return
	age += delta
	_cooldown -= delta

	# мерехтіння світла
	light.light_energy = _light_base * (1.0 + 0.25 * sin(age * 17.0 + _flicker_phase) + randf_range(-0.08, 0.08))

	# Жадібність: чим ближче, тим більша й дорожча
	if data.distance_scaling:
		var t := clampf(inverse_lerp(spawn_z, 0.0, global_position.z), 0.0, 1.0)
		points_mult = lerpf(1.0, data.max_point_mult, t)
		var s := lerpf(0.6, 1.6, t) * data.size
		_base_scale = Vector3.ONE * s
		mesh.scale = _base_scale
		col.scale = _base_scale
		_apply_flame_scale()

	# Заздрість зеленіє біля гравця
	if (data.mimic or disguised) and global_position.z > reveal_z:
		reveal()

	# Ненажерливість полює
	if data.eats_souls or event_eats:
		_hunt(delta)

	# Фаза відскоку (Гнів): летить назад і вбік, звичайний рух призупинено
	if _dodge_t > 0.0:
		_dodge_t -= delta
		var f := maxf(_dodge_t, 0.0) / DODGE_DUR
		global_position += _dodge_dir * data.dodge_speed * f * delta
		if _dodge_t <= 0.0:
			_boost = data.dodge_boost
		return

	# Звичайний рух
	var k := 1.0
	if Vector2(global_position.x, global_position.z).length() < 2.5:
		k = 0.6   # біля гравця душі повільніші
	_boost = move_toward(_boost, 1.0, 0.6 * delta)
	var vel := _movement.get_velocity(self, direction) * k * _boost * _speed_mult * event_speed
	global_position += (vel + _dash) * delta
	_dash = _dash.lerp(Vector3.ZERO, 8.0 * delta)
	if _dead:
		return
	if global_position.z > 8.0:
		queue_free()
		return
	age += delta
	light.light_energy = _light_base * (1.0 + 0.25 * sin(age * 17.0 + _flicker_phase) + randf_range(-0.08, 0.08))
	if data.distance_scaling:
		var t := clampf(inverse_lerp(spawn_z, 0.0, global_position.z), 0.0, 1.0)
		points_mult = lerpf(1.0, data.max_point_mult, t)
		var s := lerpf(0.6, 1.6, t) * data.size
		_base_scale = Vector3.ONE * s
		mesh.scale = _base_scale
		col.scale = _base_scale
	_cooldown -= delta

	if data.mimic and global_position.z > -1.5:
		reveal()
	
	if data.eats_souls:
		_hunt(delta)

	# Фаза відскоку: летить назад і вбік, звичайний рух призупинено
	if _dodge_t > 0.0:
		_dodge_t -= delta
		var f := maxf(_dodge_t, 0.0) / DODGE_DUR
		global_position += (_movement.get_velocity(self, direction) * k * _boost * _speed_mult * event_speed + _dash) * delta
		if _dodge_t <= 0.0:
			_boost = data.dodge_boost
		return

	
	if Vector2(global_position.x, global_position.z).length() < 2.5:
		k = 0.6
	_boost = move_toward(_boost, 1.0, 0.6 * delta)
	global_position += (_movement.get_velocity(self, direction) * k * _boost * _speed_mult + _dash) * delta
	_dash = _dash.lerp(Vector3.ZERO, 8.0 * delta)

func hit(sword_type: int, velocity: Vector3) -> void:
	if _dead or _cooldown > 0.0:
		return
	match data.required_sword:
		SoulData.SwordReq.NONE:
			_die()
		SoulData.SwordReq.BOTH:
			_last_hit[sword_type] = Time.get_ticks_msec()
			if _last_hit.size() == 2 and absi(_last_hit[0] - _last_hit[1]) <= BOTH_WINDOW_MS:
				_damage()
		_:
			if sword_type + 1 == data.required_sword:
				if randf() < data.dodge_chance:
					_dodge(velocity)
				else:
					_damage()

func _dodge(_sword_velocity: Vector3) -> void:
	_dodge_t = DODGE_DUR
	_cooldown = 0.2
	var side := 1.0 if randf() < 0.5 else -1.0
	if absf(global_position.x) > 0.9:
		side = -signf(global_position.x)
	_dodge_dir = (-direction + Vector3(side * 0.9, 0.0, 0.0)).normalized()
	mesh.scale = _base_scale * 0.6
	create_tween().tween_property(mesh, "scale", _base_scale, 0.25)

func _damage() -> void:
	hp -= 1
	_last_hit.clear()
	if hp <= 0:
		_die()
		return
	_cooldown = 0.6
	_speed_mult *= 1.0 + data.hit_speedup
	_base_scale *= (1.0 - data.shrink_per_hit)
	col.scale = _base_scale
	_burst_shell()
	mesh.scale = _base_scale * 1.3
	create_tween().tween_property(mesh, "scale", _base_scale, 0.2)
	_apply_flame_scale()

func _burst_shell() -> void:
	var p := particles.duplicate() as GPUParticles3D
	p.amount = maxi(8, particles.amount / 2)
	add_child(p)
	p.global_position = global_position
	p.restart()
	p.emitting = true
	get_tree().create_timer(p.lifetime).timeout.connect(p.queue_free)

func _hunt(delta: float) -> void:
	if _target != null and (not is_instance_valid(_target) or _target._dead):
		_target = null
	if _target == null:
		_target = _pick_target()
	if _target == null:
		return
	var to := _target.global_position - global_position
	if to.length() <= data.eat_radius:
		var victim := _target
		_target = null
		_eat(victim)
		return
	# підтягується до цілі вбік і по висоті, уперед летить своїм ходом
	var lateral := Vector3(to.x, to.y, 0.0)
	global_position += lateral.normalized() * data.seek_speed * delta

func _pick_target() -> Soul:
	var best: Soul = null
	var best_d := INF
	for n in get_tree().get_nodes_in_group("souls"):
		var s := n as Soul
		if s == null or s == self or s._dead or s.data.eats_souls or s.data.is_pure() or s.data.required_sword == SoulData.SwordReq.BOTH:
			continue
		if s.global_position.z < global_position.z - 0.5:
			continue   # ті, що вже позаду, не доганяє
		var d := global_position.distance_to(s.global_position)
		if d > data.seek_range:
			continue
		var id := s.get_instance_id()
		if not _decided.has(id):
			_decided[id] = randf() < data.eat_chance
		if not _decided[id]:
			continue
		if d < best_d:
			best_d = d
			best = s
	return best

func _eat(s: Soul) -> void:
	print("З'їла: ", s.data.display_name)
	bonus_points += int(s.data.points * s.points_mult)
	s.be_eaten()
	hp += data.eat_hp_gain
	_base_scale *= data.eat_growth
	col.scale = _base_scale
	mesh.scale = _base_scale * 1.3
	create_tween().tween_property(mesh, "scale", _base_scale, 0.25)

func be_eaten() -> void:
	_dead = true
	remove_from_group("souls")
	mesh.hide()
	light.hide()
	col.set_deferred("disabled", true)
	queue_free()

func _die() -> void:
	_dead = true
	slashed.emit(self)
	flame.emitting = false
	mesh.hide()
	light.hide()
	col.set_deferred("disabled", true)
	particles.restart()
	particles.emitting = true
	await get_tree().create_timer(particles.lifetime).timeout
	queue_free()
