extends SceneTree

const AudioDirectorScript = preload("res://scripts/audio/audio_director.gd")

const PATHWAYS := ["tyrant", "visionary", "red_priest", "justiciar", "fool"]

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	var director: AudioDirector = AudioDirectorScript.new()
	root.add_child(director)
	await process_frame

	if AudioServer.get_bus_index(&"Master") < 0 or AudioServer.get_bus_index(&"Music") < 0 or AudioServer.get_bus_index(&"SFX") < 0:
		_fail("AUDIO_RUNTIME_FAIL: independent Master, Music, and SFX buses are not available.")
		return
	if director.streams.size() != 14:
		_fail("AUDIO_RUNTIME_FAIL: expected one music loop plus thirteen SFX streams, got %d." % director.streams.size())
		return
	if director.sfx_voices.size() != AudioDirectorScript.VOICE_LIMIT:
		_fail("AUDIO_RUNTIME_FAIL: SFX pool is not bounded to %d voices." % AudioDirectorScript.VOICE_LIMIT)
		return
	var music := director.streams.get("music") as AudioStreamWAV
	if music == null or not is_equal_approx(music.get_length(), 32.0):
		_fail("AUDIO_RUNTIME_FAIL: the 32-second battlefield loop did not load.")
		return
	if music.loop_mode != AudioStreamWAV.LOOP_FORWARD or director.music_player.stream != music:
		_fail("AUDIO_RUNTIME_FAIL: battlefield music is not configured for forward looping.")
		return
	for pathway: String in PATHWAYS:
		if not director.streams.has("attack_%s" % pathway):
			_fail("AUDIO_RUNTIME_FAIL: missing pathway attack sound for %s." % pathway)
			return

	director._last_attack_tick = Time.get_ticks_msec()
	if director.play_pathway_attack("tyrant"):
		_fail("AUDIO_RUNTIME_FAIL: attack rate limit did not reject a simultaneous onset.")
		return
	director._last_attack_tick = Time.get_ticks_msec() - AudioDirectorScript.ATTACK_MIN_INTERVAL_MS
	if not director.play_pathway_attack("tyrant"):
		_fail("AUDIO_RUNTIME_FAIL: attack sound did not play after the rate-limit interval.")
		return
	if director.play_sfx("missing_sound"):
		_fail("AUDIO_RUNTIME_FAIL: missing resources must fail silently.")
		return

	director.set_master_volume(0.8)
	director.set_music_volume(0.7)
	director.set_sfx_volume(0.6)
	if AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Music")) or AudioServer.is_bus_mute(AudioServer.get_bus_index(&"SFX")):
		_fail("AUDIO_RUNTIME_FAIL: independent volume controls unexpectedly muted an active bus.")
		return

	music = null
	director.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	print("AUDIO_RUNTIME_PASS: 32-second loop, thirteen causal SFX, three buses, bounded voices, and attack limiting verified.")
	quit(0)
