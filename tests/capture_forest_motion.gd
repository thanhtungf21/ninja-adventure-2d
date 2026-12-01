extends SceneTree
## Pass --live to try the animation on the map or a directory to record frames.

const FOREST := preload("res://demo/forest.tscn")
const HEADWEAR := preload("res://art/concepts/layered-ninja/period_headwear.gd")
const MOTION := preload("res://art/concepts/layered-ninja/forest_motion.gd")
const FRAME_SIZE := Vector2i(960, 540)
const DETAIL_SIZE := Vector2i(170, 142)
const STYLES := [HEADWEAR.Style.HEAD_WRAP, HEADWEAR.Style.PALM_HAT, HEADWEAR.Style.GUARD_HELMET]
const CLIPS := {&"idle": 30, &"run": 24}

var pose := &"idle"
var phase := 0.0
var face := 1.0
var style := HEADWEAR.Style.HEAD_WRAP
var previous := false


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 1 or DisplayServer.get_name() == "headless":
		printerr("Run with a graphics renderer. Pass --live or an output directory after --.")
		quit(2)
		return
	root.size = FRAME_SIZE
	GameFeel.settings_path = "user://forest_motion_preview.cfg"
	var world := FOREST.instantiate()
	world.practice_mode = true
	root.add_child(world)
	current_scene = world
	for enemy in world.enemies:
		enemy.retire()
	var ninja: Ninja = world.ninja
	ninja.respawn(Vector2(245.0, world.GROUND_Y))
	for index in range(8):
		await physics_frame

	var figure := Node2D.new()
	figure.position = ninja.position
	figure.draw.connect(func() -> void:
		if previous:
			HEADWEAR.draw(figure, style, pose, face, 0.55 if pose == &"run" else 0.0)
		else:
			MOTION.draw(figure, style, pose, face, phase))
	world.add_child(figure)
	if arguments[0] == "--live":
		await play(figure, ninja)
	else:
		world.set_physics_process(false)
		ninja.set_physics_process(false)
		ninja.hide()
		var result := await capture(figure, arguments[0])
		if result != OK:
			printerr("Could not render motion preview: ", result)
		quit(0 if result == OK else 1)


func play(figure: Node2D, ninja: Ninja) -> void:
	var last_x := ninja.position.x
	var run_phase := 0.0
	var idle_phase := 0.0
	var last_time := Time.get_ticks_msec()
	while is_instance_valid(ninja):
		await process_frame
		if Input.is_physical_key_pressed(KEY_ESCAPE):
			quit()
			return
		for index in range(STYLES.size()):
			if Input.is_physical_key_pressed(KEY_1 + index):
				style = STYLES[index]
		var now := Time.get_ticks_msec()
		var delta := float(now - last_time) / 1000.0
		last_time = now
		pose = ninja.visual_pose()
		var animated := (pose == &"idle" or pose == &"run") and ninja.is_on_floor() and not ninja.crouching
		ninja.visible = not animated
		figure.visible = animated
		if animated:
			face = ninja.facing
			figure.position = ninja.position
			if pose == &"run":
				run_phase = fposmod(run_phase + absf(ninja.position.x - last_x) / MOTION.RUN_CYCLE_DISTANCE, 1.0)
				phase = run_phase
			elif not paused:
				idle_phase = fposmod(idle_phase + delta / MOTION.IDLE_PERIOD, 1.0)
				phase = idle_phase
			figure.queue_redraw()
		last_x = ninja.position.x


func capture(figure: Node2D, output: String) -> Error:
	var origin := Vector2i(figure.get_global_transform_with_canvas().origin)
	var crop := Rect2i(origin - Vector2i(83, 132), DETAIL_SIZE)
	var detail := DETAIL_SIZE * 2
	var comparison := Image.create_empty(FRAME_SIZE.x * 2, FRAME_SIZE.y * CLIPS.size(), false, Image.FORMAT_RGBA8)
	var row := 0
	for motion in CLIPS:
		pose = motion
		face = -1.0 if pose == &"run" else 1.0
		var folder := output.path_join(motion)
		var result := DirAccess.make_dir_recursive_absolute(folder)
		if result != OK:
			return result
		var count: int = CLIPS[motion]
		for frame_number in range(count):
			phase = float(frame_number) / count
			var strip := Image.create_empty(detail.x * STYLES.size(), detail.y, false, Image.FORMAT_RGBA8)
			for column in range(STYLES.size()):
				style = STYLES[column]
				var frame := await screenshot(figure)
				if frame == null:
					return ERR_CANT_CREATE
				var zoom := frame.get_region(crop)
				zoom.resize(detail.x, detail.y, Image.INTERPOLATE_NEAREST)
				strip.blit_rect(zoom, Rect2i(Vector2i.ZERO, detail), Vector2i(detail.x * column, 0))
			result = strip.save_png(folder.path_join("%03d.png" % frame_number))
			if result != OK:
				return result
		style = HEADWEAR.Style.PALM_HAT
		phase = 0.5 if pose == &"idle" else 0.09
		for column in range(2):
			previous = column == 0
			var frame := await screenshot(figure)
			if frame == null:
				return ERR_CANT_CREATE
			comparison.blit_rect(frame, Rect2i(Vector2i.ZERO, FRAME_SIZE), Vector2i(column * FRAME_SIZE.x, row * FRAME_SIZE.y))
		previous = false
		row += 1
		print(pose, ": ", count, " frames")
	return comparison.save_png(output.path_join("trong-game.png"))


func screenshot(figure: Node2D) -> Image:
	figure.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	if frame == null or frame.get_size() != FRAME_SIZE:
		return null
	frame.convert(Image.FORMAT_RGBA8)
	return frame
