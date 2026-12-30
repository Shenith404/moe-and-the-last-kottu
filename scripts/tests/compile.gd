extends SceneTree
## Loads every script once and reports any that does not compile.
func _initialize() -> void:
	_go.call_deferred()

func _go() -> void:
	var bad := 0
	var n := 0
	var dirs := ["res://scripts"]
	while not dirs.is_empty():
		var d: String = dirs.pop_back()
		for s in DirAccess.get_directories_at(d): dirs.append(d + "/" + s)
		for f in DirAccess.get_files_at(d):
			if not f.ends_with(".gd"): continue
			n += 1
			var g: GDScript = load(d + "/" + f)
			if g == null or not g.can_instantiate():
				bad += 1
				print("BAD ", d, "/", f)
	print("COMPILE scripts=%d bad=%d" % [n, bad])
	quit(1 if bad else 0)
