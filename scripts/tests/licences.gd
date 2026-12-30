extends SceneTree
## Writes the licence notices that must travel with the game.  Usage: -- out=path
func _initialize() -> void:
	var out := "res://builds/release/LICENCES.txt"
	for x in OS.get_cmdline_user_args(): if x.begins_with("out="): out = x.trim_prefix("out=")
	var t := "MOE AND THE LAST KOTTU - THIRD PARTY NOTICES\n\n" + FileAccess.get_file_as_string("res://data/credits.txt")
	t += "\n\n==== Godot Engine (MIT) ====\n\n" + Engine.get_license_text() + "\n\n==== Parts used inside Godot Engine ====\n"
	for c: Dictionary in Engine.get_copyright_info():
		t += "\n" + str(c.name) + "\n"
		for p: Dictionary in c.parts:
			for w: String in p.copyright: t += "  (c) " + w + "\n"
			t += "  Licence: " + str(p.license) + "\n"
	var all := Engine.get_license_info()
	for k: String in all: t += "\n\n==== " + k + " ====\n\n" + str(all[k])
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(t)
	f.close()
	for c: Dictionary in Engine.get_copyright_info(): if "sans" in str(c.name).to_lower() or "font" in str(c.name).to_lower(): print(c.name, " ", c.parts[0].license, " ", c.parts[0].copyright)
	quit()
