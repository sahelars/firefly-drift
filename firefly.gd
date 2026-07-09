extends Node2D
## A firefly that wanders lazily, blinking with a warm glow.
## When the wisp drifts close, it is gathered: it spirals into
## the wisp and pops in a small burst of sparks.

signal collected(firefly: Node2D)
signal absorbed(firefly: Node2D)

const COLLECT_RADIUS := 42.0

var player: Node2D
var _time := 0.0
var _phase := 0.0
var _wander_angle := 0.0
var _speed := 0.0
var _gathering := false
var _spark_time := 0.0
var _hue_warm := 0.0

func _ready() -> void:
	_phase = randf() * TAU
	_wander_angle = randf() * TAU
	_speed = randf_range(14.0, 34.0)
	_hue_warm = randf_range(0.0, 0.12)  # gold to soft green
	scale = Vector2.ONE * randf_range(0.75, 1.25)

func _process(delta: float) -> void:
	_time += delta

	if _gathering:
		_spark_time += delta
		# Spiral into the wisp, shrinking as we go.
		var to_player := player.position - position
		position += to_player * min(1.0, 9.0 * delta)
		position += to_player.orthogonal().normalized() * 120.0 * delta
		scale = scale.lerp(Vector2.ZERO, 6.0 * delta)
		if to_player.length() < 8.0 or _spark_time > 0.8:
			absorbed.emit(self)
			queue_free()
		queue_redraw()
		return

	# Lazy wander: heading drifts via noise-ish sine mix.
	_wander_angle += sin(_time * 0.7 + _phase) * 0.9 * delta
	position += Vector2.from_angle(_wander_angle) * _speed * delta

	# Gently steer back inside the screen.
	var view := get_viewport_rect().size
	var margin := 40.0
	if position.x < margin: _wander_angle = lerp_angle(_wander_angle, 0.0, 2.0 * delta)
	if position.x > view.x - margin: _wander_angle = lerp_angle(_wander_angle, PI, 2.0 * delta)
	if position.y < margin: _wander_angle = lerp_angle(_wander_angle, PI * 0.5, 2.0 * delta)
	if position.y > view.y - margin: _wander_angle = lerp_angle(_wander_angle, -PI * 0.5, 2.0 * delta)

	if player and position.distance_to(player.position) < COLLECT_RADIUS:
		_gathering = true
		# Fire immediately so sound and score react the moment of capture,
		# not when the spiral-in animation ends.
		collected.emit(self)

	queue_redraw()

func _draw() -> void:
	# Blink: brightness swells and dims on this firefly's own rhythm.
	var blink := 0.35 + 0.65 * maxf(0.0, sin(_time * 1.6 + _phase))
	var col := Color.from_hsv(0.12 + _hue_warm, 0.55, 1.0)
	draw_circle(Vector2.ZERO, 14.0, Color(col.r, col.g, col.b, 0.06 * blink))
	draw_circle(Vector2.ZERO, 8.0, Color(col.r, col.g, col.b, 0.16 * blink))
	draw_circle(Vector2.ZERO, 4.0, Color(col.r, col.g, col.b, 0.55 * blink))
	draw_circle(Vector2.ZERO, 2.0, Color(1.0, 1.0, 0.9, 0.9 * blink))
