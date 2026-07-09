extends Node2D
## A brief spark burst played when a firefly is gathered.

var _sparks: Array = []  # [offset: Vector2, velocity: Vector2, size: float]
var _life := 0.0
const DURATION := 0.7

func _ready() -> void:
	for i in 10:
		var dir := Vector2.from_angle(randf() * TAU)
		_sparks.append([Vector2.ZERO, dir * randf_range(40.0, 130.0), randf_range(1.5, 3.5)])

func _process(delta: float) -> void:
	_life += delta
	if _life > DURATION:
		queue_free()
		return
	for s in _sparks:
		s[0] += s[1] * delta
		s[1] *= 1.0 - 2.0 * delta  # drag
	queue_redraw()

func _draw() -> void:
	var fade := 1.0 - _life / DURATION
	for s in _sparks:
		draw_circle(s[0], s[2] * fade + 0.5, Color(1.0, 0.95, 0.7, 0.9 * fade))
	draw_circle(Vector2.ZERO, 18.0 * (1.0 - fade), Color(1.0, 0.9, 0.6, 0.3 * fade))
