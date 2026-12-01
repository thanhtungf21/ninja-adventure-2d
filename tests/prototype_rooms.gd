extends SceneTree
## Headless test for the multi-room forest in the map prototype. Run from the project root:
##   godot --headless --path . --script res://tests/prototype_rooms.gd

const ATLAS := preload("res://world/prototype/atlas.tscn")
const Marker := preload("res://world/prototype/map_marker.gd")
const SAVE := "user://prototype_rooms_test.cfg"

var atlas: Node2D
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	_erase()
	atlas = _spawn()
	await frames(5)
	test_room_graph()
	await test_walk_between_rooms()
	await test_training_pole()
	await test_climb_and_drop()
	await test_chasm_falls_into_flood()
	await test_chasm_needs_dash()
	await test_shortcut_opens_from_inside()
	await test_flood_water()
	await test_region_exits()
	test_region_map()
	atlas.queue_free()
	await frames(2)
	await test_legacy_save()
	_erase()
	print("prototype rooms: %s" % ("OK" if failures == 0 else "%d FAILED" % failures))
	quit(1 if failures > 0 else 0)


func _spawn() -> Node2D:
	var instance: Node2D = ATLAS.instantiate()
	instance.save_path = SAVE
	root.add_child(instance)
	return instance


func _erase() -> void:
	if FileAccess.file_exists(SAVE):
		DirAccess.remove_absolute(SAVE)


## Every ladder leaving a room continues in the next room, and walkable edges line up.
func test_room_graph() -> void:
	var forest: Array = atlas.regions[&"forest"].rooms
	check(forest.size() == 8, "forest has 8 rooms")
	for id: StringName in forest:
		var scene: Node2D = atlas.MAPS[id].instantiate()
		var offset: Vector2 = atlas.room_offset(id)
		var size: Vector2 = scene.room_size
		for child in scene.get_children():
			if child is Marker and child.kind in [Marker.Kind.LADDER, Marker.Kind.TREE]:
				var top: float = child.position.y - child.height
				if top < -6.0:
					var above: StringName = atlas._room_at(&"forest", offset + Vector2(child.position.x, -30))
					check(not above.is_empty() and _ladder_at(above, offset + Vector2(child.position.x, -6)),
						"%s/%s continues into the room above" % [id, child.name])
				if child.position.y > size.y:
					var below: StringName = atlas._room_at(&"forest", offset + Vector2(child.position.x, size.y + 30))
					check(not below.is_empty(), "%s/%s rises from a room below" % [id, child.name])
		for side in [-1, 1]:
			var x: float = -30.0 if side < 0 else size.x + 30.0
			var neighbour: StringName = atlas._room_at(&"forest", offset + Vector2(x, 400))
			if neighbour.is_empty():
				continue
			var here_x: float = 10.0 if side < 0 else size.x - 10.0
			var other_scene: Node2D = atlas.MAPS[neighbour].instantiate()
			var other_x: float = other_scene.room_size.x - 10.0 if side < 0 else 10.0
			if _walled(scene, here_x) or _walled(other_scene, other_x):
				check(_walled(scene, here_x) and _walled(other_scene, other_x), "%s and %s are sealed on both sides" % [id, neighbour])
			else:
				var here := _floor_at(scene, here_x)
				var there := _floor_at(other_scene, other_x)
				check(here >= 0.0 and is_equal_approx(here, there), "%s and %s floors meet (%s / %s)" % [id, neighbour, here, there])
			other_scene.free()
		scene.free()


func _ladder_at(id: StringName, region_point: Vector2) -> bool:
	var scene: Node2D = atlas.MAPS[id].instantiate()
	var local: Vector2 = region_point - atlas.room_offset(id)
	var found := false
	for child in scene.get_children():
		if child is Marker and child.kind in [Marker.Kind.LADDER, Marker.Kind.TREE]:
			found = found or Rect2(child.position - Vector2(19, child.height + 12),
				Vector2(38, child.height + 24)).has_point(local)
	scene.free()
	return found


## A slab covering the whole room height at `x` seals that edge.
func _walled(scene: Node2D, x: float) -> bool:
	for slab: Rect2 in scene.terrain:
		if x >= slab.position.x and x <= slab.end.x and slab.position.y <= 0.0 and slab.end.y >= 540.0:
			return true
	return false


