extends Node2D

const Section := preload("res://world/prototype/map_section.gd")
const Marker := preload("res://world/prototype/map_marker.gd")
const Runner := preload("res://world/prototype/map_runner.gd")
const MapView := preload("res://world/prototype/map_view.gd")
const ForestScenery := preload("res://art/forest_room_scenery.gd")
const Kind := Marker.Kind
const CAMERA_WIDE := 0.90
const SCREEN := Section.SCREEN
## Room scenes by room ID. Rooms that share `region` form one area on the map.
const MAPS := {
	&"village": preload("res://world/prototype/maps/village.tscn"),
	&"forest_gate": preload("res://world/prototype/maps/forest/forest_gate.tscn"),
	&"forest_steps": preload("res://world/prototype/maps/forest/forest_steps.tscn"),
	&"forest_canopy": preload("res://world/prototype/maps/forest/forest_canopy.tscn"),
	&"forest_lantern": preload("res://world/prototype/maps/forest/forest_lantern.tscn"),
	&"forest_hollow": preload("res://world/prototype/maps/forest/forest_hollow.tscn"),
	&"forest_chasm": preload("res://world/prototype/maps/forest/forest_chasm.tscn"),
	&"forest_flood": preload("res://world/prototype/maps/forest/forest_flood.tscn"),
	&"forest_roots": preload("res://world/prototype/maps/forest/forest_roots.tscn"),
	&"cave": preload("res://world/prototype/maps/cave.tscn"),
	&"temple": preload("res://world/prototype/maps/temple.tscn"),
	&"snow": preload("res://world/prototype/maps/snow.tscn"),
	&"desert": preload("res://world/prototype/maps/desert.tscn"),
}
const SAVE_VERSION := 2
## Version 1 saves used one scene per region. Old IDs map to the room holding the same marker.
const LEGACY_ROOMS := {&"forest": &"forest_lantern"}
const LEGACY_CACHES := {&"forest": &"forest_canopy"}
const FADE_TIME := 0.12

var save_path := "user://map_prototype.cfg"
## The capture script disables this to reproduce the original forest rendering.
var forest_polish_enabled := true
var section: Section
var runner: Runner
var markers: Array[Marker] = []
var nearby_interaction: Marker
var forest_scenery: ForestScenery
var room := &"village"
var visited: Array = [&"village"]
var stations: Array = []
var lit: Array = []
var caches: Array = []
var skills: Array = []
var flags: Array = []
var shortcut_open := false
var checkpoint_room := &"village"
var checkpoint_marker := &"Lantern"
var hp := 3
var damage_timer := 0.0
var safe_bank := Vector2(130, 447)
var banner: Label
var instruction: Label
var world_map: MapView
var camera: Camera2D
var fade: ColorRect
var transitioning := false
## Room ID -> {region, cell, size, title}.
var rooms: Dictionary = {}
## Region ID -> {title, rooms}.
var regions: Dictionary = {}
var atlas_data: Dictionary = {}
var landmark_data: Dictionary = {}
var pins: Dictionary = {}
var exploration_dirty := false
var last_cell := Vector2i(-1, -1)


func _ready() -> void:
	_build_interface()
	camera = Camera2D.new()
	camera.position = Vector2(480, 262)
	camera.zoom = Vector2.ONE * CAMERA_WIDE
	add_child(camera)
	runner = _create_runner()
	runner.z_index = 2
	add_child(runner)
	_build_atlas_data()
	_load()
	world_map.pins = pins
	_enter(checkpoint_room, checkpoint_marker)


func _create_runner() -> Runner:
	return Runner.new()


func region_of(id: StringName) -> StringName:
	return rooms[id].region


## Top-left of a room in its region, in px.
func room_offset(id: StringName) -> Vector2:
	return Vector2(rooms[id].cell) * SCREEN


## Loads a room. Arrival prefers the exit leading back to `from_room`, then the marker named `entry`.
func _enter(destination: StringName, entry: StringName, from_room := &"") -> void:
	var arrival: Marker
	_load_room(destination, from_room)
	for marker in markers:
		if not from_room.is_empty() and marker.kind == Kind.EXIT and marker.target == from_room:
			arrival = marker
	if arrival == null:
		arrival = section.get_node_or_null(NodePath(entry)) as Marker
	var spawn := Vector2(110, 449)
	if arrival != null:
		spawn = arrival.position + Vector2(-20 if arrival.position.x > section.room_size.x * 0.5 else 20, -1)
	_place(spawn)


