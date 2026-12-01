extends Control

signal pin_changed(region: StringName, at: Vector2)
signal travel_requested(region: StringName)

const Kind := preload("res://world/prototype/map_marker.gd").Kind
const SIZE := Vector2(960, 540)
const FRAME := Rect2(24, 94, 912, 360)
const INK := Color("#e5eedf")
const MUTED := Color("#9fb5b3")
const JADE := Color("#92e6be")
const AMBER := Color("#ffc483")
const PINK := Color("#efadd0")
const REGIONS := {
	&"village": Vector2(160, 190), &"forest": Vector2(385, 227),
	&"cave": Vector2(606, 270), &"temple": Vector2(397, 402),
	&"snow": Vector2(629, 111), &"desert": Vector2(842, 156),
}
const PALETTES := {
	&"village": Color("#bac28a"), &"forest": Color("#85b9a3"), &"cave": Color("#81a9ba"),
	&"temple": Color("#b9a1c9"), &"snow": Color("#b5d6e1"), &"desert": Color("#dcac80"),
}
const LEGEND := [
	[[Kind.CHECKPOINT], "● Checkpoint"], [[Kind.STATION], "◆ Trạm"], [[Kind.EXIT], "□ Lối đi"],
	[[Kind.LADDER, Kind.TREE], "‖ Thang, cây"], [[Kind.TRAINER], "^ Học kỹ năng"], [[Kind.CACHE], "▬ Vật mẫu"],
	[[Kind.LAMP], "○ Đèn"], [[Kind.TRAP], "× Bẫy"],
]
const LINKS := [
	[&"village", &"forest"], [&"forest", &"cave"], [&"forest", &"temple"],
	[&"cave", &"snow"], [&"snow", &"desert"],
]

var maps: Dictionary
var landmarks: Dictionary
var pins: Dictionary
var visited: Array
var stations: Array
var player_region: StringName
var checkpoint_region: StringName
var player_position: Vector2
var shortcut_open := false
var can_travel := false

var region: StringName
var selected: StringName
var picked: Dictionary = {}
var scale_map := 1.0
var center := Vector2(480, 260)
var home_scale := 1.0
var views: Dictionary = {}
var hit_points: Array[Dictionary] = []
var pointer_start := Vector2.INF
var moving := false
var surface: Control
var sheet: Control
var title: Label
var detail: Label
var zoom_label: Label
var inspect: Button
var travel: Button
var legend: Label


func _ready() -> void:
	size = SIZE
	var backdrop := ColorRect.new()
	backdrop.color = Color("#101c24")
	backdrop.size = SIZE
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	title = _label(Vector2(24, 12), 26)
	_button("Thế giới", Rect2(24, 54, 90, 30), _show_world)
	_button("Khu hiện tại", Rect2(120, 54, 108, 30), _locate)
	_button("−", Rect2(696, 54, 40, 30), _zoom_step.bind(1.0 / 1.2))
	zoom_label = _label(Vector2(746, 59), 16)
	_button("+", Rect2(809, 54, 40, 30), _zoom_step.bind(1.2))
	_button("Đóng", Rect2(857, 54, 79, 30), hide)
	surface = Control.new()
	surface.position = FRAME.position
	surface.size = FRAME.size
	surface.clip_contents = true
	surface.focus_mode = Control.FOCUS_ALL
	surface.gui_input.connect(_map_input)
	surface.mouse_exited.connect(_release_drag)
	add_child(surface)
	sheet = Control.new()
	sheet.size = FRAME.size
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.draw.connect(_draw_sheet)
	surface.add_child(sheet)
	detail = _label(Vector2(24, 467), 16)
	detail.size.x = 602
	detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	legend = _label(Vector2(24, 488), 13)
	legend.modulate = MUTED
	var hint := _label(Vector2(24, 511), 13)
	hint.text = "Kéo / mũi tên · Cuộn / + − thu phóng · Q/E chọn vùng · F định vị · Chuột phải ghim · Esc đóng"
	hint.modulate = MUTED
	inspect = _button("Xem vùng", Rect2(653, 465, 123, 33), _inspect_selected)
	travel = _button("Dịch chuyển", Rect2(788, 465, 148, 33), _request_travel)
	hide()


func open(force_world := false) -> void:
	_release_drag()
	if selected.is_empty() or force_world:
		_show_world()
	if force_world:
		center = _bounds().get_center()
		scale_map = home_scale
	show()
	_refresh()
	surface.grab_focus()


