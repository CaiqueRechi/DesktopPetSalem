extends Node2D
class_name IslandController

const GrassEconomy = preload("res://src/island/grass_economy.gd")
const GrassField = preload("res://src/island/grass_field.gd")

var grassEconomy := GrassEconomy.new()
var grassField := GrassField.new()
var workState := "starting"
var stamina := 6
var maximumStamina := 6
var _motionTime := 0.0
var _statusStyle := StyleBoxFlat.new()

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
	_statusStyle.set_corner_radius_all(10)
	_statusStyle.set_border_width_all(1)
	EventBus.islandWorkStateChanged.connect(_onWorkStateChanged)
	EventBus.islandStaminaChanged.connect(_onStaminaChanged)
	queue_redraw()

func _process(delta: float) -> void:
	_motionTime += delta
	queue_redraw()

func setAnimationsEnabled(enabled: bool) -> void:
	set_process(enabled)
	grassField.setAnimationsEnabled(enabled)
	if not enabled:
		_motionTime = 0.0
	queue_redraw()

func toDictionary() -> Dictionary:
	return {"grass": grassEconomy.toDictionary()}

func _draw() -> void:
	var pondPulse := sin(_motionTime * 1.2)
	var glowPulse := 0.5 + sin(_motionTime * 0.8) * 0.5

	draw_colored_polygon(_ellipsePoints(Vector2(0.0, 51.0), Vector2(184.0, 39.0)), Color(0.02, 0.01, 0.03, 0.30))
	draw_colored_polygon(_ellipsePoints(Vector2(0.0, 40.0), Vector2(176.0, 59.0)), Color("#3A2930"))
	draw_colored_polygon(_ellipsePoints(Vector2(0.0, 34.0), Vector2(174.0, 54.0)), Color("#684636"))
	_drawSoilDetails()
	draw_colored_polygon(_ellipsePoints(Vector2(0.0, 23.0), Vector2(171.0, 53.0)), Color("#3A6B50"))
	draw_colored_polygon(_ellipsePoints(Vector2(0.0, 13.0), Vector2(165.0, 47.0)), Color("#579064"))
	draw_colored_polygon(_ellipsePoints(Vector2(-26.0, 3.0), Vector2(124.0, 30.0)), Color("#6AA26D"))
	draw_polyline(_ellipseArcPoints(Vector2(0.0, 12.0), Vector2(163.0, 46.0), PI, TAU, 32), Color("#8CBC68", 0.44), 1.2, true)

	_drawPond(pondPulse)
	_drawStone(Vector2(-143.0, 27.0), 8.0, Color("#86634D"))
	_drawStone(Vector2(147.0, 31.0), 6.0, Color("#8A6952"))
	_drawStone(Vector2(124.0, -22.0), 4.0, Color("#A78A68"))
	_drawFlower(Vector2(-121.0, -5.0), Color("#E8A5B5"))
	_drawFlower(Vector2(-93.0, 27.0), Color("#FFECA5"))
	_drawAmbientMotes(glowPulse)
	_drawWorkStatus()

func _ellipsePoints(center: Vector2, radii: Vector2, pointCount := 48) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(pointCount):
		var angle := TAU * float(index) / float(pointCount)
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	return points