## Moves into the room covering `point` (region px) and keeps the runner at the same region spot.
func _cross(destination: StringName, point: Vector2) -> void:
	var from_room := room
	_load_room(destination, from_room)
	_place(point - room_offset(destination))


func _load_room(destination: StringName, from_room: StringName) -> void:
	if section != null:
		remove_child(section)
		section.queue_free()
	room = destination
	section = MAPS[room].instantiate()
	add_child(section)
	move_child(section, 0)
	markers.clear()
	nearby_interaction = null
	for child in section.get_children():
		if child is Marker:
			markers.append(child)
	var opened: StringName = section.arrival_flags.get(from_room, &"")
	if not opened.is_empty() and not flags.has(opened):
		flags.append(opened)
		instruction.text = "Thang dây đã thả xuống, đường tắt đã mở"
		_save()
	var region := region_of(room)
	runner.set_forest_motion(forest_polish_enabled and region == &"forest")
	_setup_forest_scenery()
	if not visited.has(region):
		visited.append(region)
		_save()
	_sync_markers()
	_update_banner()


func _setup_forest_scenery() -> void:
	forest_scenery = null
	if not forest_polish_enabled or room not in [&"forest_steps", &"forest_canopy"]:
		return
	forest_scenery = ForestScenery.new()
	forest_scenery.section = section
	forest_scenery.camera = camera
	forest_scenery.tree = section.get_node("Tree")
	forest_scenery.pole = section.get_node_or_null("TrainingPole")
	forest_scenery.canopy = room == &"forest_canopy"
	forest_scenery.z_index = -1
	forest_scenery.tree.self_modulate.a = 0.0
	if forest_scenery.pole != null:
		forest_scenery.pole.self_modulate.a = 0.0
	section.self_modulate.a = 0.0
	section.add_child(forest_scenery)


func _place(spawn: Vector2) -> void:
	runner.place(spawn)
	safe_bank = spawn
	damage_timer = 0.35
	last_cell = Vector2i(-1, -1)
	_follow_camera()
	camera.reset_smoothing()
	_discover()


## Fades out, runs the room change, then fades back in. Input and physics wait meanwhile.
func _transition(change: Callable) -> void:
	if transitioning:
		return
	transitioning = true
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, FADE_TIME)
	tween.tween_callback(change)
	tween.tween_property(fade, "color:a", 0.0, FADE_TIME * 1.4)
	tween.tween_callback(func() -> void: transitioning = false)


func _physics_process(delta: float) -> void:
	if world_map.visible or transitioning:
		return
	damage_timer = maxf(0.0, damage_timer - delta)
	var point := runner.position
	var climb_anchor: Marker
	nearby_interaction = null
	var nearest := INF
	var on_ice := false
	var hit_trap := false
	for patch in section.ice:
		on_ice = on_ice or patch.grow(3).has_point(point)
	for marker in markers:
		if marker.kind == Kind.TRAP:
			hit_trap = _update_trap(marker) or hit_trap
			continue
		if not marker.visible or not marker.interaction_bounds().has_point(point):
			continue
		if marker.kind == Kind.LADDER or marker.kind == Kind.TREE:
			if climb_anchor == null:
				climb_anchor = marker
		else:
			var distance := point.distance_to(marker.position)
			if distance < nearest:
				nearby_interaction = marker
				nearest = distance
	if hit_trap and _damage(false):
		return
	var in_sand := room == &"desert" and section.weather_zone.grow(2).has_point(point)
	var wind := 0.0
	if in_sand:
		wind = 56.0 if fposmod(section.elapsed, 6.0) < 3.0 else -56.0
	runner.step(delta, skills.has(&"dash"), skills.has(&"wall") and section.wall_jump_zone.has_point(point),
		climb_anchor != null, on_ice, in_sand, wind)
	_update_climb_motion(delta, climb_anchor)
	if _check_edges():
		return
	_follow_camera()
	_discover()
	if runner.is_on_floor() and section.is_safe_ground(runner.position):
		safe_bank = runner.position
	if section.in_water(runner.position):
		_damage(true)
		return
	instruction.text = _prompt(nearby_interaction) if nearby_interaction != null else ("W/S Leo  ·  Space Nhảy rời" if climb_anchor != null else "")
	if nearby_interaction != null and Input.is_action_just_pressed("tab_next"):
		_interact(nearby_interaction)


