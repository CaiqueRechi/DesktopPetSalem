extends Node2D
class_name GrassPatch

signal becameAvailable(patch: GrassPatch)

var patchId := 0
var respawnSeconds := 18.0
var isAvailable := true
var isReserved := false

var _respawnTimer: Timer
var _motionTime := 0.0
var _swayPhase := 0.0

func configure(id: int, respawnDuration: float) -> void:
	patchId = id
	respawnSeconds = respawnDuration

func _ready() -> void:
	_swayPhase = float(patchId) * 0.73
	_respawnTimer = Timer.new()
	_respawnTimer.one_shot = true
	_respawnTimer.timeout.connect(_restore)
	add_child(_respawnTimer)
	queue_redraw()

func _process(delta: float) -> void:
	_motionTime += delta
	if isAvailable:
		queue_redraw()

func setAnimationsEnabled(enabled: bool) -> void:
	set_process(enabled)
	if not enabled:
		_motionTime = 0.0
	queue_redraw()

func reserve() -> bool:
	if not isAvailable or isReserved:
		return false
	isReserved = true
	return true

func release() -> void:
	isReserved = false

func cut() -> bool:
	if not isAvailable or not isReserved:
		return false
	isAvailable = false
	isReserved = false
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "scale", Vector2(1.15, 0.08), 0.16)
	tween.tween_callback(func() -> void: visible = false)
	_respawnTimer.start(respawnSeconds)
	return true

func _restore() -> void:
	isAvailable = true
	visible = true
	scale = Vector2(0.75, 0.08)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2.ONE, 0.38)
	tween.tween_callback(func() -> void: becameAvailable.emit(self))

func _draw() -> void:
	var darkGreen := Color("#315A47")
	var grassGreen := Color("#5E9862")
	var lightGreen := Color("#8CBC68")
	var variant := float((patchId % 3) - 1)
	var sway := sin(_motionTime * 1.55 + _swayPhase) * 1.8
	draw_circle(Vector2(0.0, 6.0), 6.5, Color(darkGreen, 0.16))
	_drawBlade(Vector2(-7.0, 5.0), Vector2(-5.0 + variant + sway * 0.55, -7.0), darkGreen, 1.8)
	_drawBlade(Vector2(-3.0, 6.0), Vector2(-1.0 - variant + sway, -11.0), grassGreen, 2.0)
	_drawBlade(Vector2(1.0, 6.0), Vector2(3.0 + variant + sway * 0.8, -10.0), lightGreen, 1.8)
	_drawBlade(Vector2(5.0, 5.0), Vector2(8.0 - variant + sway * 0.45, -5.0), grassGreen, 1.7)
	if patchId % 4 == 0:
		draw_circle(Vector2(3.0 + variant + sway * 0.8, -10.0), 1.4, Color("#E8D9A0", 0.86))
	if isReserved:
		var pulse := 0.42 + sin(_motionTime * 5.0) * 0.12
		draw_arc(Vector2(0.0, 5.0), 10.0, 0.0, TAU, 24, Color("#FFECA5", pulse), 1.2)

func _drawBlade(base: Vector2, tip: Vector2, color: Color, width: float) -> void:
	var midpoint := base.lerp(tip, 0.52) + Vector2((tip.x - base.x) * -0.12, 0.0)
	draw_polyline(PackedVector2Array([base, midpoint, tip]), color, width, true)
