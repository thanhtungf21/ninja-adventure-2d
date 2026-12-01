extends SceneTree
## tools/godot_offscreen.sh --path . --script res://tests/capture_running_attack.gd -- <output.png>

const TRAIL := preload("res://art/concepts/running-attack/trail.gd")
const FOREST := preload("res://demo/forest.tscn")
const FRAME_SIZE := Vector2i(960, 540)
const SAMPLES := [0.14, 0.38, 0.70]


func _initialize() -> void:
	capture.call_deferred()


func capture() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 1 or DisplayServer.get_name() == "headless":
		printerr("Run with a graphics renderer and provide one PNG output path after --.")
		quit(2)
		return
	root.size = FRAME_SIZE
	SaveGame.path = "user://running_attack_preview.json"
	GameFeel.settings_path = "user://running_attack_preview.cfg"
	SaveGame.erase()
	var world := FOREST.instantiate()
	root.add_child(world)
	current_scene = world
	var ninja: Ninja = world.ninja
	for enemy in world.enemies:
		if enemy != world.enemies[1]:
			enemy.retire()
		else:
			enemy.set_physics_process(false)
			enemy.position.x = 529.0
	ninja.respawn(Vector2(430.0, world.GROUND_Y))
	for index in range(8):
		await physics_frame
	world.set_physics_process(false)
	ninja.set_physics_process(false)
	ninja.facing = 1.0
	ninja.velocity.x = ninja.stats.move_speed
	ninja._start_attack()

	var behind := Node2D.new()
	behind.show_behind_parent = true
	behind.draw.connect(func() -> void:
		TRAIL.draw_foot_trail(behind, ninja.action_dir, ninja.action_time / ninja.action_length))
	ninja.add_child(behind)
	var in_front := Node2D.new()
	in_front.draw.connect(func() -> void:
		if ninja.swing.is_active(ninja.action_time):
			var progress := inverse_lerp(ninja.swing.active_from, ninja.swing.active_to, ninja.action_time)
			TRAIL.draw_blade_accent(in_front, ninja.action_dir, ninja.swing, progress))
	ninja.add_child(in_front)

	var frame_rect := Rect2i(Vector2i.ZERO, FRAME_SIZE)
	var sheet := Image.create_empty(FRAME_SIZE.x * 2, FRAME_SIZE.y * SAMPLES.size(), false, Image.FORMAT_RGBA8)
	for row in range(SAMPLES.size()):
		ninja.action_time = ninja.action_length * SAMPLES[row]
		ninja.position.x = 426.0 + ninja.velocity.x * ninja.action_time
		world.update_camera()
		ninja.queue_redraw()
		for column in range(2):
			behind.visible = column == 1
			in_front.visible = column == 1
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
