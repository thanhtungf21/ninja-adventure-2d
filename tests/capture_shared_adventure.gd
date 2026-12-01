extends SceneTree
## Compares both entry points and verifies the shared player on a real door transition.

const DEMO := preload("res://demo/forest.tscn")
const ATLAS := preload("res://world/prototype/atlas.tscn")
const PREVIEW := preload("res://art/concepts/shared-adventure/preview.tscn")
const HAT := preload("res://items/data/cloth_hat.tres")
const POTION := preload("res://items/data/small_potion.tres")
const FRAME := Vector2i(960, 540)

var failures := 0
var output: String
var session_file: String


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		printerr("Pass one output directory and use a graphics renderer.")
		quit(2)
		return
	output = ProjectSettings.globalize_path(args[0])
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	root.size = FRAME
	var capture_id := "shared_adventure_%d" % OS.get_process_id()
	session_file = "user://%s_preview.json" % capture_id
	SaveGame.path = "user://%s_demo.json" % capture_id
	GameFeel.settings_path = "user://%s.cfg" % capture_id
	var demo := DEMO.instantiate()
	root.add_child(demo)
	var demo_frame := await shot()
	demo.free()

	var atlas := ATLAS.instantiate()
	atlas.save_path = "user://%s_atlas.cfg" % capture_id
	root.add_child(atlas)
	var atlas_frame := await shot()
	atlas.free()

	var world := new_preview()
	var hub_frame := await shot()
	await enter_forest(world)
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
	var canopy_frame := await shot()
	check(canopy_frame.save_png(output.path_join("hud-tren-tan-cay.png")) == OK, "canopy frame saved")

	world.menu.open(world.menu.Tab.BAG)
	var inventory_frame := await shot()
	check(inventory_frame.save_png(output.path_join("tui-do-sau-chuyen-phong.png")) == OK, "inventory frame saved")
	world.menu.close()
	await cross_chasm(world)
	world._save()
	world.free()
	world = new_preview()
	await ticks(6)
	check(world.room == &"village" and world.ninja.health.current == hp, "one save resumes at the hub checkpoint with saved health")
	check(world.ninja.inventory.count_of(POTION) == 1 and world.ninja.equipment.get_item(ItemData.Slot.HAT) == HAT
		and world.ninja.has_skill(&"wind_dash") and world.ninja.has_skill(Ninja.DOUBLE_JUMP_ID),
		"one save restores bag, equipment and unlocks")
	for path in [session_file, SaveGame.path, GameFeel.settings_path, "user://%s_atlas.cfg" % capture_id]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("Shared adventure: %s" % ("PASS" if failures == 0 else "%d FAILED" % failures))
	quit(0 if failures == 0 else 1)


func new_preview() -> Node2D:
	var world := PREVIEW.instantiate()
	world.session_path = session_file
	root.add_child(world)
	return world


func enter_forest(world: Node2D) -> void:
	world._place(Vector2(879, 447))
	await ticks(2)
	Input.action_press(&"tab_next")
	await ticks(2)
	Input.action_release(&"tab_next")
	await wait_for_room(world, &"forest_gate")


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
