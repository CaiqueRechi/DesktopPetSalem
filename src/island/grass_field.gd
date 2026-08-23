extends Node2D
class_name GrassField

const GrassPatch = preload("res://src/island/grass_patch.gd")
const GrassCutEffect = preload("res://src/island/grass_cut_effect.gd")

const PATCH_POSITIONS := [
	Vector2(-132.0, -18.0), Vector2(-105.0, 18.0), Vector2(-78.0, -34.0),
	Vector2(-52.0, 8.0), Vector2(-28.0, -25.0), Vector2(-6.0, 25.0),
	Vector2(18.0, -37.0), Vector2(42.0, 5.0), Vector2(66.0, 28.0),
	Vector2(83.0, -25.0), Vector2(112.0, 17.0), Vector2(136.0, -12.0)
]

var grassEconomy: GrassEconomy
var patches: Array[GrassPatch] = []

func setup(economy: GrassEconomy) -> void:
	grassEconomy = economy

func _ready() -> void:
	z_index = 2
	_createPatches()

func setAnimationsEnabled(enabled: bool) -> void:
	for patch in patches:
		patch.setAnimationsEnabled(enabled)

func reserveNearestPatch(globalOrigin: Vector2) -> GrassPatch:
	var nearestPatch: GrassPatch
	var nearestDistance := INF
	for patch in patches:
		if not patch.isAvailable or patch.isReserved:
			continue
		var distance := globalOrigin.distance_squared_to(patch.global_position)
		if distance >= nearestDistance:
			continue
		nearestPatch = patch
		nearestDistance = distance
	if nearestPatch != null and nearestPatch.reserve():
		return nearestPatch
	return null

func cutPatch(patch: GrassPatch) -> bool:
	if patch == null or not is_instance_valid(patch) or not patch.cut():
		return false
	_spawnCutEffect(patch.position)
	grassEconomy.collect(1)
	EventBus.grassCut.emit(patch.global_position, grassEconomy.grassStock)
	return true

func _createPatches() -> void:
	if not patches.is_empty():
		return
	for index in range(PATCH_POSITIONS.size()):
		var patch := GrassPatch.new()
		patch.configure(index, 15.0 + float(index % 5) * 2.5)
		patch.position = PATCH_POSITIONS[index]
		patches.append(patch)
		add_child(patch)

func _spawnCutEffect(effectPosition: Vector2) -> void:
	var effect := GrassCutEffect.new()
	effect.position = effectPosition + Vector2(0.0, -4.0)
	add_child(effect)
