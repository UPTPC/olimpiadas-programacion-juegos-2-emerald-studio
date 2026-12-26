class_name ProceduralAudio
extends RefCounted
## Sintetizador WAV procedural para SFX y loops musicales ambientales.
## Permite jugar con audio inmediato y reemplazar facilmente por .ogg/.wav en res://assets/audio/.

const SAMPLE_RATE: int = 22050

static func build_sfx_bank() -> Dictionary:
	var bank: Dictionary = {}
	bank["jump"] = _make_sweep(210.0, 480.0, 0.13, 0.28, "triangle")
	bank["land"] = _make_noise_burst(0.08, 0.18, 0.01, 0.07)
	bank["charge_tick"] = _make_tone(320.0, 0.06, 0.12, "sine")
	bank["shoot"] = _make_impact_sweep(420.0, 110.0, 0.18, 0.42)
	bank["shoot_charged"] = _make_impact_sweep(680.0, 95.0, 0.28, 0.50)
	bank["shoot_curve"] = _make_sweep(520.0, 880.0, 0.22, 0.32, "sine")
	bank["bounce"] = _make_sweep(180.0, 320.0, 0.09, 0.26, "triangle")
	bank["save"] = _make_chord([330.0, 495.0, 660.0], 0.18, 0.26)
	bank["counter"] = _make_impact_sweep(820.0, 180.0, 0.24, 0.46)
	bank["shield"] = _make_tone(260.0, 0.12, 0.22, "square")
	bank["shield_break"] = _make_noise_burst(0.26, 0.36, 0.01, 0.25)
	bank["hurt"] = _make_impact_sweep(220.0, 75.0, 0.22, 0.42)
	bank["stun"] = _make_vibrato(310.0, 14.0, 0.35, 0.24)
	bank["switch"] = _make_chord([523.25, 659.25], 0.20, 0.26)
	bank["recall"] = _make_sweep(680.0, 260.0, 0.15, 0.22, "sine")
	bank["goal"] = _make_chord([392.0, 493.88, 587.33, 783.99], 0.55, 0.30)
	bank["victory"] = _make_fanfare([392.0, 493.88, 587.33, 783.99], 0.13)
	bank["defeat"] = _make_fanfare([330.0, 293.66, 261.63, 196.0], 0.16)
	bank["ui_move"] = _make_tone(540.0, 0.045, 0.12, "triangle")
	bank["ui_confirm"] = _make_chord([440.0, 659.25], 0.11, 0.18)
	bank["ui_back"] = _make_sweep(420.0, 240.0, 0.09, 0.16, "triangle")
	bank["enemy_down"] = _make_impact_sweep(500.0, 90.0, 0.20, 0.32)
	bank["boss_phase"] = _make_chord([146.83, 220.0, 293.66, 440.0], 0.65, 0.32)
	return bank

static func build_music_loop(theme_id: int) -> AudioStreamWAV:
	# 8-step atmospheric pulse + arpeggio loop (~3.2s seamless loop)
	var duration: float = 3.2
	var samples: int = int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	var chords: Array = []
	var tempo_hz: float = 2.5
	var wave_mix: float = 0.16
	match theme_id:
		0: # Ciudadela Esmeralda (D menor mistico)
			chords = [[146.83, 220.0, 261.63, 349.23], [130.81, 196.0, 246.94, 329.63]]
			tempo_hz = 2.5
		1: # Forja Cobalto (A menor metalico / pulso rapido)
			chords = [[110.0, 164.81, 220.0, 261.63], [123.47, 185.0, 246.94, 293.66]]
			tempo_hz = 3.75
		2: # Nexo Cibernetico Carmesi (F# menor tenso)
			chords = [[185.0, 220.0, 277.18, 369.99], [146.83, 220.0, 277.18, 329.63]]
			tempo_hz = 5.0
		_: # Menu principal (jade tranquilo)
			chords = [[164.81, 246.94, 329.63, 392.0], [146.83, 220.0, 293.66, 369.99]]
			tempo_hz = 1.875
			wave_mix = 0.13

	for i in range(samples):
		var t: float = float(i) / float(SAMPLE_RATE)
		var bar: int = int(floor(t / (duration * 0.5))) % chords.size()
		var chord: Array = chords[bar]
		var beat_phase: float = fmod(t * tempo_hz, 1.0)
		var env_arp: float = exp(-beat_phase * 5.2)
		var note_idx: int = int(floor(t * tempo_hz)) % chord.size()
		var arp_freq: float = float(chord[note_idx]) * 2.0
		var bass_freq: float = float(chord[0]) * 0.5

		var pad: float = (sin(TAU * float(chord[0]) * t) + 0.5 * sin(TAU * float(chord[1]) * t)) * 0.28
		var bass: float = sin(TAU * bass_freq * t) * (0.32 + 0.15 * sin(TAU * 0.625 * t))
		var arp: float = sin(TAU * arp_freq * t) * env_arp * 0.26
		var shimmer: float = sin(TAU * (float(chord[3]) * 2.0) * t) * 0.05 * (0.5 + 0.5 * sin(TAU * 0.3125 * t))
		var sample_f: float = clampf((pad + bass + arp + shimmer) * wave_mix, -0.95, 0.95)
		var s: int = int(sample_f * 32767.0)
		data.encode_s16(i * 2, s)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = samples
	wav.data = data
	return wav