func _ellipseArcPoints(center: Vector2, radii: Vector2, startAngle: float, endAngle: float, pointCount: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(pointCount + 1):
		var ratio := float(index) / float(pointCount)
		var angle := lerpf(startAngle, endAngle, ratio)
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	return points

func _drawSoilDetails() -> void:
	var soilHighlight := Color("#8A6248", 0.42)
	var soilShadow := Color("#2B2027", 0.42)
	for detail in [
		[Vector2(-126.0, 44.0), Vector2(-112.0, 67.0)],
		[Vector2(-67.0, 55.0), Vector2(-57.0, 79.0)],
		[Vector2(0.0, 57.0), Vector2(8.0, 87.0)],
		[Vector2(72.0, 53.0), Vector2(64.0, 78.0)],
		[Vector2(132.0, 42.0), Vector2(119.0, 65.0)]
	]:
		draw_line(detail[0], detail[1], soilShadow, 3.0)
		draw_line(detail[0] + Vector2(-2.0, 0.0), detail[1] + Vector2(-2.0, 0.0), soilHighlight, 1.0)

func _drawPond(pulse: float) -> void:
	var pondCenter := Vector2(112.0, 14.0)
	draw_colored_polygon(_ellipsePoints(pondCenter + Vector2(0.0, 2.0), Vector2(33.0, 15.0)), Color("#31505A", 0.72))
	draw_colored_polygon(_ellipsePoints(pondCenter, Vector2(29.0, 12.0)), Color("#3E7073"))
	draw_colored_polygon(_ellipsePoints(pondCenter + Vector2(-6.0, -3.0), Vector2(17.0, 5.0)), Color("#76AAA1", 0.20))
	var rippleRadii := Vector2(18.0 + pulse * 2.0, 6.5 + pulse * 0.8)
	var ripple := _ellipsePoints(pondCenter, rippleRadii, 32)
	ripple.append(ripple[0])
	draw_polyline(ripple, Color("#A6D4C2", 0.34), 1.0, true)
	draw_circle(pondCenter + Vector2(13.0, -2.0), 1.4, Color("#D7EEE0", 0.60))

func _drawStone(stonePosition: Vector2, radius: float, color: Color) -> void:
	draw_circle(stonePosition + Vector2(1.5, 2.0), radius, Color(0.05, 0.03, 0.05, 0.20))
	draw_circle(stonePosition, radius, color)
	draw_circle(stonePosition + Vector2(-radius * 0.28, -radius * 0.32), radius * 0.26, Color(color.lightened(0.24), 0.62))

func _drawFlower(flowerPosition: Vector2, color: Color) -> void:
	draw_line(flowerPosition, flowerPosition + Vector2(0.0, 6.0), Color("#315A47"), 1.0)
	for offset in [Vector2(-2.0, 0.0), Vector2(2.0, 0.0), Vector2(0.0, -2.0), Vector2(0.0, 2.0)]:
		draw_circle(flowerPosition + offset, 1.7, color)
	draw_circle(flowerPosition, 1.2, Color("#D4A047"))

func _drawAmbientMotes(pulse: float) -> void:
	for index in range(4):
		var phase := _motionTime * 0.65 + float(index) * 1.7
		var motePosition := Vector2(-145.0 + float(index) * 92.0, -34.0 + sin(phase) * 3.0)
		draw_circle(motePosition, 1.1 + pulse * 0.35, Color("#FFECA5", 0.18 + pulse * 0.16))

func _drawWorkStatus() -> void:
	var accent := _workAccent()
	_statusStyle.bg_color = Color("#211927", 0.74)
	_statusStyle.border_color = Color(accent, 0.44)
	draw_style_box(_statusStyle, Rect2(73.0, -56.0, 78.0, 33.0))
	var font := ThemeDB.get_fallback_font()
	draw_string(font, Vector2(77.0, -41.0), _workLabel(), HORIZONTAL_ALIGNMENT_CENTER, 70.0, 8, Color("#F4E7BA", 0.88))
	for index in range(maximumStamina):
		var color := accent if index < stamina else Color("#533D64", 0.72)
		draw_circle(Vector2(89.0 + float(index) * 9.0, -30.0), 2.2, color)

func _workLabel() -> String:
	match workState:
		"seeking":
			return "SCOUTING"
		"walking":
			return "ROAMING"
		"cutting":
			return "TRIMMING"
		"resting":
			return "RESTING"
		"waiting":
			return "REGROWING"
		_:
			return "WAKING"

func _workAccent() -> Color:
	match workState:
		"cutting":
			return Color("#FFECA5")
		"resting":
			return Color("#A99DD8")
		"waiting":
			return Color("#8CBC68")
		_:
			return Color("#D4A047")

func _onGrassChanged(total: int, delta: int) -> void:
	EventBus.grassChanged.emit(total, delta)

func _onWorkStateChanged(state: String) -> void:
	workState = state
	queue_redraw()

func _onStaminaChanged(current: int, maximum: int) -> void:
	stamina = current
	maximumStamina = maximum
	queue_redraw()