func _update_climb_motion(delta: float, anchor: Marker) -> void:
	var grip: Marker
	if runner.climbing and anchor != null and anchor.interaction_bounds().has_point(runner.position):
		grip = anchor
		if grip.stop_at_top:
			runner.position.y = maxf(runner.position.y, grip.position.y - grip.height)
	if runner.forest_motion.visible:
		runner.forest_motion.advance(delta, grip)
	if forest_scenery != null:
		forest_scenery.contact = grip
		forest_scenery.reaction = runner.forest_motion.reaction


## Leaving the room edge enters the neighbouring room of the same region, or stops / hurts when none.
## Returns true when the room changes or the runner was sent back.
func _check_edges() -> bool:
	var size: Vector2 = section.room_size
	var at := runner.position
	var probe := Vector2.INF
	var landing := Vector2.ZERO
	if at.x < 15.0:
		probe = Vector2(-30, at.y)
		landing = Vector2(-26, 0)
	elif at.x > size.x - 15.0:
		probe = Vector2(size.x + 30, at.y)
		landing = Vector2(26, 0)
	elif at.y > size.y + 6.0:
		probe = Vector2(at.x, size.y + 30)
		landing = Vector2(at.x, size.y + 4)
	elif at.y < -6.0 and runner.climbing:
		probe = Vector2(at.x, -30)
		landing = Vector2(at.x, -6)
	if probe == Vector2.INF:
		return false
	var origin := room_offset(room)
	var next := _room_at(region_of(room), origin + probe)
	if next.is_empty():
		if at.y > size.y + 6.0:
			_damage(true)
			return true
		runner.position = Vector2(clampf(at.x, 15.0, size.x - 15.0), maxf(at.y, -6.0))
		return false
	var target := origin + at
	if landing.y == 0.0:
		var next_origin := room_offset(next)
		var next_size: Vector2 = rooms[next].size
		target.x = next_origin.x + (next_size.x + landing.x if landing.x < 0 else landing.x)
	else:
		target.y = origin.y + landing.y
	_transition(_cross.bind(next, target))
	return true


func _room_at(region: StringName, point: Vector2) -> StringName:
	for id: StringName in regions[region].rooms:
		if Rect2(room_offset(id), rooms[id].size).has_point(point):
			return id
	return &""


func _follow_camera() -> void:
	var view_width := SCREEN.x / camera.zoom.x
	var width: float = section.room_size.x
	camera.position.x = width * 0.5 if width <= view_width else clampf(
		runner.position.x, view_width * 0.5, width - view_width * 0.5)


func _update_trap(marker: Marker) -> bool:
	var phase := fposmod(section.elapsed, 3.1)
	marker.active = phase > 1.85
	marker.firing = phase > 2.5 and phase < 2.82
	marker.queue_redraw()
	var hit_zone := Rect2(marker.position + Vector2(0, -3), Vector2(marker.height, 12))
	return marker.firing and hit_zone.has_point(runner.position)


## Returns true when the scene was reloaded at the checkpoint.
func _damage(return_to_bank: bool) -> bool:
	if damage_timer <= 0.0:
		damage_timer = 1.0
		hp -= 1
		_update_banner()
		if hp <= 0:
			hp = 3
			_transition(_enter.bind(checkpoint_room, checkpoint_marker))
			return true
	if return_to_bank:
		runner.place(safe_bank)
	return false