static func _make_tone(freq: float, dur: float, amp: float, kind: String) -> AudioStreamWAV:
	return _make_sweep(freq, freq, dur, amp, kind)

static func _make_sweep(f0: float, f1: float, dur: float, amp: float, kind: String) -> AudioStreamWAV:
	var samples: int = int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(samples * 2)
	var phase: float = 0.0
	for i in range(samples):
		var u: float = float(i) / maxf(1.0, float(samples - 1))
		var freq: float = lerpf(f0, f1, u)
		phase += TAU * freq / float(SAMPLE_RATE)
		var w: float = 0.0
		match kind:
			"square":
				w = 1.0 if sin(phase) >= 0.0 else -1.0
			"triangle":
				w = 2.0 * absf(2.0 * (phase / TAU - floor(phase / TAU + 0.5))) - 1.0
			_:
				w = sin(phase)
		var env: float = sin(minf(1.0, u * 12.0) * PI * 0.5) * pow(1.0 - u, 1.4)
		data.encode_s16(i * 2, int(clampf(w * env * amp, -0.98, 0.98) * 32767.0))
	return _wrap_wav(data)

static func _make_impact_sweep(f0: float, f1: float, dur: float, amp: float) -> AudioStreamWAV:
	var samples: int = int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(samples * 2)
	var phase: float = 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = int(f0 * 17.0)
	for i in range(samples):
		var u: float = float(i) / maxf(1.0, float(samples - 1))
		var freq: float = lerpf(f0, f1, pow(u, 0.55))
		phase += TAU * freq / float(SAMPLE_RATE)
		var noise: float = rng.randf_range(-1.0, 1.0) * maxf(0.0, 1.0 - u * 4.5) * 0.45
		var body: float = sin(phase) * pow(1.0 - u, 1.6)
		var env: float = minf(1.0, u * 35.0)
		data.encode_s16(i * 2, int(clampf((body + noise) * env * amp, -0.98, 0.98) * 32767.0))
	return _wrap_wav(data)

static func _make_noise_burst(dur: float, amp: float, attack: float, decay: float) -> AudioStreamWAV:
	var samples: int = int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(samples * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4201
	var prev: float = 0.0
	for i in range(samples):
		var t: float = float(i) / float(SAMPLE_RATE)
		var env: float = minf(1.0, t / maxf(0.001, attack)) * exp(-maxf(0.0, t - attack) / maxf(0.01, decay * 0.45))
		var n: float = rng.randf_range(-1.0, 1.0)
		prev = lerpf(prev, n, 0.42)
		data.encode_s16(i * 2, int(clampf(prev * env * amp, -0.98, 0.98) * 32767.0))
	return _wrap_wav(data)

static func _make_vibrato(freq: float, mod_hz: float, dur: float, amp: float) -> AudioStreamWAV:
	var samples: int = int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(samples * 2)
	var phase: float = 0.0
	for i in range(samples):
		var t: float = float(i) / float(SAMPLE_RATE)
		var u: float = float(i) / maxf(1.0, float(samples - 1))
		var f: float = freq + sin(TAU * mod_hz * t) * 42.0
		phase += TAU * f / float(SAMPLE_RATE)
		var env: float = pow(1.0 - u, 1.1)
		data.encode_s16(i * 2, int(clampf(sin(phase) * env * amp, -0.98, 0.98) * 32767.0))
	return _wrap_wav(data)

static func _make_chord(freqs: Array, dur: float, amp: float) -> AudioStreamWAV:
	var samples: int = int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(samples * 2)
	var count: float = maxf(1.0, float(freqs.size()))
	for i in range(samples):
		var t: float = float(i) / float(SAMPLE_RATE)
		var u: float = float(i) / maxf(1.0, float(samples - 1))
		var s: float = 0.0
		for f in freqs:
			s += sin(TAU * float(f) * t)
		s /= count
		var env: float = minf(1.0, u * 25.0) * pow(1.0 - u, 1.3)
		data.encode_s16(i * 2, int(clampf(s * env * amp, -0.98, 0.98) * 32767.0))
	return _wrap_wav(data)

static func _make_fanfare(notes: Array, step_dur: float) -> AudioStreamWAV:
	var total_dur: float = step_dur * float(notes.size()) + 0.25
	var samples: int = int(SAMPLE_RATE * total_dur)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in range(samples):
		var t: float = float(i) / float(SAMPLE_RATE)
		var idx: int = mini(notes.size() - 1, int(floor(t / step_dur)))
		var local_t: float = t - float(idx) * step_dur
		var rem: float = maxf(0.0, total_dur - t)
		var env: float = minf(1.0, local_t * 30.0) * minf(1.0, rem * 4.0) * exp(-local_t * 2.2)
		var f: float = float(notes[idx])
		var w: float = (sin(TAU * f * t) + 0.35 * sin(TAU * f * 2.0 * t)) * 0.72
		data.encode_s16(i * 2, int(clampf(w * env * 0.32, -0.98, 0.98) * 32767.0))
	return _wrap_wav(data)

static func _wrap_wav(data: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav
