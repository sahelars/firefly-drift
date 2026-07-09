extends Node
## Procedural audio: soft pentatonic chimes for collecting fireflies,
## plus a quiet looping ambient pad. All samples are synthesized at
## startup so the game needs no audio assets.

const SAMPLE_RATE := 44100
const PENTATONIC := [0, 3, 5, 7, 10, 12]  # minor pentatonic, mellow
const BASE_FREQ := 392.0  # G4

var _chimes: Array[AudioStreamWAV] = []
var _chime_playback: AudioStreamPlaybackPolyphonic
var _note_index := 0

func _ready() -> void:
	for semis in PENTATONIC:
		_chimes.append(_make_chime(BASE_FREQ * pow(2.0, semis / 12.0)))
	# One polyphonic player: overlapping chimes each get their own voice,
	# so a new chime never cuts a ringing one off mid-wave (which clicked).
	var chime_player := AudioStreamPlayer.new()
	var poly := AudioStreamPolyphonic.new()
	poly.polyphony = 16
	chime_player.stream = poly
	chime_player.volume_db = -8.0
	add_child(chime_player)
	chime_player.play()
	_chime_playback = chime_player.get_stream_playback()

	var pad := AudioStreamPlayer.new()
	pad.stream = _make_pad()
	pad.volume_db = -18.0
	add_child(pad)
	pad.play()

func play_chime() -> void:
	# Walk gently up and down the scale rather than picking at random.
	_chime_playback.play_stream(_chimes[_note_index], 0.0, 0.0, randf_range(0.99, 1.01))
	_note_index = clampi(_note_index + (1 if randf() < 0.65 else -2), 0, _chimes.size() - 1)

func _make_chime(freq: float) -> AudioStreamWAV:
	var dur := 1.6
	var n := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / SAMPLE_RATE
		var env := exp(-3.5 * t)
		# Short attack ramp and end-of-sample fade so the waveform never
		# starts or stops abruptly (abrupt edges are audible as clicks).
		env *= minf(t / 0.003, 1.0)
		env *= clampf((dur - t) / 0.08, 0.0, 1.0)
		# Fundamental plus soft partials for a bell-like tone.
		var s := sin(TAU * freq * t) * 0.6
		s += sin(TAU * freq * 2.0 * t) * 0.2 * exp(-6.0 * t)
		s += sin(TAU * freq * 3.01 * t) * 0.08 * exp(-9.0 * t)
		var v := int(clampf(s * env, -1.0, 1.0) * 32000.0)
		data.encode_s16(i * 2, v)
	return _wav(data)

func _make_pad() -> AudioStreamWAV:
	# A slowly-beating two-note drone (G2 + D3), loopable.
	var dur := 8.0
	var n := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	# Both frequencies complete a whole number of cycles over the 8 s loop
	# (98*8=784, 147*8=1176), so the loop point is seamless. 146.83 (true D3)
	# left a fractional cycle that clicked every time the pad wrapped.
	var f1 := 98.0
	var f2 := 147.0
	for i in n:
		var t := float(i) / SAMPLE_RATE
		var swell := 0.6 + 0.4 * sin(TAU * t / dur)  # period matches loop, so it's seamless
		var s := sin(TAU * f1 * t) * 0.5 + sin(TAU * f2 * t) * 0.3
		s += sin(TAU * f1 * 2.0 * t) * 0.1
		var v := int(clampf(s * swell * 0.5, -1.0, 1.0) * 32000.0)
		data.encode_s16(i * 2, v)
	var wav := _wav(data)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = n
	return wav

func _wav(data: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav
