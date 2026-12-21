class_name SoulFactory
extends RefCounted

const SOUL_SCENE := preload("res://scenes/Soul.tscn")

static func create(data: SoulData) -> Soul:
	var soul: Soul = SOUL_SCENE.instantiate()
	soul.data = data
	return soul

static func pick(pool: Array[SoulData], wave: int, boosted: Array[SoulData] = [], factor: float = 1.0, only: Array[SoulData] = []) -> SoulData:
	var total := 0.0
	for d in pool:
		total += _w(d, wave, boosted, factor, only)
	if total <= 0.0:
		return null
	var r := randf() * total
	for d in pool:
		var w := _w(d, wave, boosted, factor, only)
		if w <= 0.0:
			continue
		r -= w
		if r <= 0.0:
			return d
	return null

static func _w(d: SoulData, wave: int, boosted: Array[SoulData], factor: float, only: Array[SoulData]) -> float:
	if d.min_wave > wave:
		return 0.0
	if not only.is_empty() and not only.has(d):
		return 0.0
	return d.weight * (factor if boosted.has(d) else 1.0)
