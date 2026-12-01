extends SceneTree
## Verifies the production entry point. Pass a directory with a renderer to capture comparisons.

const DEMO := preload("res://demo/forest.tscn")
const ATLAS := preload("res://world/prototype/atlas.tscn")
const HAT := preload("res://items/data/cloth_hat.tres")
const POTION := preload("res://items/data/small_potion.tres")
const FRAME := Vector2i(960, 540)

var failures := 0
var output: String
var session_file: String
var migration_file: String
var atlas_file: String
var adventure: PackedScene


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 1 or (args.size() == 1 and DisplayServer.get_name() == "headless"):
		printerr("Pass one output directory only when using a graphics renderer.")
		quit(2)
		return
	if not args.is_empty():
		output = ProjectSettings.globalize_path(args[0])
		if DirAccess.make_dir_recursive_absolute(output) != OK:
			quit(2)
			return
	var main: String = ProjectSettings.get_setting("application/run/main_scene")
	if main != "res://world/adventure/adventure.tscn":
		printerr("FAIL: The main scene must open the shared adventure.")
		quit(1)
		return
	adventure = load(main)
	root.size = FRAME
	var capture_id := "shared_adventure_%d" % OS.get_process_id()
	session_file = "user://%s_session.json" % capture_id
	migration_file = "user://%s_migration.json" % capture_id
	atlas_file = "user://%s_atlas.cfg" % capture_id
	SaveGame.path = "user://%s_demo.json" % capture_id
	GameFeel.settings_path = "user://%s.cfg" % capture_id
	var demo_frame: Image
	var atlas_frame: Image
	if not output.is_empty():
		var demo := DEMO.instantiate()
		root.add_child(demo)
		demo_frame = await shot()
		demo.free()
		var atlas := ATLAS.instantiate()
		atlas.save_path = atlas_file
		root.add_child(atlas)
		atlas_frame = await shot()
		atlas.free()

	var world := new_adventure(session_file)
	check(world.room == &"village" and world.ninja.equipment.get_item(ItemData.Slot.WEAPON) != null,
		"a fresh game starts in Làng Đồi Gió with the demo weapon")
	var hub_frame: Image
	if not output.is_empty():
		hub_frame = await shot()
	await enter_forest(world)
	if not output.is_empty():
		var forest_frame := await shot()
		check(save_pair(atlas_frame, hub_frame, "so-sanh-hub.png") == OK, "hub comparison saved")
		check(save_pair(demo_frame, forest_frame, "so-sanh-hud-va-chien-dau.png") == OK, "HUD and combat comparison saved")

	var ninja: Ninja = world.ninja
	world._place(Vector2(307, 429))
	await ticks(3)
	var initial_hp: int = world.encounter.health.current
	Input.action_press(&"attack")
	await ticks(2)
	Input.action_release(&"attack")
	await ticks(42)
	check(world.encounter.health.current < initial_hp, "demo attack damages the forest enemy")
	await complete_dash_quest(world)

	ninja.equipment.set_item(ItemData.Slot.HAT, HAT)
	ninja.inventory.add(POTION)
	ninja.health.damage(12)
	ninja.caster.mana = 24.0
	var hp := ninja.health.current
	world._enter(&"forest_gate", &"")
	world._place(Vector2(928, 429))
	Input.action_press(&"move_right")
	await wait_for_room(world, &"forest_steps")
	Input.action_release(&"move_right")
	check(world.ninja == ninja and world.hud.ninja == ninja and world.menu.ninja == ninja, "same ninja and HUD after room change")
	check(ninja.health.current == hp and ninja.caster.mana < 40.0 and ninja.has_skill(&"wind_dash"), "health, mana and skill survive crossing")
	check(ninja.inventory.count_of(POTION) == 1 and ninja.equipment.get_item(ItemData.Slot.HAT) == HAT, "bag and equipment survive crossing")

	world._place(Vector2(1240, 429))
	Input.action_press(&"menu_up")
	await ticks(65)
	Input.action_release(&"menu_up")
	check(world.runner.climbing and absf(ninja.position.y - 304.0) < 2.0, "ninja can reach and hold the pole top")
	world._place(Vector2(1500, 429))
	Input.action_press(&"menu_up")
	await wait_for_room(world, &"forest_canopy", 255)
	Input.action_release(&"menu_up")
	check(world.ninja == ninja and world.room == &"forest_canopy", "tree traversal keeps the same ninja in the canopy")
	world._place(Vector2(628, 299))
	if not output.is_empty():
		var canopy_frame := await shot()
		check(canopy_frame.save_png(output.path_join("hud-tren-tan-cay.png")) == OK, "canopy frame saved")

	world.menu.open(world.menu.Tab.BAG)
	if not output.is_empty():
		var inventory_frame := await shot()
		check(inventory_frame.save_png(output.path_join("tui-do-sau-chuyen-phong.png")) == OK, "inventory frame saved")
	world.menu.close()
	await cross_chasm(world)
	world._enter(&"forest_gate", &"Village")
	world._place(Vector2(90, 429))
	await interact()
	await wait_for_room(world, &"village")
	check(world.ninja == ninja and world.room == &"village", "returning through the village gate preserves the session")
	world._save()
	world.free()
	world = new_adventure(session_file)
	await ticks(6)
	check(world.room == &"village" and world.ninja.health.current == hp, "one save resumes at the hub checkpoint with saved health")
	check(world.ninja.inventory.count_of(POTION) == 1 and world.ninja.equipment.get_item(ItemData.Slot.HAT) == HAT
		and world.ninja.has_skill(&"wind_dash") and world.ninja.has_skill(Ninja.DOUBLE_JUMP_ID),
		"one save restores bag, equipment and unlocks")
	world._enter(&"forest_lantern", &"Lantern")
	await interact()
	world.ninja.health.damage(world.ninja.health.current)
	await ticks(30)
	check(world.room == &"forest_lantern" and not world.ninja.health.is_dead()
		and world.ninja.has_skill(&"wind_dash"), "death returns to the activated checkpoint with progress intact")
	await check_migration(world)
	for path in [session_file, migration_file, SaveGame.path, GameFeel.settings_path, atlas_file]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("Shared adventure: %s" % ("PASS" if failures == 0 else "%d FAILED" % failures))
	quit(0 if failures == 0 else 1)


