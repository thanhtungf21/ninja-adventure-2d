extends SceneTree
## Capture the demo and the proposed opening side by side, then survey the eight rooms.

const DEMO := preload("res://demo/forest.tscn")
const PREVIEW := preload("res://art/concepts/forest-start/preview.tscn")
const ATLAS := preload("res://world/prototype/atlas.tscn")
const FRAME := Vector2i(960, 540)
const TILE := Vector2i(480, 270)
const ROOMS := [
	[&"forest_steps", Vector2(900, 349)], [&"forest_canopy", Vector2(700, 299)],
	[&"forest_lantern", Vector2(300, 429)], [&"forest_hollow", Vector2(400, 429)],
	[&"forest_chasm", Vector2(500, 429)], [&"forest_flood", Vector2(700, 399)],
	[&"forest_roots", Vector2(800, 399)],
]


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		printerr("Pass one output directory and run with a graphics renderer.")
		quit(2)
		return
	var output := ProjectSettings.globalize_path(args[0])
	var result := DirAccess.make_dir_recursive_absolute(output)
	if result != OK:
		quit(result)
		return
	root.size = FRAME
	var capture_id := "forest_start_capture_%s" % OS.get_process_id()
	SaveGame.path = "user://%s.json" % capture_id
	GameFeel.settings_path = "user://%s.cfg" % capture_id
	var demo := DEMO.instantiate()
	root.add_child(demo)
	var current := await frame_image()
	demo.free()

	var preview := PREVIEW.instantiate()
	root.add_child(preview)
	var proposed := await frame_image()
	var ninja: Ninja = preview.ninja
	if not ninja.is_on_floor() or absf(ninja.position.x - preview.START.x) > 1.0:
		printerr("Preview did not start on safe ground at Cửa Rừng.")
		quit(1)
		return
	preview.wide_view = true
	var wide := await frame_image()
	Input.action_press(&"move_right")
	for index in range(15):
		await physics_frame
	Input.action_release(&"move_right")
	if ninja.position.x <= preview.START.x + 12.0 or ninja.visual_pose() != &"run":
		printerr("Ninja did not start running in the preview.")
		quit(1)
		return
	preview.free()

	result = save_pair(current, proposed, output.path_join("so-sanh-khoi-dong.png"))
	if result == OK:
		result = save_pair(proposed, wide, output.path_join("so-sanh-goc-nhin.png"))
	if result != OK:
		quit(result)
		return

	var overview := Image.create_empty(TILE.x * 4, TILE.y * 2, false, Image.FORMAT_RGBA8)
	place(overview, wide, TILE, Vector2i.ZERO)
	var atlas := ATLAS.instantiate()
	atlas.save_path = "user://%s_atlas.cfg" % capture_id
	root.add_child(atlas)
	atlas.flags.append(&"forest_rope")
	for index in range(ROOMS.size()):
		var room: Array = ROOMS[index]
		atlas._enter(room[0], &"")
		atlas.runner.place(room[1])
		atlas._follow_camera()
		var tile_index := index + 1
		place(overview, await frame_image(), TILE, Vector2i(tile_index % 4, tile_index >> 2) * TILE)
	result = overview.save_png(output.path_join("tam-canh-trong-game.png"))
	for path in [SaveGame.path, GameFeel.settings_path, atlas.save_path]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("Forest start preview: grounded spawn, normal running, eight room captures.")
	quit(result)


func frame_image() -> Image:
	for index in range(8):
		await physics_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func save_pair(left: Image, right: Image, path: String) -> Error:
	var pair := Image.create_empty(FRAME.x * 2, FRAME.y, false, Image.FORMAT_RGBA8)
	place(pair, left, FRAME, Vector2i.ZERO)
	place(pair, right, FRAME, Vector2i(FRAME.x, 0))
	return pair.save_png(path)


func place(sheet: Image, view: Image, size: Vector2i, offset: Vector2i) -> void:
	var tile := view.duplicate() as Image
	tile.convert(Image.FORMAT_RGBA8)
	if tile.get_size() != size:
		tile.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
	sheet.blit_rect(tile, Rect2i(Vector2i.ZERO, size), offset)
