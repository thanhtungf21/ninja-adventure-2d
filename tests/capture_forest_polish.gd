extends SceneTree

const ATLAS := preload("res://world/prototype/atlas.tscn")
const RUN_CYCLE := preload("res://art/ninja_run.gd")
const FRAME := Vector2i(960, 540)
const DETAIL := Vector2i(136, 110)

var output: String
var frames_root: String
var motion_output: String


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or DisplayServer.get_name() == "headless":
		printerr("Pass the review directory and motion frame directory using a graphics renderer.")
		quit(2)
		return
	output = ProjectSettings.globalize_path(args[0])
	frames_root = ProjectSettings.globalize_path(args[1])
	motion_output = frames_root.path_join("polish")
	for folder in [output, motion_output, frames_root.path_join("idle"), frames_root.path_join("run")]:
		var result := DirAccess.make_dir_recursive_absolute(folder)
		if result != OK:
			quit(result)
			return
	root.size = FRAME
	var base := ATLAS.instantiate()
	base.save_path = "user://forest_polish_before_%d.cfg" % OS.get_process_id()
	base.forest_polish_enabled = false
	root.add_child(base)
	base._enter(&"forest_steps", &"")
	base.section.get_node("TrainingPole").hide()
	base._place(Vector2(768, 389))
	var old_join := await screenshot()
	base._place(Vector2(1360, 429))
	var old_steps := await screenshot()
	base._place(Vector2(1500, 333))
	Input.action_press(&"menu_up")
	var old_climb := await screenshot()
	Input.action_release(&"menu_up")
	base._enter(&"forest_canopy", &"")
	base._place(Vector2(628, 299))
	var old_canopy := await screenshot()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(base.save_path))
	base.free()

	var preview := ATLAS.instantiate()
	preview.save_path = "user://forest_polish_after_%d.cfg" % OS.get_process_id()
	root.add_child(preview)
	preview._enter(&"forest_steps", &"")
	preview._place(Vector2(768, 389))
	var new_join := await screenshot()
	preview._place(Vector2(1360, 429))
	var new_steps := await screenshot()
	preview._place(Vector2(1500, 333))
	Input.action_press(&"menu_up")
	var new_climb := await screenshot()
	var motion = preview.runner.forest_motion
	var climbing_tree: bool = motion.pose == &"climb" and motion.grip == preview.forest_scenery.tree
	for index in range(300):
		if preview.room == &"forest_canopy" and preview.runner.position.y < 284.0:
			break
		await physics_frame
	Input.action_release(&"menu_up")
	if not climbing_tree or preview.room != &"forest_canopy" or preview.runner.position.y >= 284.0:
		printerr("Climbing the tree did not reach the height of the canopy platform.")
		quit(1)
		return
	Input.action_press(&"move_right")
	Input.action_press(&"jump")
	await physics_frame
	Input.action_release(&"jump")
	for index in range(85):
		if preview.runner.position.x > 562.0 and preview.runner.is_on_floor():
			break
		await physics_frame
	Input.action_release(&"move_right")
	if not preview.runner.is_on_floor() or absf(preview.runner.position.y - 300.0) > 2.0:
		printerr("Ninja did not land on the canopy platform after climbing.")
		quit(1)
		return
	preview._place(Vector2(628, 299))
	var new_canopy := await screenshot(25)
	if new_canopy.save_png(output.path_join("da-tich-hop.png")) != OK:
		quit(1)
		return
	for shot in [[old_steps, new_steps, "so-sanh-bac-da.png"], [old_join, new_join, "so-sanh-moi-noi.png"],
			[old_climb, new_climb, "so-sanh-leo-cay.png"],
			[old_canopy, new_canopy, "so-sanh-tan-cay.png"]]:
		var result := save_pair(shot[0], shot[1], shot[2])
		if result != OK:
			quit(result)
			return

	preview._enter(&"forest_steps", &"")
	preview._place(Vector2(1090, 349))
	await screenshot()
	var motion_ok := await capture_motion(preview)
	if motion_ok:
		motion_ok = await capture_ground_motion(preview)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(preview.save_path))
	if not motion_ok:
		printerr("Could not capture idle, running and training pole climbing.")
		quit(1)
		return
	print("Forest polish: idle, running, tree and pole climbing, room transition and canopy landing verified.")
	quit()


