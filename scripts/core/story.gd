extends Node
## Autoload "Story": reads missions.json and voice_lines.csv.
var missions: Array = []
var scenes := {}      ## scene id -> scene
var results := {}     ## option or too-slow id -> result
var owner_scene := {} ## result id -> scene id
var lines := {}       ## line id -> {character, text, emotion, audio_file}
var gallery: Array[String] = []

const NAMES := {
	"moe": "Moe", "narrator": "Narrator", "clang": "Chef Clang", "amma": "Amma", "honk": "Sergeant Honk", "mild": "Inspector Mild",
	"spoonbot": "Spoon-Bot", "bland": "Baron Bland", "cat": "Cat", "crowd": "Crowd", "passenger": "Passenger", "grandmother": "Grandmother",
	"door": "The Door", "stranger": "Stranger", "smallchef": "Smaller Chef", "announcer": "Announcer", "driver": "Driver", "penguin": "Penguin",
	"largeman": "Large Man", "giant": "Giant", "waiter": "Waiter", "diner": "Diner", "postal": "Postal Worker", "parrot": "Parrot", "bridge": "The Bridge",
}

func _ready() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/missions.json"))
	missions = data.missions
	for m: Dictionary in missions:
		for s: Dictionary in m.scenes:
			s["mission"] = m.id
			scenes[s.id] = s
			var all: Array = s.options.duplicate()
			if s.too_slow: all.append(s.too_slow)
			for o: Dictionary in all:
				results[o.id] = o
				owner_scene[o.id] = s.id
				if o.result != "works": gallery.append(o.id)
	var f := FileAccess.open("res://data/voice_lines.csv", FileAccess.READ)
	var head := f.get_csv_line()
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() < head.size(): continue
		var d := {}
		for i in head.size(): d[head[i]] = row[i]
		lines[d.line_id] = d

var _pitch := {}
var _pitch_read := false

## How high or low a character speaks, from data/voice_style.json. A missing or broken file means normal voices.
func voice_pitch(character: String) -> float:
	if not _pitch_read:
		_pitch_read = true
		var f := FileAccess.open("res://data/voice_style.json", FileAccess.READ)
		var got: Variant = JSON.parse_string(f.get_as_text()) if f else null
		if got is Dictionary: _pitch = got
	var v: Variant = _pitch.get(character, 1.0)
	return clampf(v, 0.6, 1.6) if (v is float or v is int) else 1.0

func mission(id: String) -> Dictionary:
	for m: Dictionary in missions:
		if m.id == id: return m
	return {}