func new_adventure(path: String, migrate := false) -> Node2D:
	var world := adventure.instantiate()
	world.session_path = path
	world.migrate_legacy_saves = migrate
	world.legacy_demo_path = SaveGame.path
	world.save_path = atlas_file
	root.add_child(world)
	return world


func enter_forest(world: Node2D) -> void:
	world._place(Vector2(879, 447))
	await interact()
	await wait_for_room(world, &"forest_gate")


func interact() -> void:
	await ticks(2)
	Input.action_press(&"tab_next")
	await ticks(2)
	Input.action_release(&"tab_next")


func check_migration(world: Node2D) -> void:
	check(SaveGame.write({
		"bag": world.ninja.inventory.to_save(),
		"equipment": world.ninja.equipment.to_save(),
		"progression": world.ninja.progression.to_save(),
		"skills": world.ninja.caster.to_save(),
		"quest_beetle_down": true,
		"traversal_unlocked": true,
		"completed": true,
	}), "legacy demo fixture saved")
	var demo_before := FileAccess.get_file_as_string(SaveGame.path)
	world.free()
	var legacy := ConfigFile.new()
	legacy.set_value("world", "version", 2)
	legacy.set_value("world", "checkpoint_biome", &"cave")
	legacy.set_value("world", "checkpoint_marker", &"Lantern")
	legacy.set_value("world", "visited", [&"village", &"forest", &"cave"])
	legacy.set_value("world", "skills", [&"wall"])
	legacy.set_value("world", "shortcut_open", true)
	check(legacy.save(atlas_file) == OK, "legacy atlas fixture saved")
	var atlas_before := FileAccess.get_file_as_string(atlas_file)
	var migrated := new_adventure(migration_file, true)
	check(migrated.room == &"cave" and migrated.shortcut_open and migrated.skills.has(&"wall"),
		"migration preserves the atlas checkpoint, shortcut and skill")
	check(migrated.ninja.inventory.count_of(POTION) == 1
		and migrated.ninja.equipment.get_item(ItemData.Slot.HAT) == HAT
		and migrated.ninja.has_skill(Ninja.DOUBLE_JUMP_ID) and not migrated.ninja.finished,
		"migration carries demo gear and skills into an active session")
	check(FileAccess.file_exists(migration_file)
		and FileAccess.get_file_as_string(SaveGame.path) == demo_before
		and FileAccess.get_file_as_string(atlas_file) == atlas_before, "migration writes its own file and preserves the originals")
	migrated.free()
	legacy.set_value("world", "checkpoint_biome", &"village")
	check(legacy.save(atlas_file) == OK, "legacy atlas fixture updated")
	migrated = new_adventure(migration_file, true)
	check(migrated.room == &"cave", "the existing adventure save takes precedence over legacy files")
	var ninja: Ninja = migrated.ninja
	migrated._place(Vector2(867, 266))
	await interact()
	await wait_for_room(migrated, &"village")
	check(migrated.ninja == ninja and migrated.hud.ninja == ninja, "cave shortcut returns to the same hub session")
	migrated._open_map(true)
	check(migrated.world_map.visible and not migrated.hud.visible, "opening the world map suspends the HUD")
	migrated.world_map.hide()
	check(migrated.hud.visible, "closing the world map restores the HUD")
	Input.action_press(&"restart")
	await ticks(2)
	Input.action_release(&"restart")
	await wait_for_room(migrated, &"cave")
	check(migrated.ninja == ninja and ninja.has_skill(&"wind_dash"), "R returns to the valid checkpoint without clearing progress")
	migrated.free()
	DirAccess.remove_absolute(atlas_file)
	DirAccess.remove_absolute(migration_file)
	migrated = new_adventure(migration_file, true)
	check(migrated.room == &"village" and migrated.ninja.has_skill(Ninja.DOUBLE_JUMP_ID),
		"legacy demo without an atlas checkpoint migrates to the default hub")
	migrated.free()