func capture_motion(preview: Node2D) -> bool:
	var strips: Array[Image] = []
	var poses := {}
	var motion = preview.runner.forest_motion
	preview._place(Vector2(1120, 429))
	for index in range(46):
		if index == 12:
			Input.action_press(&"move_right")
		elif index == 20:
			Input.action_release(&"move_right")
			preview._place(Vector2(1240, 429))
			Input.action_press(&"menu_up")
		elif index == 36:
			if motion.grip != preview.forest_scenery.pole:
				Input.action_release(&"menu_up")
				return false
			preview._place(Vector2(1500, 404))
		var frame := await screenshot(4)
		poses[motion.pose] = true
		var crop_x := 364 if index >= 36 else 185
		var crop := frame.get_region(Rect2i(crop_x, 199, 440, 275))
		crop.convert(Image.FORMAT_RGBA8)
		strips.append(crop)
	Input.action_release(&"menu_up")
	if not poses.has_all([&"idle", &"run", &"climb"]) or motion.grip != preview.forest_scenery.tree:
		return false
	for index in range(strips.size()):
		if strips[index].save_png(motion_output.path_join("%03d.png" % index)) != OK:
			return false
	return true


func capture_ground_motion(atlas: Node2D) -> bool:
	atlas._place(Vector2(260, 429))
	var runner: Node2D = atlas.runner
	var motion = atlas.runner.forest_motion
	var opening := await screenshot()
	if opening.save_png(frames_root.path_join("trong-game.png")) != OK:
		return false
	for index in range(30):
		var frame := await screenshot(5)
		if motion.pose != &"idle" or save_detail(frame, runner, "idle", index) != OK:
			return false
	Input.action_press(&"move_right")
	await screenshot(4)
	var phases := {}
	var result := OK
	for index in range(24):
		var frame := await screenshot(2)
		if motion.pose != &"run":
			result = ERR_INVALID_DATA
			break
		var beat := floori(motion.run_distance / RUN_CYCLE.RUN_CYCLE_DISTANCE * 12.0) % 12
		phases[beat] = true
		result = save_detail(frame, runner, "run", index)
		if result != OK:
			break
	Input.action_release(&"move_right")
	return result == OK and phases.size() >= 6


func save_detail(frame: Image, runner: Node2D, clip: String, index: int) -> Error:
	var feet := Vector2i(runner.get_global_transform_with_canvas().origin.round())
	var crop := frame.get_region(Rect2i(feet - Vector2i(DETAIL.x >> 1, 86), DETAIL))
	crop.convert(Image.FORMAT_RGBA8)
	crop.resize(DETAIL.x * 3, DETAIL.y * 3, Image.INTERPOLATE_NEAREST)
	return crop.save_png(frames_root.path_join(clip).path_join("%03d.png" % index))


func screenshot(ticks := 8) -> Image:
	for frame in range(ticks):
		await physics_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func save_pair(left: Image, right: Image, filename: String) -> Error:
	left.convert(Image.FORMAT_RGBA8)
	right.convert(Image.FORMAT_RGBA8)
	var pair := Image.create_empty(FRAME.x * 2, FRAME.y, false, Image.FORMAT_RGBA8)
	pair.blit_rect(left, Rect2i(Vector2i.ZERO, FRAME), Vector2i.ZERO)
	pair.blit_rect(right, Rect2i(Vector2i.ZERO, FRAME), Vector2i(FRAME.x, 0))
	return pair.save_png(output.path_join(filename))
