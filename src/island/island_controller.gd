extends Node2D
class_name IslandController

const GrassEconomy = preload("res://src/island/grass_economy.gd")
const GrassField = preload("res://src/island/grass_field.gd")

var grassEconomy := GrassEconomy.new()
var grassField := GrassField.new()
var workState := "starting"
var stamina := 6
var maximumStamina := 6

func setup(data: Dictionary) -> void:
	if not grassEconomy.stockChanged.is_connected(_onGrassChanged):
		grassEconomy.stockChanged.connect(_onGrassChanged)
	grassField.setup(grassEconomy)
	if grassField.get_parent() == null:
		add_child(grassField)
	applySave(data)

func applySave(data: Dictionary) -> void:
	grassEconomy.applyDictionary(data.get("grass", {}))

func _ready() -> void:
	position = Vector2(210.0, 167.0)
	z_index = -20
	EventBus.islandWorkStateChanged.connect(_onWorkStateChanged)
	EventBus.islandStaminaChanged.connect(_onStaminaChanged)
	queue_redraw()

func toDictionary() -> Dictionary:
	return {"grass": grassEconomy.toDictionary()}

func _draw() -> void:
	draw_colored_polygon(_ellipsePoints(Vector2(0.0, 47.0), Vector2(177.0, 37.0)), Color(0.02, 0.01, 0.03, 0.32))
	draw_colored_polygon(_ellipsePoints(Vector2(0.0, 34.0), Vector2(174.0, 58.0)), Color("#654333"))
	draw_colored_polygon(_ellipsePoints(Vector2(0.0, 22.0), Vector2(170.0, 54.0)), Color("#3F7354"))
	draw_colored_polygon(_ellipsePoints(Vector2(0.0, 14.0), Vector2(163.0, 48.0)), Color("#579064"))
	draw_colored_polygon(_ellipsePoints(Vector2(-24.0, 5.0), Vector2(124.0, 31.0)), Color("#669E6A"))
	draw_colored_polygon(_ellipsePoints(Vector2(112.0, 14.0), Vector2(30.0, 13.0)), Color("#385C67"))
	draw_arc(Vector2(112.0, 14.0), 22.0, 0.0, TAU, 32, Color("#6DA7A0"), 1.2)
	draw_circle(Vector2(-142.0, 27.0), 8.0, Color("#86634D"))
	draw_circle(Vector2(147.0, 31.0), 6.0, Color("#8A6952"))
	draw_circle(Vector2(124.0, -22.0), 4.0, Color("#A78A68"))
	var font := ThemeDB.get_fallback_font()
	draw_string(font, Vector2(75.0, -42.0), workState.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 70.0, 9, Color("#E8D9A0"))
	for index in range(maximumStamina):
		var color := Color("#D4A047") if index < stamina else Color("#533D64")
		draw_circle(Vector2(88.0 + float(index) * 9.5, -32.0), 2.4, color)

func _ellipsePoints(center: Vector2, radii: Vector2, pointCount := 48) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(pointCount):
		var angle := TAU * float(index) / float(pointCount)
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	return points

func _onGrassChanged(total: int, delta: int) -> void:
	EventBus.grassChanged.emit(total, delta)

func _onWorkStateChanged(state: String) -> void:
	workState = state
	queue_redraw()

func _onStaminaChanged(current: int, maximum: int) -> void:
	stamina = current
	maximumStamina = maximum
	queue_redraw()
