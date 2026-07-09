extends Node2D
## Night sky backdrop: gradient sky, twinkling stars, drifting clouds,
## rolling hill silhouettes, and a moon. As fireflies are gathered,
## the sky slowly warms toward dawn.

var dawn := 0.0         # current blend, eased every frame (0 = deep night, 1 = dawn)
var dawn_target := 0.0  # where the dawn is headed; set by main on each catch
var _time := 0.0
var _stars: Array = []       # [pos_frac: Vector2, size: float, phase: float]
var _clouds: Array = []      # [pos: Vector2, w: float, speed: float, alpha: float]
var _hills_a: Array[float] = []
var _hills_b: Array[float] = []

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260709
	for i in 90:
		_stars.append([Vector2(rng.randf(), rng.randf() * 0.7), rng.randf_range(0.6, 1.8), rng.randf() * TAU])
	for i in 5:
		_clouds.append([Vector2(rng.randf() * 1400.0, rng.randf_range(60.0, 260.0)),
			rng.randf_range(180.0, 340.0), rng.randf_range(4.0, 11.0), rng.randf_range(0.03, 0.07)])
	for i in 40:
		_hills_a.append(rng.randf())
		_hills_b.append(rng.randf())

func _process(delta: float) -> void:
	_time += delta
	# Ease toward the target so each firefly nudges the sky gradually
	# instead of snapping it a step brighter.
	dawn = lerpf(dawn, dawn_target, 1.0 - exp(-0.8 * delta))
	for c in _clouds:
		c[0].x += c[2] * delta
	queue_redraw()

func _draw() -> void:
	var view := get_viewport_rect().size

	# Sky gradient, blended from night palette to dawn palette.
	var top := Color(0.02, 0.03, 0.10).lerp(Color(0.16, 0.10, 0.28), dawn)
	var bottom := Color(0.05, 0.09, 0.20).lerp(Color(0.85, 0.45, 0.35), dawn)
	var steps := 24
	for i in steps:
		var t := float(i) / steps
		var band := Rect2(0, view.y * t, view.x, view.y / steps + 1)
		draw_rect(band, top.lerp(bottom, t))

	# Moon with a soft halo.
	var moon_pos := Vector2(view.x * 0.82, view.y * (0.16 + 0.1 * dawn))
	draw_circle(moon_pos, 70.0, Color(0.9, 0.92, 1.0, 0.05))
	draw_circle(moon_pos, 46.0, Color(0.9, 0.92, 1.0, 0.07))
	draw_circle(moon_pos, 30.0, Color(0.93, 0.94, 0.9, 0.9 - 0.5 * dawn))
	draw_circle(moon_pos + Vector2(-9, -6), 7.0, Color(0.85, 0.86, 0.84, 0.5 - 0.3 * dawn))
	draw_circle(moon_pos + Vector2(8, 9), 5.0, Color(0.85, 0.86, 0.84, 0.4 - 0.25 * dawn))

	# Stars twinkle, fading out as dawn approaches.
	for s in _stars:
		var tw := 0.5 + 0.5 * sin(_time * 1.3 + s[2])
		var a := (0.25 + 0.6 * tw) * (1.0 - dawn * 0.9)
		draw_circle(Vector2(s[0].x * view.x, s[0].y * view.y), s[1], Color(1, 1, 1, a))

	# Wispy clouds: rows of overlapping translucent circles.
	for c in _clouds:
		var cx := fmod(c[0].x, view.x + 400.0) - 200.0
		for j in 6:
			var off := Vector2((j - 2.5) * c[1] * 0.16, sin(j * 1.7) * 10.0)
			draw_circle(Vector2(cx, c[0].y) + off, c[1] * 0.18, Color(0.7, 0.7, 0.9, c[3]))

	# Two layers of rolling hills.
	_draw_hills(_hills_a, view, 0.78, 90.0, Color(0.03, 0.05, 0.11).lerp(Color(0.22, 0.10, 0.20), dawn))
	_draw_hills(_hills_b, view, 0.88, 60.0, Color(0.01, 0.02, 0.06).lerp(Color(0.12, 0.05, 0.12), dawn))

func _draw_hills(seeds: Array[float], view: Vector2, base_frac: float, amp: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var n := seeds.size()
	for i in n:
		var x := view.x * float(i) / float(n - 1)
		var y := view.y * base_frac - amp * (0.5 + 0.5 * sin(seeds[i] * TAU + float(i) * 0.6))
		pts.append(Vector2(x, y))
	pts.append(Vector2(view.x, view.y))
	pts.append(Vector2(0, view.y))
	draw_colored_polygon(pts, col)
