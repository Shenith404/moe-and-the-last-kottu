extends Node
## Autoload "Save": progress and settings, with a backup and safe recovery.
signal changed
const DEFAULT := {
	version = 1, found = [], seen = [], last_m1_ending = "", resume = "", fails = 0,
	settings = {master = 0.9, voice = 1.0, music = 0.6, effects = 0.7, subtitles = true, subtitle_size = 1, no_timer = false, reduced = false, fullscreen = false},
}
var path := "user://save.json"
var data: Dictionary = DEFAULT.duplicate(true)
var notice := ""     ## message for the player after a damaged save

func _ready() -> void:
	load_game()

func load_game() -> void:
	notice = ""
	data = DEFAULT.duplicate(true)
	if FileAccess.file_exists(path):
		var got: Variant = _read(path)
		if got is Dictionary:
			_merge(got)
			return
		DirAccess.copy_absolute(path, path.get_basename() + "_damaged_%d.json" % int(Time.get_unix_time_from_system()))
	elif not FileAccess.file_exists(path + ".bak"):
		return
	var old: Variant = _read(path + ".bak")
	if old is Dictionary:
		_merge(old)
		notice = "Your save file was damaged, so your last backup was loaded."
	else:
		notice = "Your save file was damaged. A copy was kept, and the game has started fresh."
	store()

func _read(p: String) -> Variant:
	if not FileAccess.file_exists(p): return null
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(p)) != OK: return null
	var d: Variant = j.data
	if not (d is Dictionary and d.get("found") is Array and d.get("seen") is Array and d.get("settings") is Dictionary): return null
	return d

func _merge(got: Dictionary) -> void:
	for k: String in ["found", "seen"]:
		for id: Variant in got[k]:
			if id is String and not id in data[k]: data[k].append(id)
	for k: String in ["last_m1_ending", "resume"]:
		if got.get(k) is String: data[k] = got[k]
	if got.get("fails") is float or got.get("fails") is int: data.fails = clampi(int(got.fails), 0, 999999)
	for k: String in data.settings:
		var v: Variant = got.settings.get(k)
		if v == null: continue
		if data.settings[k] is bool:
			if v is bool: data.settings[k] = v
		elif v is float or v is int:
			data.settings[k] = clampi(int(v), 0, 2) if k == "subtitle_size" else clampf(v, 0.0, 1.0)

func store() -> void:
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		notice = "The game could not save. Check that your disk is not full."
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	if _read(path) is Dictionary:
		DirAccess.copy_absolute(path, path + ".bak")
	DirAccess.rename_absolute(path + ".tmp", path)
	changed.emit()

func has(id: String) -> bool:
	return id in data.found

func find_result(id: String) -> void:
	if not id in data.found:
		data.found.append(id)
	store()

func mark_seen(id: String) -> void:
	if not id in data.seen:
		data.seen.append(id)
		store()

func seen(id: String) -> bool:
	return id in data.seen

func mission_open(id: String) -> bool:
	return id == "m1" or data.last_m1_ending != ""

func setting(k: String) -> Variant:
	return data.settings[k]

func set_setting(k: String, v: Variant) -> void:
	data.settings[k] = v
	store()
