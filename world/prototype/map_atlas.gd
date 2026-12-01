extends Node2D

const Section := preload("res://world/prototype/map_section.gd")
const Marker := preload("res://world/prototype/map_marker.gd")
const Runner := preload("res://world/prototype/map_runner.gd")
const MapView := preload("res://world/prototype/map_view.gd")
const Kind := Marker.Kind
const CAMERA_WIDE := 0.90
const MAPS := {
	&"village": preload("res://world/prototype/maps/village.tscn"),
	&"forest": preload("res://world/prototype/maps/forest.tscn"),
	&"cave": preload("res://world/prototype/maps/cave.tscn"),
	&"temple": preload("res://world/prototype/maps/temple.tscn"),
	&"snow": preload("res://world/prototype/maps/snow.tscn"),
	&"desert": preload("res://world/prototype/maps/desert.tscn"),
}
const SAVE_PATH := "user://map_prototype.cfg"

var section: Section
var runner: Runner
var markers: Array[Marker] = []
var biome := &"village"
var visited: Array = [&"village"]
var stations: Array = []
var lit: Array = []
var caches: Array = []
var skills: Array = []
var shortcut_open := false
var checkpoint_biome := &"village"
var checkpoint_marker := &"Lantern"
var hp := 3
var damage_timer := 0.0
var safe_bank := Vector2(130, 447)
var banner: Label
var instruction: Label
var world_map: MapView
var camera: Camera2D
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
	runner = Runner.new()
	runner.z_index = 2
	add_child(runner)
	_build_atlas_data()
	_load()
	world_map.pins = pins
	_enter(checkpoint_biome, checkpoint_marker)


func _enter(destination: StringName, entry: StringName) -> void:
	if section != null:
		remove_child(section)
		section.queue_free()
	biome = destination
	section = MAPS[biome].instantiate()
	add_child(section)
	move_child(section, 0)
	markers.clear()
	for child in section.get_children():
		if child is Marker:
			markers.append(child)
	var arrival := section.get_node_or_null(NodePath(entry)) as Marker
	var spawn := Vector2(110, 449)
	if arrival != null:
		spawn = arrival.position + Vector2(-20 if arrival.position.x > 480 else 20, -1)
	runner.place(spawn)
	safe_bank = spawn
	damage_timer = 0.35
	last_cell = Vector2i(-1, -1)
	_discover()
	if not visited.has(biome):
		visited.append(biome)
		_save()
	_sync_markers()
	_update_banner()


func _physics_process(delta: float) -> void:
	if world_map.visible:
		return
	damage_timer = maxf(0.0, damage_timer - delta)
	var point := runner.position
	var climbable := false
	var nearby: Marker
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
			climbable = true
		else:
			var distance := point.distance_to(marker.position)
			if distance < nearest:
				nearby = marker
				nearest = distance
	if hit_trap and _damage(false):
		return
	var in_sand := biome == &"desert" and section.weather_zone.grow(2).has_point(point)
	var wind := 0.0
	if in_sand:
		wind = 56.0 if fposmod(section.elapsed, 6.0) < 3.0 else -56.0
	runner.step(delta, skills.has(&"dash"), skills.has(&"wall") and section.wall_jump_zone.has_point(point),
		climbable, on_ice, in_sand, wind)
	runner.position.x = clampf(runner.position.x, 15, 945)
	_discover()
	if runner.is_on_floor() and (biome != &"forest" or point.x < 440 or point.x > 688):
		safe_bank = runner.position
	if runner.position.y > 557.0 or _in_water(runner.position):
		_damage(true)
		return
	instruction.text = _prompt(nearby) if nearby != null else ("W/S Leo  ·  Space Nhảy rời" if climbable else "")
	if nearby != null and Input.is_action_just_pressed("tab_next"):
		_interact(nearby)


func _in_water(point: Vector2) -> bool:
	return biome == &"forest" and point.x > 444 and point.x < 684 and (
		point.y > 487 or (section.water_is_high() and point.y > 442))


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
			_enter(checkpoint_biome, checkpoint_marker)
			return true
	if return_to_bank:
		runner.place(safe_bank)
	return false


func _prompt(marker: Marker) -> String:
	match marker.kind:
		Kind.CHECKPOINT:
			return "E  Nghỉ và lưu checkpoint"
		Kind.STATION:
			return "E  Dịch chuyển" if stations.has(biome) else "E  Kích hoạt trạm"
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
			checkpoint_biome = biome
			checkpoint_marker = marker.name
			hp = 3
			_update_banner()
			instruction.text = "Đã nghỉ tại checkpoint"
		Kind.STATION:
			if stations.has(biome):
				_open_map(true)
				return
			stations.append(biome)
			instruction.text = "Đã kích hoạt trạm dịch chuyển"
		Kind.EXIT:
			if biome == &"village" and marker.target == &"cave" and not shortcut_open:
				instruction.text = "Cửa có chốt ở phía bên kia"
				return
			if biome == &"cave" and marker.target == &"snow" and not skills.has(&"wall"):
				instruction.text = "Học Bật Tường trước khi tới Đèo Tuyết"
				return
			if biome == &"cave" and marker.target == &"village":
				shortcut_open = true
				_save()
			_enter(marker.target, StringName(String(biome).capitalize()))
			return
		Kind.TRAINER:
			if not skills.has(marker.target):
				skills.append(marker.target)
				instruction.text = "K  Lướt Gió" if marker.target == &"dash" else "Space  Bật khỏi vách"
		Kind.LAMP:
			if not lit.has(marker.name):
				lit.append(marker.name)
		Kind.CACHE:
			if not caches.has(biome):
				caches.append(biome)
	_sync_markers()
	_save()