func _prompt(marker: Marker) -> String:
	match marker.kind:
		Kind.CHECKPOINT:
			return "E  Nghỉ và lưu checkpoint"
		Kind.STATION:
			return "E  Dịch chuyển" if stations.has(room) else "E  Kích hoạt trạm"
		Kind.EXIT:
			return "E  " + marker.caption
		Kind.TRAINER:
			return "Kỹ năng đã học" if skills.has(marker.target) else "E  " + marker.caption
		Kind.LAMP:
			return "Đèn đã thắp" if marker.active else "E  Thắp đèn"
		Kind.CACHE:
			return "Đã nhặt vật mẫu" if marker.active else "E  Nhặt vật mẫu"
	return ""


func _interact(marker: Marker) -> void:
	match marker.kind:
		Kind.CHECKPOINT:
			checkpoint_room = room
			checkpoint_marker = marker.name
			hp = 3
			_update_banner()
			instruction.text = "Đã nghỉ tại checkpoint"
		Kind.STATION:
			if stations.has(room):
				_open_map(true)
				return
			stations.append(room)
			instruction.text = "Đã kích hoạt trạm dịch chuyển"
		Kind.EXIT:
			if room == &"village" and marker.target == &"cave" and not shortcut_open:
				instruction.text = "Cửa có chốt ở phía bên kia"
				return
			if room == &"cave" and marker.target == &"snow" and not skills.has(&"wall"):
				instruction.text = "Học Bật Tường trước khi tới Đèo Tuyết"
				return
			if room == &"cave" and marker.target == &"village":
				shortcut_open = true
				_save()
			_transition(_enter.bind(marker.target, StringName(String(room).capitalize()), room))
			return
		Kind.TRAINER:
			if not skills.has(marker.target):
				skills.append(marker.target)
				instruction.text = "K  Lướt Gió" if marker.target == &"dash" else "Space  Bật khỏi vách"
		Kind.LAMP:
			if not lit.has(marker.name):
				lit.append(marker.name)
		Kind.CACHE:
			if not caches.has(room):
				caches.append(room)
	_sync_markers()
	_save()


func _sync_markers() -> void:
	for marker in markers:
		marker.visible = marker.requires.is_empty() or flags.has(marker.requires)
		match marker.kind:
			Kind.CHECKPOINT:
				marker.active = room == checkpoint_room and marker.name == checkpoint_marker
			Kind.STATION:
				marker.active = stations.has(room)
			Kind.LAMP:
				marker.active = lit.has(marker.name)
			Kind.CACHE:
				marker.active = caches.has(room)
				marker.visible = marker.visible and (room != &"temple" or lit.has(&"Lamp"))
		marker.queue_redraw()


func _update_banner() -> void:
	var region_title: String = regions[region_of(room)].title
	var place := region_title if region_title == section.title else "%s · %s" % [region_title, section.title]
	banner.text = "%s     %d/3 máu     %d/6 vật mẫu" % [place, hp, caches.size()]


func _unhandled_input(event: InputEvent) -> void:
	if transitioning:
		return
	if event.is_action_pressed("map") and not event.is_echo():
		if world_map.visible:
			world_map.hide()
		else:
			_open_map()
	elif event.is_action_pressed("ui_cancel") and world_map.visible:
		world_map.hide()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		if not world_map.visible:
			camera.zoom = Vector2.ONE * (1.0 if camera.zoom.x < 1.0 else CAMERA_WIDE)
			_follow_camera()


func _open_map(force_world := false) -> void:
	if exploration_dirty:
		_save()
	world_map.landmarks = _map_landmarks()
	world_map.visited = visited
	world_map.stations = stations
	world_map.player_region = region_of(room)
	world_map.checkpoint_region = region_of(checkpoint_room)
	world_map.player_position = runner.position + room_offset(room)
	world_map.shortcut_open = shortcut_open
	world_map.can_travel = _at_station()
	world_map.open(force_world)


func _at_station() -> bool:
	var station := section.get_node_or_null("Station") as Marker
	return stations.has(room) and station != null and station.interaction_bounds().has_point(runner.position)


func _travel_to(destination: StringName) -> void:
	if _at_station() and stations.has(destination) and room != destination:
		world_map.hide()
		_transition(_enter.bind(destination, &"Station"))


