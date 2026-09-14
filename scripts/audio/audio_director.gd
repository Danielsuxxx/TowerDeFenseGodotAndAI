class_name AudioDirector
extends Node

const MUSIC_BUS := &"Music"
const SFX_BUS := &"SFX"
const VOICE_LIMIT := 8
const ATTACK_MIN_INTERVAL_MS := 65
const MUSIC_PATH := "res://assets/audio/music/occult_battle_loop_r1.wav"

const SFX_PATHS := {
	"ui_click": "res://assets/audio/sfx/ui_click.wav",
	"deploy": "res://assets/audio/sfx/deploy.wav",
	"wave_start": "res://assets/audio/sfx/wave_start.wav",
	"promote": "res://assets/audio/sfx/promote.wav",
	"madness": "res://assets/audio/sfx/madness.wav",
	"suppress": "res://assets/audio/sfx/suppress.wav",
	"victory": "res://assets/audio/sfx/victory.wav",
	"defeat": "res://assets/audio/sfx/defeat.wav",
	"attack_tyrant": "res://assets/audio/sfx/attack_tyrant.wav",
	"attack_visionary": "res://assets/audio/sfx/attack_visionary.wav",
	"attack_red_priest": "res://assets/audio/sfx/attack_red_priest.wav",
	"attack_justiciar": "res://assets/audio/sfx/attack_justiciar.wav",
	"attack_fool": "res://assets/audio/sfx/attack_fool.wav",
}

var music_player: AudioStreamPlayer
var sfx_voices: Array[AudioStreamPlayer] = []
var streams: Dictionary = {}
var _voice_cursor := 0
var _last_attack_tick := -ATTACK_MIN_INTERVAL_MS
var _playback_enabled := true

func _ready() -> void:
	_playback_enabled = DisplayServer.get_name() != "headless"
	add_to_group("audio_director")
	_ensure_bus(MUSIC_BUS, -9.0)
	_ensure_bus(SFX_BUS, -4.0)
	_load_streams()
	_create_players()
	play_music()

func _exit_tree() -> void:
	if music_player != null:
		music_player.stop()
		music_player.stream = null
	for voice in sfx_voices:
		voice.stop()
		voice.stream = null
	streams.clear()

static func instance_for(node: Node) -> AudioDirector:
	if node == null or node.get_tree() == null:
		return null
	return node.get_tree().get_first_node_in_group("audio_director") as AudioDirector

func _ensure_bus(bus_name: StringName, volume_db: float) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, &"Master")
	AudioServer.set_bus_volume_db(index, volume_db)

func _load_streams() -> void:
	if ResourceLoader.exists(MUSIC_PATH):
		streams["music"] = load(MUSIC_PATH)
	for sound_id: String in SFX_PATHS:
		var path: String = SFX_PATHS[sound_id]
		if ResourceLoader.exists(path):
			streams[sound_id] = load(path)

func _create_players() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.bus = MUSIC_BUS
	add_child(music_player)
	for index in VOICE_LIMIT:
		var voice := AudioStreamPlayer.new()
		voice.name = "SfxVoice%02d" % index
		voice.bus = SFX_BUS
		add_child(voice)
		sfx_voices.append(voice)

func play_music() -> void:
	var music_stream: AudioStream = streams.get("music")
	if music_stream == null or music_player == null:
		return
	if music_stream is AudioStreamWAV:
		var wav := music_stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = wav.get_length() * wav.mix_rate
	music_player.stream = music_stream
	if _playback_enabled and not music_player.playing:
		music_player.play()

func play_sfx(sound_id: String, volume_db: float = 0.0) -> bool:
	var stream: AudioStream = streams.get(sound_id)
	if stream == null or sfx_voices.is_empty():
		return false
	var voice := _next_voice()
	voice.stop()
	voice.stream = stream
	voice.volume_db = volume_db
	if _playback_enabled:
		voice.play()
	return true

func play_pathway_attack(pathway: String) -> bool:
	var now := Time.get_ticks_msec()
	if now - _last_attack_tick < ATTACK_MIN_INTERVAL_MS:
		return false
	_last_attack_tick = now
	return play_sfx("attack_%s" % pathway, -2.0)

func set_master_volume(linear: float) -> void:
	_set_bus_linear(&"Master", linear)

func set_music_volume(linear: float) -> void:
	_set_bus_linear(MUSIC_BUS, linear)

func set_sfx_volume(linear: float) -> void:
	_set_bus_linear(SFX_BUS, linear)

func _set_bus_linear(bus_name: StringName, linear: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	var safe_linear := clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_mute(index, safe_linear <= 0.0001)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(0.0001, safe_linear)))

func _next_voice() -> AudioStreamPlayer:
	for voice in sfx_voices:
		if not voice.playing:
			return voice
	var voice := sfx_voices[_voice_cursor]
	_voice_cursor = (_voice_cursor + 1) % sfx_voices.size()
	return voice
