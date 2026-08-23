extends Node2D
class_name GrassPatch

signal becameAvailable(patch: GrassPatch)

var patchId := 0
var respawnSeconds := 18.0
var isAvailable := true
var isReserved := false

var _respawnTimer: Timer

func configure(id: int, respawnDuration: float) -> void:
	patchId = id
	respawnSeconds = respawnDuration

func _ready() -> void:
	_respawnTimer = Timer.new()
	_respawnTimer.one_shot = true
	_respawnTimer.timeout.connect(_restore)
	add_child(_respawnTimer)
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
	var offset := float((patchId % 3) - 1)
	draw_line(Vector2(-7.0, 5.0), Vector2(-5.0 + offset, -7.0), darkGreen, 2.0)
	draw_line(Vector2(-3.0, 6.0), Vector2(-1.0 - offset, -10.0), grassGreen, 2.0)
	draw_line(Vector2(1.0, 6.0), Vector2(3.0 + offset, -9.0), lightGreen, 2.0)
	draw_line(Vector2(5.0, 5.0), Vector2(8.0 - offset, -5.0), grassGreen, 2.0)
	draw_circle(Vector2(0.0, 6.0), 5.5, Color(darkGreen, 0.18))