func _floor_at(scene: Node2D, x: float) -> float:
	var best := -1.0
	for slab: Rect2 in scene.terrain:
		if x >= slab.position.x and x <= slab.end.x and slab.position.y > 300.0:
			best = slab.position.y if best < 0.0 else minf(best, slab.position.y)
	return best


func test_walk_between_rooms() -> void:
	await go(&"forest_gate", Vector2(930, 429))
	await hold("move_right", 30)
	check(atlas.room == &"forest_steps", "walking right leaves Cửa Rừng for Bậc Đá Rêu")
	check(atlas.runner.position.x < 80.0, "arrives at the left edge of Bậc Đá Rêu")
	await hold("move_left", 30)
	check(atlas.room == &"forest_gate", "walking back returns to Cửa Rừng")
	await go(&"forest_gate", Vector2(30, 429))
	await hold("move_left", 30)
	check(atlas.room == &"forest_gate" and atlas.runner.position.x >= 15.0, "region edge without room stops the runner")


func test_training_pole() -> void:
	await go(&"forest_steps", Vector2(1240, 429))
	var pole: Marker = atlas.section.get_node("TrainingPole")
	await hold("menu_up", 75)
	check(atlas.runner.climbing and absf(atlas.runner.position.y - (pole.position.y - pole.height)) < 1.0,
		"holding climb stops at the top of the training pole")
	check(atlas.runner.forest_motion.visible and atlas.runner.forest_motion.grip == pole,
		"forest motion is active and uses the pole as the grip")
	await hold("jump", 3)
	check(not atlas.runner.climbing and atlas.runner.velocity.y < 0.0, "jump releases the training pole")


func test_climb_and_drop() -> void:
	await go(&"forest_steps", Vector2(1500, 429))
	await hold("menu_up", 260)
	check(atlas.room == &"forest_canopy", "climbing the tree reaches Tán Cây Cổ")
	await go(&"forest_lantern", Vector2(510, 400))
	await frames(70)
	check(atlas.room == &"forest_hollow", "the floor hole drops into Hốc Bọ")
	atlas.runner.place(Vector2(510, 429))
	await hold("menu_up", 260)
	check(atlas.room == &"forest_lantern", "the hollow ladder climbs back to Đèn Bờ Suối")


func test_chasm_falls_into_flood() -> void:
	await go(&"forest_chasm", Vector2(700, 300))
	var hp: int = atlas.hp
	await frames(150)
	check(atlas.room == &"forest_flood", "falling into the chasm lands in Bậc Suối Ngập")
	check(atlas.runner.is_on_floor() and absf(atlas.runner.position.y - 400.0) < 2.0, "lands on the island")
	check(atlas.hp == hp, "falling into the next room does not hurt")
	atlas.runner.place(Vector2(1500, 429))
	await hold("menu_up", 260)
	check(atlas.room == &"forest_chasm", "the flood rope climbs back to Vực Lướt Gió")


## Vực rộng 240 px: nhảy thường rơi xuống suối, nhảy rồi lướt sang được bờ bên kia.
func test_chasm_needs_dash() -> void:
	atlas.skills.erase(&"dash")
	await go(&"forest_chasm", Vector2(560, 429))
	await leap(false)
	check(atlas.room == &"forest_flood", "a plain jump cannot clear the chasm")
	atlas.skills.append(&"dash")
	await go(&"forest_chasm", Vector2(560, 429))
	await leap(true)
	check(atlas.room == &"forest_chasm" and atlas.runner.position.x > 820.0, "jump + Lướt Gió clears the chasm")


func leap(dash: bool) -> void:
	Input.action_press("move_right")
	Input.action_press("jump")
	await physics_frame
	Input.action_release("jump")
	for index in range(22):
		await physics_frame
	if dash:
		Input.action_press("skill_1")
		await physics_frame
		Input.action_release("skill_1")
	for index in range(60):
		await physics_frame
		if atlas.transitioning:
			break
	Input.action_release("move_right")
	await frames(40)


func test_shortcut_opens_from_inside() -> void:
	await go(&"forest_lantern", Vector2(760, 429))
	check(not atlas.section.get_node("Rope").visible, "rope ladder starts pulled up")
	await go(&"forest_roots", Vector2(760, 380))
	await frames(80)
	check(atlas.room == &"forest_lantern", "the Cầu Rễ hatch drops into Đèn Bờ Suối")
	check(atlas.flags.has(&"forest_rope"), "dropping through opens the shortcut flag")
	check(atlas.section.get_node("Rope").visible, "rope ladder is down after the drop")
	atlas.runner.place(Vector2(760, 429))
	await hold("menu_up", 300)
	check(atlas.room == &"forest_roots", "the rope ladder now climbs up to Cầu Rễ")


