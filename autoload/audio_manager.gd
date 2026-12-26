extends Node
## AudioManager: gestion de buses (Master, Music, SFX), pooling de efectos y musica procedural.

var _sfx_bank: Dictionary = {}
var _music_bank: Dictionary = {}
var _sfx_players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
var _current_music_id: int = -999

const SFX_POOL_SIZE: int = 12

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_buses()
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	add_child(_music_player)
	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_players.append(p)

	if not OS.has_feature("headless"):
		_sfx_bank = ProceduralAudio.build_sfx_bank()
		_music_bank[-1] = ProceduralAudio.build_music_loop(-1)
		_music_bank[0] = ProceduralAudio.build_music_loop(0)
		_music_bank[1] = ProceduralAudio.build_music_loop(1)
		_music_bank[2] = ProceduralAudio.build_music_loop(2)

	apply_volumes()

func _ensure_buses() -> void:
	if AudioServer.get_bus_index("Music") == -1:
		AudioServer.add_bus(AudioServer.bus_count)
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "Music")
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	if AudioServer.get_bus_index("SFX") == -1:
		AudioServer.add_bus(AudioServer.bus_count)
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "SFX")
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")

func apply_volumes() -> void:
	_set_bus_linear("Master", SaveManager.master_volume)
	_set_bus_linear("Music", SaveManager.music_volume)
	_set_bus_linear("SFX", SaveManager.sfx_volume)

func _set_bus_linear(bus_name: String, linear_val: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var clamped: float = clampf(linear_val, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, clamped <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(0.0001, clamped)))

func play_sfx(id: String, pitch_variance: float = 0.05, volume_db: float = 0.0) -> void:
	if OS.has_feature("headless"):
		return
	var stream: AudioStream = _sfx_bank.get(id, null)
	if stream == null:
		return
	for p in _sfx_players:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
			p.volume_db = volume_db
			p.play()
			return
	var fallback := _sfx_players[0]
	fallback.stream = stream
	fallback.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
	fallback.volume_db = volume_db
	fallback.play()

func play_music(theme_id: int) -> void:
	if OS.has_feature("headless"):
		return
	if _current_music_id == theme_id and _music_player.playing:
		return
	var stream: AudioStream = _music_bank.get(theme_id, null)
	if stream == null:
		return
	_current_music_id = theme_id
	_music_player.stream = stream
	_music_player.volume_db = -3.0
	_music_player.play()

func stop_music() -> void:
	_current_music_id = -999
	if _music_player != null:
		_music_player.stop()
