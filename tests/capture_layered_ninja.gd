extends SceneTree
## tools/godot_offscreen.sh --path . --script res://tests/capture_layered_ninja.gd -- <output.png>
## Pass --live instead of the output path for the interactive animation study.
## Pass --hat <output-directory> for the cloth cap comparison.
## Pass --forest-hat <output-directory> for the cap painted for the Forest sprite.

const FOREST := preload("res://demo/forest.tscn")
const RIG := preload("res://art/concepts/layered-ninja/rig.gd")
const FOREST_CAP := preload("res://art/concepts/layered-ninja/forest_cap.gd")
const FRAME_SIZE := Vector2i(960, 540)
const MOTIONS := [&"idle", &"idle", &"run", &"slash"]
const WEARABLES := [
	preload("res://items/data/cloth_hat.tres"),
	preload("res://items/data/cloth_armor.tres"),
	preload("res://items/data/grass_boots.tres"),
]

var motion := &"idle"
var facing := 1.0
var phase := 0.0
var layers := 0
var hat_style := RIG.HatStyle.CLOTH


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var arguments := OS.get_cmdline_user_args()
	var forest_cap := arguments.size() == 2 and arguments[0] == "--forest-hat"
	var compare_hats := arguments.size() == 2 and arguments[0] == "--hat"
	if (arguments.size() != 1 and not (compare_hats or forest_cap)) or DisplayServer.get_name() == "headless":
		printerr("Run with a graphics renderer. Pass an output path, --live, --hat <directory> or --forest-hat <directory> after --.")
		quit(2)
		return
	root.size = FRAME_SIZE
	SaveGame.path = "user://layered_ninja_preview.json"
	GameFeel.settings_path = "user://layered_ninja_preview.cfg"
	SaveGame.erase()
	var world := FOREST.instantiate()
	root.add_child(world)
	current_scene = world
	for enemy in world.enemies:
		enemy.retire()
	var ninja: Ninja = world.ninja
	ninja.respawn(Vector2(245.0, world.GROUND_Y))
	for index in range(8):
		await physics_frame
	world.set_physics_process(false)
	ninja.set_physics_process(false)

	var preview := Node2D.new()
	if forest_cap:
		ninja.add_child(preview)
		preview.draw.connect(func() -> void:
			FOREST_CAP.draw(preview, motion, facing, ninja.stride, hat_style == RIG.HatStyle.HELMET))
		await capture_hats(preview, arguments[1], ninja)
		return
	preview.position = ninja.position
	preview.draw.connect(func() -> void: RIG.draw(preview, motion, phase, facing, layers, hat_style))
	world.add_child(preview)
	if compare_hats:
		ninja.hide()
		await capture_hats(preview, arguments[1])
	elif arguments[0] == "--live":
		ninja.hide()
		await animate(preview)
	else:
		await capture(ninja, preview, arguments[0])


func animate(preview: Node2D) -> void:
	var previous_motion := motion
	var started := Time.get_ticks_msec()
	while is_instance_valid(preview):
		await process_frame
		if Input.is_physical_key_pressed(KEY_ESCAPE):
			quit()
			return
		for index in range(4):
			if Input.is_physical_key_pressed(KEY_1 + index):
				layers = index
		var across := Input.get_axis("move_left", "move_right")
		if across != 0.0:
			facing = signf(across)
		motion = &"slash" if Input.is_action_pressed("attack") else (&"run" if across != 0.0 else &"idle")
		if motion != previous_motion:
			started = Time.get_ticks_msec()
			previous_motion = motion
		var period := 2500.0
		if motion == &"run":
			period = 575.0
		elif motion == &"slash":
			period = 900.0
		phase = fposmod(float(Time.get_ticks_msec() - started) / period, 1.0)
		preview.queue_redraw()