func _show_world() -> void:
	_switch_view(&"")
	selected = player_region
	_refresh()


func _locate() -> void:
	_switch_view(player_region)
	center = player_position - Vector2(0, 70)
	scale_map = clampf(1.05, home_scale * 0.72, _max_scale())
	_refresh()


func _inspect_selected() -> void:
	if visited.has(selected):
		_switch_view(selected)
		_refresh()


func _switch_view(next: StringName) -> void:
	if region != next or views.is_empty():
		var first_view := views.is_empty() and region.is_empty()
		if not first_view:
			views[region] = Vector3(center.x, center.y, scale_map)
		region = next
		var bounds := _bounds()
		center = bounds.get_center()
		home_scale = minf(FRAME.size.x / bounds.size.x, FRAME.size.y / bounds.size.y)
		scale_map = home_scale
		if views.has(region):
			var stored: Vector3 = views[region]
			center = Vector2(stored.x, stored.y)
			scale_map = stored.z
		else:
			views[region] = Vector3(center.x, center.y, scale_map)
	picked.clear()


func _bounds() -> Rect2:
	return Rect2(36, 58, 925, 422) if region.is_empty() else maps[region].view


func _refresh() -> void:
	var bounds := _bounds()
	var limit := bounds.size * 0.40
	center = center.clamp(bounds.get_center() - limit, bounds.get_center() + limit)
	title.text = "Bản đồ thế giới" if region.is_empty() else maps[region].title
	# Khu: 100% là kích thước thật trong game. Thế giới: so với khung vừa màn.
	zoom_label.text = "%d%%" % roundi((scale_map / home_scale if region.is_empty() else scale_map) * 100)
	legend.text = "● Checkpoint    ◆ Trạm    ─ Đường tắt đã mở" if region.is_empty() else _region_legend()
	inspect.visible = region.is_empty() or picked.has("exit")
	inspect.disabled = not visited.has(picked.get("exit", selected))
	if picked.has("exit"):
		selected = picked.exit
	var target := _travel_target()
	travel.visible = (region.is_empty() and stations.has(selected)) or picked.get("station", false)
	travel.disabled = target.is_empty()
	travel.tooltip_text = "Hãy mở bản đồ cạnh một trạm đã kích hoạt." if not can_travel else ""
	if not picked.is_empty():
		detail.text = picked.label
	elif region.is_empty():
		var state := "đã khám phá" if visited.has(selected) else "chưa khám phá"
		var name: String = maps[selected].title
		detail.text = "%s · %s%s" % [name, state, " · trạm đã mở" if stations.has(selected) else ""]
	else:
		detail.text = "Chọn một biểu tượng để xem chi tiết."
	sheet.queue_redraw()


## Chú giải chỉ liệt kê loại biểu tượng có trong khu đang xem, cùng hình với `_plot()`.
func _region_legend() -> String:
	var present := {}
	for marker: Dictionary in landmarks.get(region, []):
		present[marker.kind] = true
	var parts := ["▲ Vị trí"]
	for entry in LEGEND:
		for kind in entry[0]:
			if present.has(kind):
				parts.append(entry[1])
				break
	parts.append("⚑ Ghim")
	return "   ".join(parts)


func _travel_target() -> StringName:
	var target := selected if region.is_empty() else region
	var is_station: bool = region.is_empty() or picked.get("station", false)
	return target if is_station and can_travel and target != player_region and stations.has(target) else &""


func _request_travel() -> void:
	var target := _travel_target()
	if not target.is_empty():
		travel_requested.emit(target)


func _zoom_step(factor: float) -> void:
	_zoom_at(factor, FRAME.size / 2.0)


func _zoom_at(factor: float, cursor: Vector2) -> void:
	var anchor := _world(cursor)
	scale_map = clampf(scale_map * factor, home_scale * 0.72, _max_scale())
	center = anchor - (cursor - FRAME.size / 2.0) / scale_map
	_refresh()


## Large regions start far out, so allow zooming in to about real size.
func _max_scale() -> float:
	return maxf(home_scale * 3.5, 1.2)


func _screen(at: Vector2) -> Vector2:
	return FRAME.size / 2.0 + (at - center) * scale_map


func _world(at: Vector2) -> Vector2:
	return center + (at - FRAME.size / 2.0) / scale_map


