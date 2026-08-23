extends Node2D
class_name GrassCutEffect

const DURATION := 0.62

var _elapsed := 0.0

func _ready() -> void:
	z_index = 8
	queue_redraw()

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= DURATION:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var progress := clampf(_elapsed / DURATION, 0.0, 1.0)
	var fade := 1.0 - progress
	draw_arc(Vector2.ZERO, 10.0 + progress * 8.0, 0.0, TAU, 28, Color("#FFECA5", fade * 0.12), 1.2)

	for index in range(8):
		var ratio := float(index) / 7.0
		var angle := lerpf(-PI * 0.92, -PI * 0.08, ratio)
		var direction := Vector2.from_angle(angle)
		var distance := (17.0 + float(index % 3) * 4.0) * progress
		var gravity := Vector2(0.0, progress * progress * 13.0)
		var fleckPosition := direction * distance + gravity
		var fleckLength := 4.5 * fade
		var color := Color("#8CBC68", fade) if index % 2 == 0 else Color("#D4A047", fade)
		draw_line(fleckPosition, fleckPosition - direction * fleckLength, color, 1.4)

	var sparkle := 3.2 * fade
	draw_line(Vector2(-sparkle, 0.0), Vector2(sparkle, 0.0), Color("#FFECA5", fade), 1.0)
	draw_line(Vector2(0.0, -sparkle), Vector2(0.0, sparkle), Color("#FFECA5", fade), 1.0)