func test_flood_water() -> void:
	await go(&"forest_flood", Vector2(700, 399))
	await frames(10)
	var bank: Vector2 = atlas.safe_bank
	check(atlas.section.is_safe_ground(Vector2(700, 400)), "island stays above high water")
	check(not atlas.section.is_safe_ground(Vector2(980, 470)), "stepping stones flood at high water")
	atlas.section.elapsed = 3.0
	atlas.damage_timer = 0.0
	atlas.runner.place(Vector2(980, 469))
	await frames(3)
	check(atlas.runner.position.distance_to(bank) < 30.0, "high water sends the runner back to the island")


func test_region_exits() -> void:
	await go(&"village", Vector2(880, 447))
	atlas._interact(atlas.section.get_node("Forest"))
	await frames(30)
	check(atlas.room == &"forest_gate", "village exit enters Cửa Rừng")
	check(atlas.runner.position.distance_to(atlas.section.get_node("Village").position) < 40.0, "arrives beside the Làng exit")
	atlas._interact(atlas.section.get_node("Village"))
	await frames(30)
	check(atlas.room == &"village", "Cửa Rừng exit returns to the village")
	check(atlas.runner.position.distance_to(atlas.section.get_node("Forest").position) < 40.0, "arrives beside the forest exit")
	await go(&"cave", Vector2(100, 299))
	atlas._interact(atlas.section.get_node("Forest"))
	await frames(30)
	check(atlas.room == &"forest_chasm", "cave exit enters Vực Lướt Gió")


func test_region_map() -> void:
	var data: AreaMap = atlas.atlas_data[&"forest"]
	check(data.size == Vector2(5760, 1620), "forest map spans 6 × 3 screens")
	check(data.is_discovered_at(Vector2(4 * 960 + 700, 540 + 300)), "visited chasm cells are explored")
	atlas._open_map()
	check(atlas.world_map.player_region == &"forest", "map shows the forest region")
	check(atlas.world_map.player_position.x > 3 * 960, "player position is in region px")
	atlas.world_map.hide()


func test_legacy_save() -> void:
	var config := ConfigFile.new()
	config.set_value("world", "checkpoint_biome", &"forest")
	config.set_value("world", "checkpoint_marker", &"Lantern")
	config.set_value("world", "visited", [&"village", &"forest"])
	config.set_value("world", "caches", [&"forest"])
	config.set_value("world", "skills", [&"dash"])
	config.set_value("map", "explored", {&"forest": "1".repeat(42)})
	config.set_value("map", "pins", {&"forest": [Vector2(300, 400)]})
	config.save(SAVE)
	atlas = _spawn()
	await frames(5)
	check(atlas.room == &"forest_lantern", "old forest checkpoint resumes at Đèn Bờ Suối")
	check(atlas.caches.has(&"forest_canopy"), "old forest cache maps to Tán Cây Cổ")
	check(not atlas.pins.has(&"forest"), "old forest pins are dropped")
	check(atlas.skills.has(&"dash"), "skills survive the upgrade")
	atlas._save()
	var saved := ConfigFile.new()
	saved.load(SAVE)
	check(saved.get_value("world", "version", 1) == 2, "save is written as version 2")
	atlas.queue_free()
	await frames(2)


func go(id: StringName, at: Vector2) -> void:
	await wait_idle()
	atlas._enter(id, &"")
	atlas.runner.place(at)
	await frames(2)


func wait_idle() -> void:
	for index in range(120):
		if not is_instance_valid(atlas) or not atlas.transitioning:
			return
		await physics_frame


func hold(action: String, count: int) -> void:
	Input.action_press(action)
	for index in range(count):
		await physics_frame
		if atlas.transitioning:
			break
	Input.action_release(action)
	await wait_idle()
	await frames(2)


func frames(count: int) -> void:
	for index in range(count):
		await physics_frame
	await wait_idle()


func check(passed: bool, label: String) -> void:
	if not passed:
		failures += 1
	print(("  ok  " if passed else "  FAIL  ") + label)