func _map_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_zoom_at(1.2 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.2, event.position)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				pointer_start = event.position
				moving = false
			else:
				if pointer_start != Vector2.INF and not moving:
					_select_at(event.position)
				_release_drag()
		elif event.pressed and event.button_index == MOUSE_BUTTON_RIGHT and not region.is_empty():
			var at := _world(event.position)
			if Rect2(Vector2.ZERO, maps[region].size).has_point(at) and maps[region].is_discovered_at(at):
				pin_changed.emit(region, at)
				_refresh()
		surface.accept_event()
	elif event is InputEventMouseMotion and pointer_start != Vector2.INF:
		if moving or pointer_start.distance_to(event.position) > 5.0:
			moving = true
			center -= event.relative / scale_map
			_refresh()
		surface.accept_event()
	elif event is InputEventKey and event.pressed:
		_key(event)


func _release_drag() -> void:
	pointer_start = Vector2.INF
	moving = false


func _key(event: InputEventKey) -> void:
	var movement := Vector2.ZERO
	match event.keycode:
		KEY_LEFT: movement.x = -1
		KEY_RIGHT: movement.x = 1
		KEY_UP: movement.y = -1
		KEY_DOWN: movement.y = 1
		KEY_EQUAL, KEY_PLUS, KEY_KP_ADD: _zoom_step(1.2)
		KEY_MINUS, KEY_KP_SUBTRACT: _zoom_step(1.0 / 1.2)
		KEY_F: _locate()
		KEY_ENTER, KEY_KP_ENTER:
			if region.is_empty() or picked.has("exit"):
				_inspect_selected()
			else:
				_request_travel()
		KEY_Q, KEY_E:
			if region.is_empty():
				var keys := REGIONS.keys()
				selected = keys[posmod(keys.find(selected) + (-1 if event.keycode == KEY_Q else 1), keys.size())]
				_refresh()
		_: return
	if movement != Vector2.ZERO:
		center += movement * 26.0 / scale_map
		_refresh()
	surface.accept_event()


func _select_at(point: Vector2) -> void:
	if region.is_empty():
		for id: StringName in REGIONS:
			if _region_card(id).has_point(point):
				if selected == id and visited.has(id):
					_switch_view(id)
				else:
					selected = id
				_refresh()
				return
	else:
		picked = {}
		var distance := 13.0
		for item in hit_points:
			var current: float = item.point.distance_to(point)
			if current < distance:
				picked = item.duplicate()
				distance = current
		_refresh()


func _draw_sheet() -> void:
	hit_points.clear()
	sheet.draw_rect(Rect2(Vector2.ZERO, FRAME.size), Color("#192a33"))
	var top_left := _world(Vector2.ZERO)
	var bottom_right := _world(FRAME.size)
	for x in range(floori(top_left.x / 80.0) * 80, ceili(bottom_right.x) + 1, 80):
		for y in range(floori(top_left.y / 72.0) * 72, ceili(bottom_right.y) + 1, 72):
			sheet.draw_circle(_screen(Vector2(x, y)), 1, Color("#364952"))
	if region.is_empty():
		_draw_world()
	else:
		_draw_region()
	sheet.draw_rect(Rect2(Vector2.ZERO, FRAME.size), Color("#36505b"), false, 2)


func _region_card(id: StringName) -> Rect2:
	var at := _screen(REGIONS[id])
	var width := clampf(166.0 * scale_map / home_scale, 126.0, 166.0)
	return Rect2(at - Vector2(width / 2.0, 26), Vector2(width, 52))


func _draw_world() -> void:
	for link in LINKS:
		var a: Vector2 = _screen(REGIONS[link[0]])
		var b: Vector2 = _screen(REGIONS[link[1]])
		var known: bool = visited.has(link[0]) and visited.has(link[1])
		sheet.draw_line(a, b, Color("#6a9690") if known else Color("#445761"), 2, true)
	if shortcut_open:
		var route := PackedVector2Array([_screen(REGIONS[&"village"]), _screen(Vector2(160, 339)),
			_screen(Vector2(559, 339)), _screen(REGIONS[&"cave"])])
		sheet.draw_polyline(route, AMBER, 2, true)
	for id: StringName in REGIONS:
		var card := _region_card(id)
		var color: Color = PALETTES[id] if visited.has(id) else MUTED
		var state := "Đang ở đây" if id == player_region else ("Đã đến" if visited.has(id) else "Chưa đến")
		sheet.draw_rect(card, Color("#2b454b") if selected == id else Color("#20343d"))
		sheet.draw_rect(card, color, false, 2 if selected == id else 1)
		_print(card.position + Vector2(9, 20), maps[id].title, color, 15)
		_print(card.position + Vector2(9, 40), state, INK if id == player_region else MUTED, 12)
		if stations.has(id):
			_diamond(card.end - Vector2(14, 13), 5, JADE)
		if checkpoint_region == id:
			sheet.draw_circle(card.end - Vector2(31, 13), 4, AMBER)


