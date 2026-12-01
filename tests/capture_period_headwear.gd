extends SceneTree
## tools/godot_offscreen.sh --path . --script res://tests/capture_period_headwear.gd -- <output-directory>

const FOREST := preload("res://demo/forest.tscn")
const HEADWEAR := preload("res://art/concepts/layered-ninja/period_headwear.gd")
const FRAME_SIZE := Vector2i(960, 540)
const CROP_SIZE := Vector2i(154, 103)
const STYLES := [HEADWEAR.Style.CLOTH_CAP, HEADWEAR.Style.HEAD_WRAP,
	HEADWEAR.Style.PALM_HAT, HEADWEAR.Style.GUARD_HELMET]
const POSES := [&"idle", &"run", &"slash"]

var pose := &"idle"
var face := 1.0
var stride := 0.0
var style := HEADWEAR.Style.CLOTH_CAP
var centered := true


func _initialize() -> void:
	capture.call_deferred()


func capture() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 1 or DisplayServer.get_name() == "headless":
		printerr("Run with a graphics renderer and provide a directory after --.")
		quit(2)
		return
	var output := arguments[0]
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		printerr("Could not create ", output)
		quit(1)
		return
	root.size = FRAME_SIZE
	SaveGame.path = "user://period_headwear_preview.json"
	GameFeel.settings_path = "user://period_headwear_preview.cfg"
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
	ninja.hide()

	var figure := Node2D.new()
	figure.position = ninja.position
	figure.draw.connect(func() -> void: HEADWEAR.draw(figure, style, pose, face, stride, centered))
	world.add_child(figure)
	var actor_screen := Vector2i(figure.get_global_transform_with_canvas().origin)
	var crop := Rect2i(actor_screen - Vector2i(75, 132), CROP_SIZE)
	var zoomed := CROP_SIZE * 2
	var closeups := Image.create_empty(zoomed.x * STYLES.size(), zoomed.y * POSES.size(), false, Image.FORMAT_RGBA8)
	var context := Image.create_empty(FRAME_SIZE.x * STYLES.size(), FRAME_SIZE.y * POSES.size(), false, Image.FORMAT_RGBA8)
	for row in range(POSES.size()):
		pose = POSES[row]
		face = -1.0 if pose == &"run" else 1.0
		stride = 0.55 if pose == &"run" else 0.0
		for column in range(STYLES.size()):
			style = STYLES[column]
			var frame := await screenshot(figure)
			if frame == null:
				quit(1)
				return
			var detail := frame.get_region(crop)
			detail.resize(zoomed.x, zoomed.y, Image.INTERPOLATE_NEAREST)
			context.blit_rect(frame, Rect2i(Vector2i.ZERO, FRAME_SIZE), Vector2i(column * FRAME_SIZE.x, row * FRAME_SIZE.y))
			closeups.blit_rect(detail, Rect2i(Vector2i.ZERO, zoomed), Vector2i(column * zoomed.x, row * zoomed.y))
	var result := closeups.save_png(output.path_join("can-canh.png"))
	if result == OK:
		result = context.save_png(output.path_join("trong-game.png"))
	if result == OK:
		result = await capture_alignment(figure, crop, output)
	if result != OK:
		printerr("Could not save the comparison: ", result)
	quit(0 if result == OK else 1)


func screenshot(figure: Node2D) -> Image:
	figure.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	if frame == null or frame.get_size() != FRAME_SIZE:
		printerr("Expected a 960 × 540 game frame.")
		return null
	frame.convert(Image.FORMAT_RGBA8)
	return frame


func capture_alignment(figure: Node2D, crop: Rect2i, output: String) -> Error:
	pose = &"idle"
	face = 1.0
	stride = 0.0
	var size := crop.size * 3
	var sheet := Image.create_empty(size.x * 2, size.y * (STYLES.size() - 1), false, Image.FORMAT_RGBA8)
	for row in range(STYLES.size() - 1):
		style = STYLES[row + 1]
		for column in range(2):
			centered = column == 1
			var frame := await screenshot(figure)
			if frame == null:
				return ERR_CANT_CREATE
			var detail := frame.get_region(crop)
			detail.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
			sheet.blit_rect(detail, Rect2i(Vector2i.ZERO, size), Vector2i(column * size.x, row * size.y))
	return sheet.save_png(output.path_join("can-chinh.png"))