func _sync_markers() -> void:
	for marker in markers:
		match marker.kind:
			Kind.CHECKPOINT:
				marker.active = biome == checkpoint_biome and marker.name == checkpoint_marker
			Kind.STATION:
				marker.active = stations.has(biome)
			Kind.LAMP:
				marker.active = lit.has(marker.name)
			Kind.CACHE:
				marker.active = caches.has(biome)
				marker.visible = biome != &"temple" or lit.has(&"Lamp")
		marker.queue_redraw()


func _update_banner() -> void:
	banner.text = "%s     %d/3 máu     %d/6 vật mẫu" % [section.title, hp, caches.size()]


func _unhandled_input(event: InputEvent) -> void:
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


func _open_map(force_world := false) -> void:
	if exploration_dirty:
		_save()
	world_map.landmarks = _map_landmarks()
	world_map.visited = visited
	world_map.stations = stations
	world_map.player_region = biome
	world_map.checkpoint_region = checkpoint_biome
	world_map.player_position = runner.position
	world_map.shortcut_open = shortcut_open
	world_map.can_travel = _at_station()
	world_map.open(force_world)


func _at_station() -> bool:
	var station := section.get_node_or_null("Station") as Marker
	return stations.has(biome) and station != null and station.interaction_bounds().has_point(runner.position)


func _travel_to(destination: StringName) -> void:
	if _at_station() and stations.has(destination) and biome != destination:
		world_map.hide()
		_enter(destination, &"Station")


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


func _build_atlas_data() -> void:
	for id: StringName in MAPS:
		var sample: Section = MAPS[id].instantiate()
		var data := AreaMap.new(sample.title, Vector2(960, 540), sample.terrain, Vector2(96, 90))
		data.view = Rect2(0, 140, 960, 400)
		atlas_data[id] = data
		var points: Array[Dictionary] = []
		for child in sample.get_children():
			if child is Marker:
				points.append({"kind": child.kind, "at": child.position - Vector2(0, 18),
					"target": child.target, "caption": child.caption, "id": child.name})
		landmark_data[id] = points
		sample.free()
	world_map.maps = atlas_data


func _map_landmarks() -> Dictionary:
	var result := {}
	for id: StringName in landmark_data:
		var points: Array[Dictionary] = []
		for marker: Dictionary in landmark_data[id]:
			var item := {"at": marker.at, "kind": marker.kind}
			match marker.kind:
				Kind.CHECKPOINT:
					item.label = "Checkpoint đang dùng" if id == checkpoint_biome else "Checkpoint"
					item.color = MapView.AMBER
				Kind.STATION:
					item.station = true
					item.label = "Trạm đã mở" if stations.has(id) else "Trạm chưa kích hoạt"
					item.color = MapView.JADE if stations.has(id) else MapView.MUTED
				Kind.EXIT:
					var is_shortcut: bool = (id == &"village" and marker.target == &"cave") or (
						id == &"cave" and marker.target == &"village")
					item.label = "Lối đến " + atlas_data[marker.target].title
					if is_shortcut and not shortcut_open:
						item.label = "Cửa hầm chưa mở"
					elif marker.target == &"snow" and not skills.has(&"wall"):
						item.label = "Đèo Tuyết · cần Bật Tường"
					item.color = MapView.AMBER if is_shortcut else MapView.MUTED
					if not is_shortcut or shortcut_open:
						item.exit = marker.target
				Kind.LADDER, Kind.TREE:
					item.label = "Thang gỗ" if marker.kind == Kind.LADDER else "Cây leo"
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
					if caches.has(id) or (id == &"temple" and not lit.has(&"Lamp")):
						continue
					item.label = "Vật mẫu"
					item.color = Color("#efcd91")
				_:
					continue
			points.append(item)
		result[id] = points
	return result


func _discover() -> void:
	var data: AreaMap = atlas_data[biome]
	var at := runner.position - Vector2(0, 18)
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
	config.set_value("world", "checkpoint_biome", checkpoint_biome)
	config.set_value("world", "checkpoint_marker", checkpoint_marker)
	config.set_value("world", "stations", stations)
	config.set_value("world", "visited", visited)
	config.set_value("world", "lit", lit)
	config.set_value("world", "caches", caches)
	config.set_value("world", "skills", skills)
	config.set_value("world", "shortcut_open", shortcut_open)
	var explored := {}
	for id: StringName in atlas_data:
		if visited.has(id):
			explored[id] = atlas_data[id].to_save()
	config.set_value("map", "explored", explored)
	config.set_value("map", "pins", pins)
	if config.save(SAVE_PATH) == OK:
		exploration_dirty = false
	else:
		push_warning("Không lưu được bản đồ thử.")


func _load() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var saved := StringName(config.get_value("world", "checkpoint_biome", &"village"))
	if MAPS.has(saved):
		checkpoint_biome = saved
		checkpoint_marker = StringName(config.get_value("world", "checkpoint_marker", &"Lantern"))
	stations = config.get_value("world", "stations", [])
	visited = config.get_value("world", "visited", [&"village"])
	lit = config.get_value("world", "lit", [])
	caches = config.get_value("world", "caches", [])
	skills = config.get_value("world", "skills", [])
	shortcut_open = config.get_value("world", "shortcut_open", false)
	var explored: Dictionary = config.get_value("map", "explored", {})
	for id: StringName in atlas_data:
		if explored.has(id):
			atlas_data[id].load_save(explored[id])
		elif stations.has(id):
			# Earlier saves knew activated stations but did not store explored cells.
			for marker: Dictionary in landmark_data[id]:
				if marker.kind == Kind.STATION:
					atlas_data[id].discover_around(marker.at)
	var saved_pins: Dictionary = config.get_value("map", "pins", {})
	pins.merge(saved_pins)