func _draw_region() -> void:
	var data: AreaMap = maps[region]
	var color: Color = PALETTES[region]
	for row in range(data.rows):
		for column in range(data.columns):
			if not data.is_discovered(column, row):
				continue
			var tile := Rect2(Vector2(column, row) * data.cell, data.cell)
			sheet.draw_rect(Rect2(_screen(tile.position), tile.size * scale_map), Color("#233941"))
			for slab in data.terrain:
				var part := tile.intersection(slab).intersection(Rect2(Vector2.ZERO, data.size))
				if not part.has_area():
					continue
				var start := _screen(part.position)
				var finish := _screen(Vector2(part.end.x, part.position.y))
				sheet.draw_rect(Rect2(start, part.size * scale_map), color.darkened(0.57))
				if is_equal_approx(part.position.y, slab.position.y):
					sheet.draw_line(start, finish, color, 2)
	for marker: Dictionary in landmarks[region]:
		var at: Vector2 = marker.at
		if data.is_discovered_at(at):
			_plot(marker, _screen(at), marker.color)
	for pin: Vector2 in pins.get(region, []):
		_plot({"label": "Ghim cá nhân · Chuột phải để bỏ", "kind": &"pin"}, _screen(pin), PINK)
	if region == player_region:
		var at := _screen(player_position - Vector2(0, 19))
		_plot({"label": "Vị trí hiện tại", "kind": &"player"}, at, Color.WHITE)


func _plot(item: Dictionary, at: Vector2, color: Color) -> void:
	sheet.draw_circle(at, 9, Color("#172833"))
	match item.kind:
		Kind.CHECKPOINT:
			sheet.draw_circle(at, 5, color)
		Kind.EXIT:
			sheet.draw_rect(Rect2(at - Vector2(5, 5), Vector2(10, 10)), color, false, 2)
		&"pin":
			sheet.draw_line(at + Vector2(-3, -6), at + Vector2(-3, 6), color, 2)
			sheet.draw_rect(Rect2(at + Vector2(-2, -6), Vector2(8, 6)), color)
		&"player":
			sheet.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -7),
				at + Vector2(7, 5), at + Vector2(-7, 5)]), color)
		Kind.STATION:
			_diamond(at, 6, color)
		Kind.LADDER, Kind.TREE:
			sheet.draw_line(at + Vector2(-3, -6), at + Vector2(-3, 6), color, 2)
			sheet.draw_line(at + Vector2(3, -6), at + Vector2(3, 6), color, 2)
			for rung in [-3.0, 1.0, 5.0]:
				sheet.draw_line(at + Vector2(-3, rung), at + Vector2(3, rung), color, 1)
		Kind.TRAP:
			sheet.draw_line(at + Vector2(-4, -4), at + Vector2(4, 4), color, 2)
			sheet.draw_line(at + Vector2(4, -4), at + Vector2(-4, 4), color, 2)
		Kind.TRAINER:
			sheet.draw_polyline(PackedVector2Array([at + Vector2(-5, 3), at + Vector2(0, -3),
				at + Vector2(5, 3)]), color, 2.5)
		Kind.LAMP:
			sheet.draw_arc(at, 5, 0, TAU, 16, color, 2)
		Kind.CACHE:
			sheet.draw_rect(Rect2(at - Vector2(6, 3), Vector2(12, 6)), color)
		_:
			sheet.draw_circle(at, 3, color)
	hit_points.append({"point": at, "label": item.label, "exit": item.exit} if item.has("exit")
		else {"point": at, "label": item.label, "station": item.get("station", false)})


func _diamond(at: Vector2, radius: float, color: Color) -> void:
	sheet.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -radius), at + Vector2(radius, 0),
		at + Vector2(0, radius), at + Vector2(-radius, 0)]), color)


func _print(at: Vector2, line: String, color: Color, font_size: int) -> void:
	sheet.draw_string(ThemeDB.fallback_font, at, line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _label(at: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.position = at
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", INK)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label


func _button(caption: String, area: Rect2, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = area.position
	button.size = area.size
	button.pressed.connect(func() -> void:
		action.call()
		if visible:
			surface.grab_focus())
	add_child(button)
	return button
