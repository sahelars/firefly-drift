extends Node2D
## The wisp: a soft glowing orb that drifts toward the mouse cursor,
## leaving a fading trail of light behind it.

const TRAIL_LENGTH := 26
const FOLLOW_SPEED := 3.2

var _velocity := Vector2.ZERO
var _trail: Array[Vector2] = []
var _time := 0.0

func _ready() -> void:
	position = get_viewport_rect().size * 0.5

func _process(delta: float) -> void:
	_time += delta
	var target := get_global_mouse_position()
	# Smooth ease toward the cursor; keeps motion floaty rather than snappy.
	var to_target := target - position
	_velocity = _velocity.lerp(to_target * FOLLOW_SPEED, 1.0 - exp(-4.0 * delta))
	position += _velocity * delta

	_trail.push_front(position)
	if _trail.size() > TRAIL_LENGTH:
		_trail.resize(TRAIL_LENGTH)
	queue_redraw()

func _draw() -> void:
	# Trail: fading, shrinking dots in global space.
	for i in range(_trail.size() - 1, 0, -1):
		var t := 1.0 - float(i) / float(TRAIL_LENGTH)
		var p := _trail[i] - position
		var col := Color(0.75, 0.9, 1.0, 0.10 * t)
		draw_circle(p, 7.0 * t + 1.0, col)

	# Layered glow with a slow breathing pulse.
	var pulse := 1.0 + 0.08 * sin(_time * 2.4)
	draw_circle(Vector2.ZERO, 34.0 * pulse, Color(0.55, 0.75, 1.0, 0.05))
	draw_circle(Vector2.ZERO, 22.0 * pulse, Color(0.6, 0.8, 1.0, 0.10))
	draw_circle(Vector2.ZERO, 13.0 * pulse, Color(0.7, 0.88, 1.0, 0.22))
	draw_circle(Vector2.ZERO, 7.0 * pulse, Color(0.85, 0.95, 1.0, 0.65))
	draw_circle(Vector2.ZERO, 3.5 * pulse, Color(1.0, 1.0, 1.0, 0.95))
