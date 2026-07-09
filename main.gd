extends Node2D
## Firefly Drift: guide a wisp of light with your mouse and gather
## fireflies through the night. Each one gathered warms the sky a
## little, until dawn finally breaks.

const FIREFLIES_FOR_DAWN := 30
const MAX_ON_SCREEN := 12

const FireflyScript := preload("res://firefly.gd")
const BurstScript := preload("res://burst.gd")

var score := 0
var _started := false
var _dawn_reached := false
var _spawn_timer := 0.0

var _sky: Node2D
var _player: Node2D
var _chimes: Node
var _fireflies: Node2D
var _score_label: Label
var _title: CenterContainer
var _dawn_label: Label

func _ready() -> void:
	_sky = preload("res://sky.gd").new()
	add_child(_sky)

	_fireflies = Node2D.new()
	add_child(_fireflies)

	_player = preload("res://player.gd").new()
	add_child(_player)

	_chimes = preload("res://chimes.gd").new()
	add_child(_chimes)

	_build_ui()

func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)

	_score_label = Label.new()
	_score_label.position = Vector2(24, 18)
	_score_label.add_theme_font_size_override("font_size", 22)
	_score_label.add_theme_color_override("font_color", Color(0.9, 0.93, 1.0, 0.85))
	_score_label.text = ""
	ui.add_child(_score_label)

	_title = CenterContainer.new()
	_title.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(_title)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	_title.add_child(box)

	var title_label := Label.new()
	title_label.text = "Firefly Drift"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 64)
	title_label.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	box.add_child(title_label)

	var sub := Label.new()
	sub.text = "Drift with your mouse. Gather the fireflies.\nBring the dawn.\n\nClick to begin"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 22)
	sub.add_theme_color_override("font_color", Color(0.75, 0.8, 0.95, 0.9))
	box.add_child(sub)

	_dawn_label = Label.new()
	_dawn_label.set_anchors_preset(Control.PRESET_CENTER)
	_dawn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dawn_label.add_theme_font_size_override("font_size", 40)
	_dawn_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.85))
	_dawn_label.text = "The dawn has come.\n\nClick to drift through another night"
	_dawn_label.visible = false
	ui.add_child(_dawn_label)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if not _started:
			_started = true
			_title.visible = false
			_update_score()
		elif _dawn_reached:
			_restart()

func _process(delta: float) -> void:
	if not _started or _dawn_reached:
		return
	_spawn_timer -= delta
	if _spawn_timer <= 0.0 and _fireflies.get_child_count() < MAX_ON_SCREEN:
		_spawn_firefly()
		_spawn_timer = randf_range(0.6, 1.6)

func _spawn_firefly() -> void:
	var view := get_viewport_rect().size
	var f: Node2D = FireflyScript.new()
	f.player = _player
	# Spawn away from the wisp so nothing pops in right on top of it.
	for attempt in 8:
		f.position = Vector2(randf_range(60.0, view.x - 60.0), randf_range(60.0, view.y - 100.0))
		if f.position.distance_to(_player.position) > 180.0:
			break
	f.collected.connect(_on_firefly_collected)
	f.absorbed.connect(_on_firefly_absorbed)
	_fireflies.add_child(f)

func _on_firefly_collected(_firefly: Node2D) -> void:
	# Fired the moment the wisp touches the firefly: sound and score
	# respond instantly, while the spiral-in animation plays out.
	score += 1
	_update_score()
	_chimes.play_chime()
	_sky.dawn_target = clampf(float(score) / FIREFLIES_FOR_DAWN, 0.0, 1.0)

func _on_firefly_absorbed(firefly: Node2D) -> void:
	var burst: Node2D = BurstScript.new()
	burst.position = firefly.position
	add_child(burst)
	if score >= FIREFLIES_FOR_DAWN and not _dawn_reached:
		_reach_dawn()

func _update_score() -> void:
	_score_label.text = "Fireflies: %d / %d" % [score, FIREFLIES_FOR_DAWN]

func _reach_dawn() -> void:
	_dawn_reached = true
	for f in _fireflies.get_children():
		f.queue_free()
	# Center the label manually since it has no container.
	await get_tree().process_frame
	_dawn_label.position = get_viewport_rect().size * 0.5 - _dawn_label.size * 0.5
	_dawn_label.visible = true

func _restart() -> void:
	score = 0
	_dawn_reached = false
	_dawn_label.visible = false
	_sky.dawn_target = 0.0
	_update_score()
