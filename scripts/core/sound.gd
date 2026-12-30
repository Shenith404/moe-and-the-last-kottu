extends Node
## Autoload "Sound": volume buses, effects, music, and lowering the music while someone speaks.
var _music: AudioStreamPlayer
var _track := ""
var _cache := {}
var _duck := 0.0
var speaking := 0        ## how many voices are playing
var closing := false     ## the game is shutting down: no new sounds

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b: String in ["Voice", "Music", "Effects"]:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, b)
		AudioServer.set_bus_send(i, "Master")
	AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	apply()
	Save.changed.connect(apply)

func apply() -> void:
	for b: Array in [["Master", "master"], ["Voice", "voice"]]:
		var i := AudioServer.get_bus_index(b[0])
		var v: float = Save.setting(b[1])
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
		AudioServer.set_bus_mute(i, v <= 0.001)

func _process(dt: float) -> void:
	_duck = move_toward(_duck, 1.0 if speaking > 0 else 0.0, dt * 4.0)
	var i := AudioServer.get_bus_index("Music")
	var v: float = Save.setting("music")
	AudioServer.set_bus_mute(i, v <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)) - _duck * 8.0)
	i = AudioServer.get_bus_index("Effects")
	v = Save.setting("effects")
	AudioServer.set_bus_mute(i, v <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)) - _duck * 4.0)

func stream(p: String) -> AudioStream:
	if not _cache.has(p):
		_cache[p] = load(p) if ResourceLoader.exists(p) else null
	return _cache[p]

## Plays an effect as a child of "at", so it stops when that scene is cancelled.
func effect(n: String, at: Node, pitch := 1.0, db := 0.0) -> AudioStreamPlayer:
	if closing: return null
	var s := stream("res://audio/effects/%s.wav" % n)
	if s == null:
		if OS.is_debug_build(): push_warning("Missing effect: " + n)
		return null
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.bus = "Effects"
	p.pitch_scale = pitch
	p.volume_db = db
	at.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	return p

var _rush: Tween

## 0..1: the music speeds up as a timer runs out.
func rush(k: float) -> void:
	if _rush and _rush.is_running(): return
	_music.pitch_scale = 1.0 + 0.3 * clampf(k, 0.0, 1.0)

## The music runs down like a tired record player. The next call to music() starts it again.
func tape_stop() -> void:
	if _track == "": return
	_track = ""
	if _rush: _rush.kill()
	_rush = create_tween()
	_rush.tween_property(_music, "pitch_scale", 0.2, 0.45)
	_rush.tween_callback(_music.stop)

func music(track: String) -> void:
	if track == _track: return
	_track = track
	if _rush: _rush.kill()
	_music.stop()
	_music.pitch_scale = 1.0
	var s := stream("res://audio/music/%s.ogg" % track) if track != "" else null
	if s:
		if s is AudioStreamOggVorbis: s.loop = true
		_music.stream = s
		_music.play()

func voice_level() -> float:
	var i := AudioServer.get_bus_index("Voice")
	return clampf(remap(AudioServer.get_bus_peak_volume_left_db(i, 0) - AudioServer.get_bus_volume_db(i), -34.0, -9.0, 0.0, 1.0), 0.0, 1.0)

## Stops every sound and waits for the sound card to let go, so the game closes cleanly.
func hush() -> void:
	closing = true
	if _rush: _rush.kill()
	for p: Node in get_tree().root.find_children("*", "AudioStreamPlayer", true, false): p.stop()
	_music.stream = null
	_cache.clear()
	await get_tree().create_timer(0.05, true, false, true).timeout
	var until := Time.get_ticks_msec() + 200
	while Time.get_ticks_msec() < until: await get_tree().process_frame
