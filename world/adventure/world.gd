extends "res://world/prototype/map_atlas.gd"

const Driver := preload("res://world/adventure/room_driver.gd")
const Hud := preload("res://demo/hud.gd")
const Menu := preload("res://demo/game_menu.gd")
const MUSHROOM := preload("res://enemies/data/mushroom.tres")
const BEETLE := preload("res://enemies/data/beetle.tres")
const SHARD := preload("res://items/data/bark_shard.tres")
const HAT := preload("res://items/data/cloth_hat.tres")
const DASH_ID := &"wind_dash"
const LEGACY_DEMO_SAVE := "user://save.json"

@export var session_path := "user://adventure.json"
@export var migrate_legacy_saves := true
var legacy_demo_path := LEGACY_DEMO_SAVE
var ninja: Ninja
var hud: Hud
var menu: Menu
var area_map: AreaMap
var encounter: Enemy
var defeated_rooms: Array = []
var room_drops: Dictionary = {}
var live_drops: Array[Pickup] = []
var combat_fx: ImpactFx
var saving_ready := false
var save_queued := false
var save_failed := false
var migrated_legacy := false
var dashed_over_chasm := false
var interact_button: Button


func _ready() -> void:
	GameFeel.load_preferences()
	ninja = Ninja.new()
	ninja.z_index = 2
	add_child(ninja)
	ninja.set_physics_process(false)
	super._ready()
	combat_fx = ImpactFx.new()
	add_child(combat_fx)
	ninja.struck.connect(_on_struck)
	ninja.hurt.connect(_on_hurt)
	var overlay := banner.get_parent()
	for child in overlay.get_children():
		if child is Label:
			child.hide()
	hud = Hud.new()
	menu = Menu.new()
	overlay.add_child(hud)
	overlay.add_child(menu)
	overlay.move_child(fade, -1)
	menu.bind(ninja, self)
	hud.bind(ninja, menu)
	if hud.touch_mode:
		interact_button = hud.add_hotspot(Rect2(), "Tương tác", _touch_interact)
		interact_button.hide()
	for changed: Signal in [ninja.inventory.changed, ninja.equipment.changed, ninja.progression.changed,
			ninja.caster.levels_changed]:
		changed.connect(_queue_save)
	_refresh_hud()
	saving_ready = true
	if migrated_legacy:
		_save()


func _create_runner() -> Runner:
	var driver := Driver.new()
	driver.player = ninja
	return driver


func _load_room(destination: StringName, from_room: StringName) -> void:
	for child in get_children():
		if child is Shuriken:
			remove_child(child)
			child.queue_free()
	super._load_room(destination, from_room)
	dashed_over_chasm = false
	area_map = AreaMap.new(section.title, section.room_size, section.terrain, atlas_data[region_of(room)].cell)
	area_map.view = Rect2(Vector2.ZERO, section.room_size)
	_sync_room_map()
	encounter = null
	live_drops.clear()
	for entry: Dictionary in room_drops.get(String(room), []):
		var item := ItemDB.find(str(entry.id))
		if item != null:
			_show_drop(item, Vector2(entry.x, entry.y), int(entry.count))
	if room == &"forest_hollow":
		section.get_node("Wind").self_modulate.a = 0.0
	if defeated_rooms.has(String(room)):
		return
	match room:
		&"forest_gate":
			encounter = Mushroom.new(MUSHROOM, Vector2(380, 430), 350.0, 440.0)
		&"forest_hollow":
			encounter = Beetle.new(BEETLE, Vector2(300, 430), 220.0, 382.0)
	if encounter != null:
		encounter.target = ninja
		encounter.defeated.connect(_on_defeated)
		section.add_child(encounter)


func _physics_process(delta: float) -> void:
	if world_map.visible or transitioning:
		return
	if ninja.health.is_dead() or Input.is_action_just_pressed("restart"):
		_return_to_checkpoint()
		return
	var before := last_cell
	var was_dashing := ninja.is_dashing()
	var previous_x := runner.position.x
	super._physics_process(delta)
	if transitioning:
		return
	ninja.position = runner.position
	if ninja.is_on_floor() and section.is_safe_ground(runner.position):
		safe_bank = runner.position
	if room == &"forest_chasm" and not ninja.traversal.enabled:
		_update_chasm_unlock(was_dashing, previous_x)
	if before != last_cell:
		_sync_room_map()
	_collect_drops()
	_refresh_hud()


