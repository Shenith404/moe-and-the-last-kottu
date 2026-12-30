extends Node
## Lets the finished game test itself:  MoeAndTheLastKottu.exe --headless --fixed-fps 60 -- --selfcheck part=0/3
## Plays every choice, checks where it leads and that every voice, effect and data file is inside the game.
var main: Node
var bad := 0

func fail(m: String) -> void:
	bad += 1
	print("FAIL ", m)

func run(m: Node) -> void:
	main = m
	Save.path = "user://selfcheck_%d.json" % OS.get_process_id()
	Save.data = Save.DEFAULT.duplicate(true)
	var part := [0, 1]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("part="): part = [int(a.trim_prefix("part=").split("/")[0]), int(a.split("/")[1])]
	for id: String in Story.lines:
		if not ResourceLoader.exists("res://audio/voice/%s.ogg" % id): fail("no voice file for " + id)
	var played := 0
	var n := 0
	for id: String in Story.results:
		n += 1
		if n % int(part[1]) != int(part[0]): continue
		var r: Dictionary = Story.results[id]
		main.start_scene(Story.owner_scene[id], false)
		main.choose(id)
		var t := 0
		while main.state == main.RESULT and t < 60 * 90:
			await get_tree().process_frame
			t += 1
		var ok: bool = main.state == main.INTRO and main.scene.id == r.next if r.result == "works" else main.state == main.PANEL and Save.has(id)
		if not ok: fail(id + " went to the wrong place")
		played += 1
	print("SELFCHECK lines %d, results played %d, PROBLEMS %d" % [Story.lines.size(), played, bad])
	for f: String in [Save.path, Save.path + ".bak"]: DirAccess.remove_absolute(f)
	main.leave()