func capture(ninja: Ninja, preview: Node2D, path: String) -> void:
	var frame_rect := Rect2i(Vector2i.ZERO, FRAME_SIZE)
	var sheet := Image.create_empty(FRAME_SIZE.x * 2, FRAME_SIZE.y * MOTIONS.size(), false, Image.FORMAT_RGBA8)
	for row in range(MOTIONS.size()):
		motion = MOTIONS[row]
		layers = 0 if row == 0 else 3
		facing = -1.0 if motion == &"run" else 1.0
		phase = 0.12 if motion == &"run" else 0.43
		ninja.facing = facing
		ninja.velocity.x = -180.0 if motion == &"run" else 0.0
		for item in WEARABLES:
			ninja.equipment.set_item(item.slot, item if layers > 0 else null)
		if motion == &"slash":
			ninja._start_attack()
			ninja.action_time = (ninja.swing.active_from + ninja.swing.active_to) * 0.5
		for column in range(2):
			ninja.visible = column == 0
			preview.visible = column == 1
			ninja.queue_redraw()
			preview.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var frame := root.get_texture().get_image()
			if frame == null or frame.get_size() != FRAME_SIZE:
				printerr("Expected a 960 × 540 game frame.")
				quit(1)
				return
			frame.convert(Image.FORMAT_RGBA8)
			sheet.blit_rect(frame, frame_rect, Vector2i(column * FRAME_SIZE.x, row * FRAME_SIZE.y))
	var result := sheet.save_png(path)
	if result != OK:
		printerr("Could not save comparison: ", result)
	quit(0 if result == OK else 1)


func capture_hats(preview: Node2D, output: String, atlas_actor: Ninja = null) -> void:
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		printerr("Could not create ", output)
		quit(1)
		return
	const HAT_MOTIONS := [&"idle", &"run", &"slash"]
	const PHASES := [0.49, 0.12, 0.43]
	const CROP_SIZE := Vector2i(136, 86)
	var close_size := CROP_SIZE * 3
	var closeups := Image.create_empty(close_size.x * 2, close_size.y * HAT_MOTIONS.size(), false, Image.FORMAT_RGBA8)
	var context := Image.create_empty(FRAME_SIZE.x * 2, FRAME_SIZE.y * HAT_MOTIONS.size(), false, Image.FORMAT_RGBA8)
	var canvas_origin := Vector2i(preview.get_global_transform_with_canvas().origin)
	var crop := Rect2i(canvas_origin - Vector2i(67, 115), CROP_SIZE)
	layers = 3
	for row in range(HAT_MOTIONS.size()):
		motion = HAT_MOTIONS[row]
		phase = PHASES[row]
		facing = -1.0 if motion == &"run" else 1.0
		if atlas_actor != null:
			atlas_actor.facing = facing
			atlas_actor.velocity.x = -180.0 if motion == &"run" else 0.0
			atlas_actor.stride = 0.55 if motion == &"run" else 0.0
			if motion == &"slash":
				atlas_actor._start_attack()
				atlas_actor.action_time = (atlas_actor.swing.active_from + atlas_actor.swing.active_to) * 0.5
			atlas_actor.queue_redraw()
		for column in range(2):
			hat_style = RIG.HatStyle.HELMET if column == 0 else RIG.HatStyle.CLOTH
			preview.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var frame := root.get_texture().get_image()
			if frame == null or frame.get_size() != FRAME_SIZE:
				printerr("Expected a 960 × 540 game frame.")
				quit(1)
				return
			frame.convert(Image.FORMAT_RGBA8)
			var detail := frame.get_region(crop)
			detail.resize(close_size.x, close_size.y, Image.INTERPOLATE_NEAREST)
			context.blit_rect(frame, Rect2i(Vector2i.ZERO, FRAME_SIZE), Vector2i(column * FRAME_SIZE.x, row * FRAME_SIZE.y))
			closeups.blit_rect(detail, Rect2i(Vector2i.ZERO, close_size), Vector2i(column * close_size.x, row * close_size.y))
	var result := closeups.save_png(output.path_join("can-canh.png"))
	if result == OK:
		result = context.save_png(output.path_join("trong-game.png"))
	if result != OK:
		printerr("Could not save hat comparison: ", result)
	quit(0 if result == OK else 1)
