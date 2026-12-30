extends SceneTree
## Opens the game, plays a little, then closes it the way a player does. Godot's own exit report must be empty.
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	var save: Node = root.get_node("Save")
	save.path = "user://test_leave.json"
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 60: await process_frame
	main.start_scene("m1_s1", false)
	main.choose("m1_s1_slippers")
	for i in 90: await process_frame
	print("LEAVING")
	main.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
