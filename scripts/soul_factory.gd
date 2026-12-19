class_name SoulFactory
extends RefCounted

const SOUL_SCENE := preload("res://scenes/Soul.tscn")

static func create(data: SoulData) -> Soul:
	var soul: Soul = SOUL_SCENE.instantiate()
	soul.data = data
	return soul

static func pick(pool: Array[SoulData], wave: int) -> SoulData:
	var total := 0.0
	for d in pool:
		if d.min_wave <= wave:
			total += d.weight
	var r := randf() * total
	for d in pool:
		if d.min_wave > wave:
			continue
		r -= d.weight
		if r <= 0.0:
			return d
	return pool[0]
