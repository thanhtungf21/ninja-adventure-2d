extends SceneTree
## Runs an isolated A/B preview on the forest map. Pass --live or an output directory.

const FOREST := preload("res://demo/forest.tscn")
const ACTOR := preload("res://art/actor_art.gd")
const RUN := preload("res://art/concepts/ground-run/run_cycle.gd")
const FRAME_SIZE := Vector2i(960, 540)
const DETAIL_SIZE := Vector2i(136, 112)
const FRAME_COUNT := 24
const HAT := preload("res://items/data/palm_hat.tres")
const ARMOR := preload("res://items/data/cloth_armor.tres")
const BOOTS := preload("res://items/data/grass_boots.tres")

var figure := Node2D.new()
var ninja: Ninja
var candidate := true
var phase := 0.0
var pace := 1.0


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		printerr("Pass --live or a frame output directory. A graphics renderer is required.")
		quit(2)
		return
	if not check_foot_contact():
		printerr("Ground run: inconsistent contact or loop.")
		quit(1)
		return
	root.size = FRAME_SIZE
	GameFeel.settings_path = "user://ground_run_preview.cfg"
	var world := FOREST.instantiate()
	world.practice_mode = true
	root.add_child(world)
	current_scene = world
	for enemy in world.enemies:
		enemy.retire()
	ninja = world.ninja
	ninja.respawn(Vector2(221.0, world.GROUND_Y))
	for index in range(8):
		await physics_frame
	figure.draw.connect(draw_run)
	world.add_child(figure)
	figure.position = ninja.position
	if args[0] == "--live":
		await play()
		return
	world.set_physics_process(false)
	ninja.set_physics_process(false)
	ninja.hide()
	var result := await capture(args[0])
	if result != OK:
		printerr("Ground run capture failed: ", result)
	quit(0 if result == OK else 1)


func draw_run() -> void:
	if candidate:
		RUN.draw(figure, ninja.equipment, ninja.facing, phase, pace)
	else:
		ACTOR.ninja(figure, ninja.equipment.get_item(ItemData.Slot.WEAPON), ninja.facing, &"run",
			0.0, ninja.equipment, false, 2.0, Vector2.ZERO, 0.0, 0.0, phase)


func play() -> void:
	root.title = "Rừng Bờ Suối | 1 Hiện tại · 2 Bản thử · 3 Bộ trang bị · 4 Trang phục gốc"
	while is_instance_valid(ninja):
		await process_frame
		if Input.is_physical_key_pressed(KEY_ESCAPE):
			quit()
			return
		if Input.is_physical_key_pressed(KEY_1):
			candidate = false
		elif Input.is_physical_key_pressed(KEY_2):
			candidate = true
		if Input.is_physical_key_pressed(KEY_3) and ninja.equipment.get_item(ItemData.Slot.HAT) != HAT:
			set_gear(true)
		elif Input.is_physical_key_pressed(KEY_4):
			set_gear(false)
		var preview := candidate and ninja.visual_pose() == &"run" and ninja.is_on_floor() \
			and ninja.action == Ninja.Action.NONE and not ninja.crouching and ninja.invuln <= 0.0
		ninja.visible = not preview
		figure.visible = preview
		if preview:
			phase = ninja.run_phase
			pace = clampf(absf(ninja.get_real_velocity().x) / ninja.stats.move_speed, 0.0, 1.0)
			figure.position = ninja.position
			figure.queue_redraw()


func capture(output: String) -> Error:
	var result := DirAccess.make_dir_recursive_absolute(output.path_join("run"))
	if result != OK:
		return result
	var origin := Vector2i(figure.get_global_transform_with_canvas().origin)
	var crop := Rect2i(origin - Vector2i(68, 102), DETAIL_SIZE)
	var comparison := Image.create_empty(FRAME_SIZE.x * 2, FRAME_SIZE.y, false, Image.FORMAT_RGBA8)
	for index in range(FRAME_COUNT):
		phase = float(index) / FRAME_COUNT
		var strip := Image.create_empty(DETAIL_SIZE.x * 4, DETAIL_SIZE.y * 4, false, Image.FORMAT_RGBA8)
		for row in range(2):
			set_gear(row == 1)
			ninja.facing = 1.0 if row == 0 else -1.0
			for column in range(2):
				candidate = column == 1
				figure.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				var frame := root.get_texture().get_image()
				if frame == null or frame.get_size() != FRAME_SIZE or not Rect2i(Vector2i.ZERO, FRAME_SIZE).encloses(crop):
					return ERR_CANT_CREATE
				frame.convert(Image.FORMAT_RGBA8)
				if row == 0 and index == 11:
					comparison.blit_rect(frame, Rect2i(Vector2i.ZERO, FRAME_SIZE), Vector2i(column * FRAME_SIZE.x, 0))
				var detail := frame.get_region(crop)
				detail.resize(DETAIL_SIZE.x * 2, DETAIL_SIZE.y * 2, Image.INTERPOLATE_NEAREST)
				strip.blit_rect(detail, Rect2i(Vector2i.ZERO, detail.get_size()),
					Vector2i(column * detail.get_width(), row * detail.get_height()))
		result = strip.save_png(output.path_join("run/%03d.png" % index))
		if result != OK:
			return result
	print("Ground run: %d comparison frames rendered." % FRAME_COUNT)
	return comparison.save_png(output.path_join("trong-game.png"))


func set_gear(equipped: bool) -> void:
	ninja.equipment.set_item(ItemData.Slot.HAT, HAT if equipped else null)
	ninja.equipment.set_item(ItemData.Slot.ARMOR, ARMOR if equipped else null)
	ninja.equipment.set_item(ItemData.Slot.BOOTS, BOOTS if equipped else null)


func check_foot_contact() -> bool:
	for index in range(17):
		var planted := RUN.CONTACT * float(index) / 16.0
		var ankle := RUN.ankle_at(planted, 1.0)
		if not is_equal_approx(ankle.x * RUN.BODY_SCALE + planted * ACTOR.RunCycle.RUN_CYCLE_DISTANCE,
				RUN.LAND_X * RUN.BODY_SCALE) or not is_equal_approx(ankle.y, RUN.ANKLE_Y):
			return false
	var next_contact := RUN.ankle_at(0.0, 1.0)
	return RUN.ankle_at(1.0, 1.0).is_equal_approx(next_contact) \
		and RUN.ankle_at(0.46, 1.0).y < RUN.ANKLE_Y \
		and RUN.ankle_at(0.96, 1.0).y < RUN.ANKLE_Y