func complete_dash_quest(world: Node2D) -> void:
	world._enter(&"forest_hollow", &"")
	var beetle: Enemy = world.encounter
	beetle.set_physics_process(false)
	world._place(beetle.position - Vector2(46, 1))
	await ticks(5)
	for swing in range(7):
		if beetle.is_defeated():
			break
		Input.action_press(&"attack")
		await ticks(2)
		Input.action_release(&"attack")
		await ticks(32)
	check(beetle.is_defeated(), "demo attacks defeat the quest beetle")
	world._place(beetle.position)
	await ticks(5)
	check(world.ninja.has_skill(&"wind_dash"), "walking onto the bark shard unlocks the demo dash")


func cross_chasm(world: Node2D) -> void:
	world._enter(&"forest_chasm", &"")
	world._place(Vector2(551, 429))
	world.ninja.caster.mana = 40.0
	await ticks(5)
	Input.action_press(&"move_right")
	Input.action_press(&"jump")
	await ticks(26)
	Input.action_release(&"jump")
	Input.action_press(&"skill_1")
	await ticks(2)
	Input.action_release(&"skill_1")
	await ticks(40)
	Input.action_release(&"move_right")
	check(world.room == &"forest_chasm" and world.ninja.position.x >= 820.0 and world.ninja.is_on_floor(),
		"demo jump and dash reach the far bank")
	check(world.ninja.has_skill(Ninja.DOUBLE_JUMP_ID), "landing on the far bank unlocks double jump")


func wait_for_room(world: Node2D, room: StringName, limit := 55) -> void:
	for index in range(limit):
		if world.room == room and not world.transitioning:
			return
		await physics_frame
	check(false, "arrive in %s" % room)


func shot() -> Image:
	await ticks(8)
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func ticks(count: int) -> void:
	if paused:
		for index in range(count):
			await process_frame
	else:
		for index in range(count):
			await physics_frame


func check(passed: bool, message: String) -> void:
	if not passed:
		failures += 1
		printerr("FAIL: ", message)


func save_pair(before: Image, after: Image, name: String) -> Error:
	var pair := Image.create_empty(FRAME.x * 2, FRAME.y, false, Image.FORMAT_RGBA8)
	for frame in [before, after]:
		frame.convert(Image.FORMAT_RGBA8)
	pair.blit_rect(before, Rect2i(Vector2i.ZERO, FRAME), Vector2i.ZERO)
	pair.blit_rect(after, Rect2i(Vector2i.ZERO, FRAME), Vector2i(FRAME.x, 0))
	return pair.save_png(output.path_join(name))