func _build_interface() -> void:
	var overlay := CanvasLayer.new()
	add_child(overlay)
	banner = _label(overlay, Vector2(20, 12), 20)
	instruction = _label(overlay, Vector2(20, 43), 18)
	var controls := _label(overlay, Vector2(20, 507), 15)
	controls.text = "A/D  Di chuyển    Space  Nhảy    W/S  Leo    E  Tương tác    K  Lướt Gió    M  Bản đồ    F2  Góc nhìn"
	world_map = MapView.new()
	world_map.travel_requested.connect(_travel_to)
	world_map.pin_changed.connect(_toggle_pin)
	world_map.visibility_changed.connect(_map_visibility_changed)
	overlay.add_child(world_map)
	fade = ColorRect.new()
	fade.color = Color(0.03, 0.06, 0.07, 0.0)
	fade.size = SCREEN
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(fade)


func _label(parent: Node, at: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.position = at
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_shadow_color", Color("#192328"))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	parent.add_child(label)
	return label


func _map_visibility_changed() -> void:
	if section != null:
		section.set_process(not world_map.visible)


## Reads every room once: room grid, region map data (terrain and markers in region px).
func _build_atlas_data() -> void:
	var terrain_by_region := {}
	for id: StringName in MAPS:
		var sample: Section = MAPS[id].instantiate()
		var region: StringName = sample.region if not sample.region.is_empty() else id
		rooms[id] = {"region": region, "cell": sample.cell, "size": sample.room_size, "title": sample.title}
		if not regions.has(region):
			var region_title: String = sample.region_title if not sample.region_title.is_empty() else sample.title
			regions[region] = {"title": region_title, "rooms": []}
			terrain_by_region[region] = Array([], TYPE_RECT2, &"", null)
			landmark_data[region] = []
		regions[region].rooms.append(id)
		var offset := Vector2(sample.cell) * SCREEN
		for slab: Rect2 in sample.terrain:
			terrain_by_region[region].append(Rect2(slab.position + offset, slab.size))
		for child in sample.get_children():
			if child is Marker:
				landmark_data[region].append({"kind": child.kind, "at": child.position + offset - Vector2(0, 18),
					"target": child.target, "caption": child.caption, "id": child.name, "room": id,
					"requires": child.requires})
		sample.free()
	for region: StringName in regions:
		var extent := Vector2.ZERO
		for id: StringName in regions[region].rooms:
			extent = extent.max(room_offset(id) + rooms[id].size)
		var data := AreaMap.new(regions[region].title, extent, terrain_by_region[region], Vector2(96, 90))
		data.view = Rect2(0, 140, 960, 400) if regions[region].rooms.size() == 1 else Rect2(Vector2.ZERO, extent)
		atlas_data[region] = data
	world_map.maps = atlas_data


func _map_landmarks() -> Dictionary:
	var result := {}
	for id: StringName in landmark_data:
		var points: Array[Dictionary] = []
		for marker: Dictionary in landmark_data[id]:
			if not marker.requires.is_empty() and not flags.has(marker.requires):
				continue
			var item := {"at": marker.at, "kind": marker.kind}
			match marker.kind:
				Kind.CHECKPOINT:
					var current: bool = marker.room == checkpoint_room and marker.id == checkpoint_marker
					item.label = "Checkpoint đang dùng" if current else "Checkpoint"
					item.color = MapView.AMBER
				Kind.STATION:
					item.station = true
					item.label = "Trạm đã mở" if stations.has(marker.room) else "Trạm chưa kích hoạt"
					item.color = MapView.JADE if stations.has(marker.room) else MapView.MUTED
				Kind.EXIT:
					var target_region := region_of(marker.target)
					var is_shortcut: bool = (marker.room == &"village" and marker.target == &"cave") or (
						marker.room == &"cave" and marker.target == &"village")
					item.label = "Lối đến " + regions[target_region].title
					if is_shortcut and not shortcut_open:
						item.label = "Cửa hầm chưa mở"
					elif marker.target == &"snow" and not skills.has(&"wall"):
						item.label = "Đèo Tuyết · cần Bật Tường"
					item.color = MapView.AMBER if is_shortcut else MapView.MUTED
					if not is_shortcut or shortcut_open:
						item.exit = target_region
				Kind.LADDER, Kind.TREE:
					item.label = "Thang gỗ" if marker.kind == Kind.LADDER else "Cây leo"
					if not marker.caption.is_empty():
						item.label = marker.caption
					item.color = Color("#cfbf9d")
				Kind.TRAP:
					item.label = "Bẫy phi tiêu"
					item.color = Color("#ff917f")
				Kind.TRAINER:
					item.label = "Kỹ năng đã học" if skills.has(marker.target) else marker.caption
					item.color = Color("#c7abd8")
				Kind.LAMP:
					item.label = "Đèn đã thắp" if lit.has(marker.id) else "Đèn chưa thắp"
					item.color = MapView.AMBER
				Kind.CACHE:
					if caches.has(marker.room) or (marker.room == &"temple" and not lit.has(&"Lamp")):
						continue
					item.label = "Vật mẫu"
					item.color = Color("#efcd91")
				_:
					continue
			points.append(item)
		result[id] = points
	return result


func _discover() -> void:
	var data: AreaMap = atlas_data[region_of(room)]
	var at := runner.position + room_offset(room) - Vector2(0, 18)
	var cell := data.cell_of(at)
	if cell != last_cell:
		last_cell = cell
		exploration_dirty = data.discover_around(at) or exploration_dirty


func _toggle_pin(id: StringName, position: Vector2) -> void:
	var region_pins: Array = pins.get(id, [])
	for index in range(region_pins.size()):
		if position.distance_to(region_pins[index]) <= 13.0 / world_map.scale_map:
			region_pins.remove_at(index)
			_save()
			return
	if region_pins.size() < 12:
		region_pins.append(position)
		pins[id] = region_pins
		_save()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and exploration_dirty:
		_save()


func _save() -> void:
	var config := ConfigFile.new()
	config.set_value("world", "version", SAVE_VERSION)
	config.set_value("world", "checkpoint_biome", checkpoint_room)
	config.set_value("world", "checkpoint_marker", checkpoint_marker)
	config.set_value("world", "stations", stations)
	config.set_value("world", "visited", visited)
	config.set_value("world", "lit", lit)
	config.set_value("world", "caches", caches)
	config.set_value("world", "skills", skills)
	config.set_value("world", "flags", flags)
	config.set_value("world", "shortcut_open", shortcut_open)
	var explored := {}
	for id: StringName in atlas_data:
		if visited.has(id):
			explored[id] = atlas_data[id].to_save()
	config.set_value("map", "explored", explored)
	config.set_value("map", "pins", pins)
	if config.save(save_path) == OK:
		exploration_dirty = false
	else:
		push_warning("Không lưu được bản đồ thử.")


func _load() -> void:
	var config := ConfigFile.new()
	if config.load(save_path) != OK:
		return
	var legacy: bool = config.get_value("world", "version", 1) < SAVE_VERSION
	var saved := StringName(config.get_value("world", "checkpoint_biome", &"village"))
	saved = LEGACY_ROOMS.get(saved, saved)
	if MAPS.has(saved):
		checkpoint_room = saved
		checkpoint_marker = StringName(config.get_value("world", "checkpoint_marker", &"Lantern"))
	stations = config.get_value("world", "stations", [])
	visited = config.get_value("world", "visited", [&"village"])
	lit = config.get_value("world", "lit", [])
	caches = config.get_value("world", "caches", []).map(func(id: StringName) -> StringName:
		return LEGACY_CACHES.get(id, id))
	skills = config.get_value("world", "skills", [])
	flags = config.get_value("world", "flags", [])
	shortcut_open = config.get_value("world", "shortcut_open", false)
	var explored: Dictionary = config.get_value("map", "explored", {})
	var saved_pins: Dictionary = config.get_value("map", "pins", {})
	if legacy:
		# Version 1 stored the forest as one 960 × 540 screen. Its cells and pins no longer line up.
		for id: StringName in LEGACY_ROOMS:
			explored.erase(id)
			saved_pins.erase(id)
	for id: StringName in atlas_data:
		if explored.has(id):
			atlas_data[id].load_save(explored[id])
		elif stations.has(id):
			# Earlier saves knew activated stations but did not store explored cells.
			for marker: Dictionary in landmark_data[id]:
				if marker.kind == Kind.STATION:
					atlas_data[id].discover_around(marker.at)
	pins.merge(saved_pins)