func _update_chasm_unlock(was_dashing: bool, previous_x: float) -> void:
	if was_dashing and previous_x < 820.0 and runner.position.x > 580.0:
		dashed_over_chasm = true
	if not ninja.is_on_floor():
		return
	if runner.position.x < 580.0:
		dashed_over_chasm = false
	elif runner.position.x >= 820.0 and dashed_over_chasm:
		ninja.traversal.enabled = true
		hud.toast("Đã học Nhảy Đúp")
		_save()


func _update_climb_motion(delta: float, anchor: Marker) -> void:
	var grip: Marker
	if runner.climbing and anchor != null and anchor.interaction_bounds().has_point(runner.position):
		grip = anchor
		if grip.stop_at_top:
			runner.position.y = maxf(runner.position.y, grip.position.y - grip.height)
	runner.forest_motion.visible = grip != null
	ninja.visible = grip == null
	if grip != null:
		runner.forest_motion.advance(delta, grip)
	else:
		runner.forest_motion.reset()
	if forest_scenery != null:
		forest_scenery.contact = grip
		forest_scenery.reaction = runner.forest_motion.reaction


func _damage(return_to_bank: bool) -> bool:
	if damage_timer <= 0.0:
		damage_timer = 1.0
		ninja.health.damage(15)
	if ninja.health.is_dead():
		_return_to_checkpoint()
		return true
	if return_to_bank:
		runner.place(safe_bank)
	return false


func _return_to_checkpoint() -> void:
	_transition(func() -> void:
		_enter(checkpoint_room, checkpoint_marker)
		ninja.respawn(runner.position)
		_save())


func _interact(marker: Marker) -> void:
	if marker.kind == Kind.CHECKPOINT:
		ninja.health.refill()
		ninja.caster.reset()
	elif marker.kind == Kind.TRAINER and marker.target == &"dash":
		return
	super._interact(marker)


func _touch_interact() -> void:
	if not transitioning and not world_map.visible and nearby_interaction != null \
			and nearby_interaction.visible and nearby_interaction.interaction_bounds().has_point(ninja.position):
		_interact(nearby_interaction)


func _prompt(marker: Marker) -> String:
	if marker.kind == Kind.TRAINER and marker.target == &"dash":
		return "Đã học Lướt Gió" if ninja.has_skill(DASH_ID) else "Nhặt Mảnh Vỏ Cây để mở Lướt Gió"
	return super._prompt(marker)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("map"):
		if world_map.visible:
			world_map.hide()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3 and not transitioning:
		if world_map.visible:
			world_map.hide()
		else:
			_open_map(true)
		return
	super._unhandled_input(event)


func _map_visibility_changed() -> void:
	super._map_visibility_changed()
	if section != null:
		section.process_mode = Node.PROCESS_MODE_DISABLED if world_map.visible else Node.PROCESS_MODE_INHERIT
	if hud != null:
		hud.visible = not world_map.visible
		menu.set_process(not world_map.visible)


func _refresh_hud() -> void:
	var title: String = section.title
	if instruction.text.is_empty():
		match room:
			&"forest_hollow":
				if not ninja.has_skill(DASH_ID):
					title = "Nhặt Mảnh Vỏ Cây" if defeated_rooms.has(String(room)) else "Đánh bại Bọ Vỏ Cây"
			&"forest_chasm":
				if not ninja.has_skill(Ninja.DOUBLE_JUMP_ID):
					title = "Nhảy rồi lướt qua vực" if ninja.has_skill(DASH_ID) else "Tìm Mảnh Vỏ Cây ở Hốc Bọ"
	hud.refresh(title if instruction.text.is_empty() else instruction.text, false)
	if interact_button != null:
		interact_button.visible = nearby_interaction != null
		var rect := hud.objective_rect(ThemeDB.fallback_font)
		interact_button.position = rect.position
		interact_button.size = rect.size
	if hud.climb_button != null:
		hud.climb_button.visible = runner.climbing or instruction.text.begins_with("W/S Leo")


func _sync_room_map() -> void:
	var region: AreaMap = atlas_data[region_of(room)]
	var offset := room_offset(room)
	for y in range(area_map.rows):
		for x in range(area_map.columns):
			var point := offset + (Vector2(x, y) + Vector2(0.5, 0.5)) * area_map.cell
			area_map.discovered[y * area_map.columns + x] = int(region.is_discovered_at(point))


