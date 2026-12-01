extends SceneTree
## tools/godot_offscreen.sh --path . --script res://tests/capture_fitted_equipment.gd -- <output.png>

const FOREST := preload("res://demo/forest.tscn")
const OUTFIT := preload("res://art/concepts/fitted-equipment/outfit.gd")
const FRAME_SIZE := Vector2i(960, 540)
const WEARABLES := [
	preload("res://items/data/cloth_hat.tres"),
	preload("res://items/data/cloth_armor.tres"),
	preload("res://items/data/grass_boots.tres"),
]
const POSES := [&"idle", &"run", &"slash"]


func _initialize() -> void:
	capture.call_deferred()


func capture() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 1 or DisplayServer.get_name() == "headless":
		printerr("Run with a graphics renderer and provide one PNG output path after --.")
		quit(2)
		return
	root.size = FRAME_SIZE
	SaveGame.path = "user://fitted_equipment_preview.json"
	GameFeel.settings_path = "user://fitted_equipment_preview.cfg"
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
	for item in WEARABLES:
		ninja.equipment.set_item(item.slot, item)
	world.update_hud()
	world.hud.set_process(false)

	var outfit := Node2D.new()
	ninja.add_child(outfit)
	outfit.draw.connect(func() -> void:
		OUTFIT.draw(outfit, ninja.visual_pose(), ninja.action_dir if ninja.action == Ninja.Action.ATTACK else ninja.facing))
	var frame_rect := Rect2i(Vector2i.ZERO, FRAME_SIZE)
	var sheet := Image.create_empty(FRAME_SIZE.x * 2, FRAME_SIZE.y * POSES.size(), false, Image.FORMAT_RGBA8)
	for row in range(POSES.size()):
		ninja.facing = -1.0 if POSES[row] == &"run" else 1.0
		ninja.velocity.x = -180.0 if POSES[row] == &"run" else 0.0
		ninja.stride = 0.0
		if POSES[row] == &"slash":
			ninja._start_attack()
			ninja.action_time = (ninja.swing.active_from + ninja.swing.active_to) * 0.5
		for column in range(2):
			for item in WEARABLES:
				ninja.equipment.set_item(item.slot, item if column == 0 else null)
			outfit.visible = column == 1
			outfit.queue_redraw()
			ninja.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var frame := root.get_texture().get_image()
			if frame == null or frame.get_size() != FRAME_SIZE:
				printerr("Expected a 960 × 540 game frame.")
				quit(1)
				return
			frame.convert(Image.FORMAT_RGBA8)
			sheet.blit_rect(frame, frame_rect, Vector2i(column * FRAME_SIZE.x, row * FRAME_SIZE.y))
	var result := sheet.save_png(arguments[0])
	if result != OK:
		printerr("Could not save comparison: ", result)
	quit(0 if result == OK else 1)