func map_markers() -> Array[Dictionary]:
	var points: Array[Dictionary] = []
	for marker in markers:
		if marker.kind == Kind.EXIT or marker.kind == Kind.CHECKPOINT:
			points.append({"pos": marker.position, "kind": "gate" if marker.kind == Kind.EXIT else "sign", "always": true})
	return points


func _on_struck(point: Vector2, dir: float, enemy: Enemy, damage: int, finisher: bool, skill: bool) -> void:
	var kind := ImpactFx.Kind.SKILL if skill else (ImpactFx.Kind.FINISHER if finisher else ImpactFx.Kind.NORMAL)
	combat_fx.enemy_hit(point, dir, enemy.position.y, enemy.data.hit_colors, damage, kind, enemy.health.is_dead())


func _on_hurt(point: Vector2, dir: float, damage: int) -> void:
	combat_fx.player_hit(point, dir, ninja.position.y, damage)


func _on_defeated(enemy: Enemy) -> void:
	var id := String(room)
	defeated_rooms.append(id)
	ninja.progression.add_xp(enemy.data.xp)
	var item := SHARD if room == &"forest_hollow" else HAT
	if item != SHARD or not ninja.has_skill(DASH_ID):
		var at := Vector2(enemy.position.x, enemy.position.y - 16.0)
		room_drops[id] = [{"id": String(item.id), "x": at.x, "y": at.y, "count": 1}]
		_show_drop(item, at, 1)
	_save()


func _show_drop(item: ItemData, at: Vector2, count: int) -> void:
	var pickup := Pickup.new(item, count)
	pickup.position = at
	live_drops.append(pickup)
	section.add_child(pickup)


func _collect_drops() -> void:
	var collected := false
	for index in range(live_drops.size() - 1, -1, -1):
		var pickup := live_drops[index]
		if ninja.position.distance_to(pickup.position + Vector2(0, 16)) > 34.0:
			continue
		var left := ninja.inventory.add(pickup.item, pickup.count)
		if left == pickup.count:
			if pickup.full_notice == 0.0:
				pickup.full_notice = 2.0
				hud.toast("Túi đầy, không nhặt được %s" % pickup.item.display_name)
			continue
		collected = true
		hud.toast("Nhặt %s" % pickup.item.display_name)
		if pickup.item == SHARD:
			_unlock_dash()
			hud.toast("Đã mở khóa Lướt Gió (K)")
		if left == 0:
			live_drops.remove_at(index)
			pickup.queue_free()
		else:
			pickup.count = left
	if collected:
		var id := String(room)
		if live_drops.is_empty():
			room_drops.erase(id)
		else:
			var remaining: Array = []
			for pickup in live_drops:
				remaining.append({"id": String(pickup.item.id), "x": pickup.position.x,
					"y": pickup.position.y, "count": pickup.count})
			room_drops[id] = remaining
		_save()


func _unlock_dash() -> void:
	if not ninja.has_skill(DASH_ID):
		ninja.caster.unlock(DASH_ID)
	if not skills.has(&"dash"):
		skills.append(&"dash")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save()


func _queue_save() -> void:
	if not save_queued:
		save_queued = true
		_flush_queued_save.call_deferred()


func _flush_queued_save() -> void:
	if save_queued:
		_save()


func _save() -> void:
	save_queued = false
	if not saving_ready:
		return
	var explored := {}
	for region: StringName in atlas_data:
		explored[String(region)] = atlas_data[region].to_save()
	var saved_pins := {}
	for region in pins:
		var coordinates: Array = []
		for point: Vector2 in pins[region]:
			coordinates.append([point.x, point.y])
		saved_pins[String(region)] = coordinates
	var snapshot := {
		"checkpoint_room": String(checkpoint_room), "checkpoint_marker": String(checkpoint_marker),
		"visited": visited, "stations": stations, "lit": lit, "caches": caches, "flags": flags,
		"wall_jump": skills.has(&"wall"), "shortcut_open": shortcut_open, "explored": explored, "pins": saved_pins,
		"defeated": defeated_rooms, "drops": room_drops, "bag": ninja.inventory.to_save(),
		"gear": ninja.equipment.to_save(), "progression": ninja.progression.to_save(),
		"skills": ninja.caster.to_save(), "traversal": ninja.traversal.enabled,
		"health": ninja.health.current, "mana": ninja.caster.mana,
	}
	if _session_file(SaveGame.write.bind(snapshot)):
		exploration_dirty = false
		save_failed = false
	elif not save_failed:
		save_failed = true
		hud.toast("Không lưu được tiến trình")


func _load() -> void:
	var snapshot: Dictionary = _session_file(SaveGame.read)
	if snapshot.is_empty():
		if migrate_legacy_saves:
			_migrate_legacy()
		return
	var saved_room := StringName(snapshot.get("checkpoint_room", "village"))
	_load_checkpoint(saved_room, StringName(snapshot.get("checkpoint_marker", "Lantern")))
	visited = _names(snapshot.get("visited", ["village"]))
	stations = _names(snapshot.get("stations", []))
	lit = _names(snapshot.get("lit", []))
	caches = _names(snapshot.get("caches", []))
	flags = _names(snapshot.get("flags", []))
	if snapshot.get("wall_jump", false):
		skills.append(&"wall")
	shortcut_open = snapshot.get("shortcut_open", false)
	for region: StringName in atlas_data:
		var cells: String = snapshot.get("explored", {}).get(String(region), "")
		if not cells.is_empty():
			atlas_data[region].load_save(cells)
	for region: String in snapshot.get("pins", {}):
		pins[StringName(region)] = snapshot.pins[region].map(func(point: Array) -> Vector2:
			return Vector2(point[0], point[1]))
	defeated_rooms = snapshot.get("defeated", [])
	room_drops = snapshot.get("drops", {})
	ninja.inventory.load_save(snapshot.get("bag", []))
	ninja.equipment.load_save(snapshot.get("gear", {}))
	ninja.progression.load_save(snapshot.get("progression", {}))
	ninja.caster.load_save(snapshot.get("skills", {}))
	if ninja.has_skill(DASH_ID):
		_unlock_dash()
	ninja.traversal.enabled = bool(snapshot.get("traversal", false)) and ninja.has_skill(DASH_ID)
	ninja.health.current = clampi(int(snapshot.get("health", ninja.health.max_health)), 1, ninja.health.max_health)
	ninja.caster.mana = clampf(float(snapshot.get("mana", ninja.caster.max_mana)), 0.0, ninja.caster.max_mana)


func _migrate_legacy() -> void:
	var has_atlas := FileAccess.file_exists(save_path)
	if has_atlas:
		super._load()
		_load_checkpoint(checkpoint_room, checkpoint_marker)
	var demo: Dictionary = _session_file(SaveGame.read, legacy_demo_path)
	migrated_legacy = has_atlas or not demo.is_empty()
	if not demo.is_empty():
		ninja.inventory.load_save(demo.get("bag", []))
		ninja.equipment.load_save(demo.get("equipment", {}))
		ninja.progression.load_save(demo.get("progression", {}))
		ninja.caster.load_save(demo.get("skills", {}))
		if ninja.has_skill(DASH_ID):
			ninja.traversal.enabled = bool(demo.get("traversal_unlocked", false))
		if bool(demo.get("quest_beetle_down", false)):
			defeated_rooms.append("forest_hollow")
			if not ninja.has_skill(DASH_ID) and not skills.has(&"dash"):
				room_drops["forest_hollow"] = [{"id": String(SHARD.id), "x": 300.0, "y": 414.0, "count": 1}]
	if skills.has(&"dash") or ninja.has_skill(DASH_ID):
		_unlock_dash()


func _load_checkpoint(saved_room: StringName, saved_marker: StringName) -> void:
	checkpoint_room = &"village"
	checkpoint_marker = &"Lantern"
	if not MAPS.has(saved_room):
		return
	for marker: Dictionary in landmark_data[region_of(saved_room)]:
		if marker.room == saved_room and marker.id == saved_marker and marker.kind == Kind.CHECKPOINT:
			checkpoint_room = saved_room
			checkpoint_marker = saved_marker
			return


func _session_file(operation: Callable, file_path := "") -> Variant:
	var previous := SaveGame.path
	SaveGame.path = session_path if file_path.is_empty() else file_path
	var result: Variant = operation.call()
	SaveGame.path = previous
	return result


func _names(values: Array) -> Array:
	return values.map(func(value: String) -> StringName: return StringName(value))
