extends Control
## Pause menu for character, bag, skills, map and combat feedback.
## Keyboard and pointer share selection and item actions.

enum Tab { CHARACTER, BAG, SKILLS, MAP, SETTINGS }
enum Focus { EQUIPMENT, BAG }

const ActorArt := preload("res://art/actor_art.gd")
const TAB_NAMES := ["Nhân vật", "Túi đồ", "Kỹ năng", "Bản đồ", "Cài đặt"]
const TAB_ICONS := [&"person", &"bag", &"slash", &"map", &"settings"]
const SETTING_LABELS := ["Rung màn hình", "Khựng khi trúng đòn", "Hạt va chạm", "Số sát thương", "Kiểu máu"]
const SETTING_CHOICES := [
	["Tắt", "Bật"], ["Tắt", "Bật"], ["Tắt", "Ít", "Đầy đủ"],
	["Tắt", "Bật"], ["Theo vật liệu", "Máu đỏ"],
]
const CLOSE_RECT := Rect2(824, 28, 84, 44)
const BAG_COLUMNS := 6
const BAG_ROWS := Inventory.SIZE / BAG_COLUMNS
const MESSAGE_TIME := 2.2
## Paper-doll layout of the four slots as (column, row) on a 3×3 grid.
const DOLL := {
	ItemData.Slot.HAT: Vector2i(1, 0),
	ItemData.Slot.WEAPON: Vector2i(0, 1),
	ItemData.Slot.ARMOR: Vector2i(2, 1),
	ItemData.Slot.BOOTS: Vector2i(1, 2),
}
const RESULT_TEXT := {
	SkillCaster.Result.LOCKED: "Kỹ năng chưa mở khóa",
	SkillCaster.Result.MAX_LEVEL: "Đã đạt cấp tối đa",
	SkillCaster.Result.NO_POINTS: "Chưa đủ điểm kỹ năng",
	SkillCaster.Result.LEVEL_TOO_LOW: "Cấp nhân vật chưa đủ",
}

var ninja: Ninja
var world: Node
var is_open := false
var touch_mode := false
var tab := Tab.CHARACTER
var focus := Focus.BAG
var equip_focus: int = ItemData.Slot.WEAPON
var bag_focus := 0
var skill_focus := 0
var setting_focus := 0
var message := ""
var message_time := 0.0
## Bag index waiting for a second X press to confirm dropping equipment.
var pending_drop := -1
var map_origin := Vector2.ZERO
var map_scale := 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	size = Vector2(960, 540)
	touch_mode = DisplayServer.is_touchscreen_available()
	visible = false


func bind(target: Ninja, level: Node) -> void:
	ninja = target
	world = level


func open(start_tab: Tab) -> void:
	is_open = true
	tab = start_tab
	focus = Focus.BAG
	pending_drop = -1
	visible = true
	get_tree().paused = true
	queue_redraw()


func close() -> void:
	is_open = false
	visible = false
	get_tree().paused = false


func _process(delta: float) -> void:
	if ninja == null:
		return
	if not is_open:
		if ninja.finished:
			return
		if Input.is_action_just_pressed("menu"):
			open(Tab.CHARACTER)
		elif Input.is_action_just_pressed("map"):
			open(Tab.MAP)
		return

	message_time = maxf(0.0, message_time - delta)
	if Input.is_action_just_pressed("menu") or Input.is_action_just_pressed("ui_cancel") \
			or (tab == Tab.MAP and Input.is_action_just_pressed("map")):
		close()
		return
	if Input.is_action_just_pressed("tab_prev"):
		switch_tab(-1)
	elif Input.is_action_just_pressed("tab_next"):
		switch_tab(1)
	else:
		match tab:
			Tab.CHARACTER:
				handle_character()
			Tab.BAG:
				focus = Focus.BAG
				handle_bag()
			Tab.SKILLS:
				handle_skills()
			Tab.SETTINGS:
				handle_settings()
	queue_redraw()


func switch_tab(step: int) -> void:
	tab = posmod(tab + step, TAB_NAMES.size()) as Tab
	pending_drop = -1
	focus = Focus.BAG


func say(text: String) -> void:
	message = text
	message_time = MESSAGE_TIME


# --- Input ----------------------------------------------------------------------

func direction_pressed() -> Vector2i:
	if Input.is_action_just_pressed("ui_left") or Input.is_action_just_pressed("move_left"):
		return Vector2i.LEFT
	if Input.is_action_just_pressed("ui_right") or Input.is_action_just_pressed("move_right"):
		return Vector2i.RIGHT
	if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("menu_up"):
		return Vector2i.UP
	if Input.is_action_just_pressed("ui_down") or Input.is_action_just_pressed("crouch"):
		return Vector2i.DOWN
	return Vector2i.ZERO


func confirm_pressed() -> bool:
	return Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("attack")


func handle_character() -> void:
	if focus == Focus.EQUIPMENT:
		var step := direction_pressed()
		if step != Vector2i.ZERO:
			move_equip_focus(step)
		elif confirm_pressed():
			use_focused()
		return
	handle_bag()


func move_equip_focus(step: Vector2i) -> void:
	if equip_focus == ItemData.Slot.ARMOR and step == Vector2i.RIGHT:
		# Leaving the doll on the right enters the bag.
		focus = Focus.BAG
		bag_focus = BAG_COLUMNS
		return
	var at: Vector2i = DOLL[equip_focus] + step
	for slot in DOLL:
		if DOLL[slot] == at:
			equip_focus = slot
			return
	# Diagonal gaps on the 3×3 grid: snap to the nearest slot in that direction.
	if step.y != 0:
		equip_focus = ItemData.Slot.HAT if step.y < 0 else ItemData.Slot.BOOTS
	elif step.x != 0:
		equip_focus = ItemData.Slot.WEAPON if step.x < 0 else ItemData.Slot.ARMOR


func handle_bag() -> void:
	var step := direction_pressed()
	if step != Vector2i.ZERO:
		pending_drop = -1
		var column := bag_focus % BAG_COLUMNS
		var row := bag_focus / BAG_COLUMNS
		if step.x < 0 and column == 0 and tab == Tab.CHARACTER:
			focus = Focus.EQUIPMENT
			equip_focus = ItemData.Slot.ARMOR
			return
		column = clampi(column + step.x, 0, BAG_COLUMNS - 1)
		row = clampi(row + step.y, 0, BAG_ROWS - 1)
		bag_focus = row * BAG_COLUMNS + column
		return
	if confirm_pressed():
		use_focused()
	elif Input.is_action_just_pressed("drop_item"):
		drop_focused()


func use_focused() -> void:
	pending_drop = -1
	if tab == Tab.CHARACTER and focus == Focus.EQUIPMENT:
		var item := ninja.equipment.get_item(equip_focus)
		if item == null:
			say("Ô %s đang trống" % ItemData.SLOT_NAMES[equip_focus])
		elif ninja.equipment.unequip(equip_focus, ninja.inventory):
			say("Đã tháo %s" % item.display_name)
		else:
			say("Túi đầy, không tháo được")
		return
	var result := ninja.use_item(bag_focus)
	say(result if not result.is_empty() else "Ô trống")


func drop_focused() -> void:
	var item := ninja.inventory.item_at(bag_focus)
	if item == null:
		return
	if item.kind == ItemData.Kind.QUEST:
		say("Không thể vứt vật phẩm nhiệm vụ")
		return
	if item.is_equipment() and pending_drop != bag_focus:
		pending_drop = bag_focus
		say("Xác nhận vứt %s" % item.display_name)
		return
	pending_drop = -1
	ninja.inventory.remove_at(bag_focus, ninja.inventory.count_at(bag_focus))
	say("Đã vứt %s" % item.display_name)


func handle_skills() -> void:
	var step := direction_pressed()
	if step.y != 0:
		skill_focus = clampi(skill_focus + step.y, 0, SkillCaster.SLOT_COUNT - 1)
	elif confirm_pressed():
		upgrade_focused()


func upgrade_focused() -> void:
	var skill := ninja.caster.get_skill(skill_focus)
	var result := ninja.caster.upgrade(skill_focus, ninja.progression)
	if result == SkillCaster.Result.OK:
		say("%s lên cấp %d" % [skill.display_name, ninja.caster.level_of(skill.id)])
	else:
		say(RESULT_TEXT.get(result, "Không nâng được"))


func handle_settings() -> void:
	var step := direction_pressed()
	if step.y != 0:
		setting_focus = clampi(setting_focus + step.y, 0, SETTING_LABELS.size() - 1)
	elif step.x != 0 or confirm_pressed():
		var change := step.x if step.x != 0 else 1
		var option := GameFeel.get_option(setting_focus)
		set_feedback(setting_focus, posmod(option + change, SETTING_CHOICES[setting_focus].size()))


func set_feedback(option: int, value: int) -> void:
	setting_focus = option
	if value == GameFeel.get_option(option):
		return
	GameFeel.set_option(option, value)
	if GameFeel.save_preferences() != OK:
		say("Không lưu được cài đặt")


func _gui_input(event: InputEvent) -> void:
	if not is_open:
		return
	var point: Vector2
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		point = event.position
	elif event is InputEventScreenTouch and event.pressed and not Input.emulate_mouse_from_touch:
		point = event.position
	else:
		return
	if CLOSE_RECT.has_point(point):
		close()
	else:
		select_at(point)
	accept_event()
	queue_redraw()


func select_at(point: Vector2) -> void:
	for index in range(TAB_NAMES.size()):
		if tab_rect(index).has_point(point):
			tab = index as Tab
			focus = Focus.BAG
			pending_drop = -1
			return
	if tab == Tab.SETTINGS:
		for row in range(SETTING_LABELS.size()):
			for option in range(SETTING_CHOICES[row].size()):
				if setting_option_rect(row, option).has_point(point):
					set_feedback(row, option)
					return
	elif tab == Tab.SKILLS:
		for slot in range(SkillCaster.SLOT_COUNT):
			if skill_rect(slot).has_point(point):
				skill_focus = slot
				if skill_action_rect(slot).has_point(point) and ninja.caster.can_upgrade(slot, ninja.progression) == SkillCaster.Result.OK:
					upgrade_focused()
				break
	elif tab == Tab.CHARACTER or tab == Tab.BAG:
		select_item_at(point)


func select_item_at(point: Vector2) -> void:
	var detail := detail_rect()
	if detail.has_point(point):
		var item := focused_item()
		var worn := tab == Tab.CHARACTER and focus == Focus.EQUIPMENT
		if item != null and item_action_rect(detail).has_point(point) and (item.is_equipment() or item.kind == ItemData.Kind.CONSUMABLE):
			use_focused()
		elif item != null and drop_action_rect(detail).has_point(point) and not worn and item.kind != ItemData.Kind.QUEST:
			drop_focused()
		return
	if tab == Tab.CHARACTER:
		for slot in DOLL:
			if doll_rect(slot).has_point(point):
				focus = Focus.EQUIPMENT
				equip_focus = slot
				pending_drop = -1
				return
	for index in range(Inventory.SIZE):
		if bag_rect(index).has_point(point):
			focus = Focus.BAG
			bag_focus = index
			pending_drop = -1
			return


# --- Drawing --------------------------------------------------------------------

func _draw() -> void:
	if not is_open or ninja == null:
		return
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.05, 0.09, 0.78))
	Palette.panel(self, Rect2(30, 20, 900, 500))
	draw_tabs(font)
	match tab:
		Tab.CHARACTER:
			draw_character(font)
		Tab.BAG:
			draw_bag_tab(font)
		Tab.SKILLS:
			draw_skills(font)
		Tab.MAP:
			draw_map(font)
		Tab.SETTINGS:
			draw_settings(font)
	draw_footer(font)


func tab_rect(index: int) -> Rect2:
	return Rect2(50 + index * 144, 28, 134, 44)


func draw_tabs(font: Font) -> void:
	for index in range(TAB_NAMES.size()):
		var active := index == tab
		var rect := tab_rect(index)
		draw_rect(rect, Palette.EMPTY if active or rect.has_point(get_local_mouse_position()) else Palette.PANEL_DEEP)
		if active:
			draw_rect(Rect2(rect.position.x, rect.end.y - 3, rect.size.x, 3), Palette.XP)
		var color := Palette.WHITE if active else Palette.MUTED
		Palette.icon(self, TAB_ICONS[index], Rect2(rect.position + Vector2(9, 10), Vector2(24, 24)), Palette.XP if active else color)
		draw_string(font, rect.position + Vector2(41, 28), TAB_NAMES[index], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)
	if not touch_mode:
		draw_string(font, Vector2(760, 54), "Q / E", HORIZONTAL_ALIGNMENT_CENTER, 64, 13, Palette.MUTED)
	draw_action(font, CLOSE_RECT, "Đóng")
	draw_line(Vector2(42, 76), Vector2(918, 76), Palette.BORDER, 1.0)


func draw_action(font: Font, rect: Rect2, label: String, tint := Palette.XP) -> void:
	var hovered := rect.has_point(get_local_mouse_position())
	draw_rect(rect, Palette.EMPTY if hovered else Palette.PANEL)
	draw_rect(rect, tint, false, 1.0)
	draw_string(font, rect.position + Vector2(0, 27), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 14, tint)


func draw_footer(font: Font) -> void:
	var hint := ""
	match tab:
		Tab.CHARACTER, Tab.BAG:
			hint = "Mũi tên / WASD  chọn     Enter / J  mặc · dùng · tháo     X  vứt"
		Tab.SKILLS:
			hint = "Mũi tên lên/xuống  chọn kỹ năng     Enter / J  nâng cấp"
		Tab.MAP:
			hint = "M / Tab  đóng bản đồ"
		Tab.SETTINGS:
			hint = "↑ ↓  chọn mục     ← → / Enter  đổi giá trị"
	draw_line(Vector2(42, 488), Vector2(918, 488), Palette.BORDER, 1.0)
	if not touch_mode:
		draw_string(font, Vector2(50, 509), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Palette.MUTED)
	if message_time > 0.0:
		draw_string(font, Vector2(560, 509), message, HORIZONTAL_ALIGNMENT_RIGHT, 350, 14, Palette.ACCENT)


# Combat feedback ----------------------------------------------------------------

func setting_row_rect(row: int) -> Rect2:
	return Rect2(50, 88 + row * 77, 860, 66)


func setting_option_rect(row: int, option: int) -> Rect2:
	var rect := setting_row_rect(row)
	const WIDTH := 125
	const GAP := 8
	var count: int = SETTING_CHOICES[row].size()
	var start := rect.end.x - 12 - count * WIDTH - (count - 1) * GAP
	return Rect2(start + option * (WIDTH + GAP), rect.position.y + 9, WIDTH, 48)


func draw_settings(font: Font) -> void:
	for row in range(SETTING_LABELS.size()):
		var rect := setting_row_rect(row)
		var focused := row == setting_focus and not touch_mode
		draw_rect(rect, Palette.PANEL_DEEP)
		if focused:
			draw_rect(Rect2(rect.position, Vector2(3, rect.size.y)), Palette.XP)
		draw_string(font, rect.position + Vector2(18, 39), SETTING_LABELS[row], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Palette.WHITE)
		var value := GameFeel.get_option(row)
		for option in range(SETTING_CHOICES[row].size()):
			var button := setting_option_rect(row, option)
			var selected := option == value
			var tint := Palette.XP if selected else Palette.MUTED
			var fill := Palette.EMPTY if selected or button.has_point(get_local_mouse_position()) else Palette.PANEL
			draw_rect(button, fill)
			draw_rect(button, tint if selected else Palette.BORDER, false, 2.0 if selected else 1.0)
			draw_string(font, button.position + Vector2(0, 30), SETTING_CHOICES[row][option], HORIZONTAL_ALIGNMENT_CENTER, button.size.x, 15, tint)


# Character tab -------------------------------------------------------------------

func doll_rect(slot: int) -> Rect2:
	var at: Vector2i = DOLL[slot]
	return Rect2(Vector2(58, 88) + Vector2(at) * Vector2(76, 67), Vector2(60, 58))


func detail_rect() -> Rect2:
	return Rect2(706, 84, 212, 396) if tab == Tab.CHARACTER else Rect2(470, 84, 448, 396)


func draw_character(font: Font) -> void:
	Palette.panel(self, Rect2(50, 84, 300, 207), Palette.PANEL_DEEP)
	draw_rect(Rect2(117, 145, 96, 72), Palette.PANEL)
	ActorArt.ninja(self, ninja.equipment.get_item(ItemData.Slot.WEAPON), 1.0, &"idle", 0.0, ninja.equipment, false, 1.63, Vector2(157, 211))
	for slot in DOLL:
		var item := ninja.equipment.get_item(slot)
		draw_item_slot(font, doll_rect(slot), item, 1, focus == Focus.EQUIPMENT and equip_focus == slot, ItemData.SLOT_NAMES[slot])
	draw_string(font, Vector2(229, 112), "TRANG BỊ", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Palette.XP)
	draw_stats(font, Rect2(50, 300, 300, 180))
	draw_bag_grid(font, focus == Focus.BAG)
	draw_string(font, Vector2(372, 322), "Túi %d/%d" % [ninja.inventory.used_slots(), Inventory.SIZE], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Palette.MUTED)
	draw_detail(font, detail_rect())


func draw_stats(font: Font, rect: Rect2) -> void:
	Palette.panel(self, rect, Palette.PANEL_DEEP)
	draw_string(font, rect.position + Vector2(14, 24), "CHỈ SỐ", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Palette.ACCENT)
	var now := ninja.stats.snapshot()
	var after := now
	var item := focused_item()
	if item != null and item.is_equipment() and focus == Focus.BAG:
		after = ninja.stats.preview(ninja.equipment, item)
	var rows := [
		["Sát thương", "attack", false],
		["Máu tối đa", "max_health", false],
		["Giáp", "armor", false],
		["Tốc độ", "move_speed", true],
	]
	for index in range(rows.size()):
		var row: Array = rows[index]
		var y := rect.position.y + 54 + index * 30
		var value: float = now[row[1]]
		var next: float = after[row[1]]
		draw_string(font, Vector2(rect.position.x + 14, y), row[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Palette.MUTED)
		draw_string(font, Vector2(rect.position.x + 130, y), stat_text(value, row[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Palette.WHITE)
		if not is_equal_approx(value, next):
			var up := next > value
			var label := "Thành %s" % stat_text(next, row[2])
			draw_string(font, Vector2(rect.position.x + 190, y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Palette.GOOD if up else Palette.WARN)
	if ninja.stats.speed_bonus >= CharacterStats.SPEED_CAP:
		draw_string(font, rect.position + Vector2(14, rect.size.y - 10), "Tốc độ đã đạt giới hạn +15%", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Palette.MUTED)


func stat_text(value: float, _is_speed: bool) -> String:
	return "%d" % roundi(value)


# Bag tab -------------------------------------------------------------------------

func draw_bag_tab(font: Font) -> void:
	draw_bag_grid(font, true)
	draw_string(font, Vector2(56, 380), "Túi %d/%d" % [ninja.inventory.used_slots(), Inventory.SIZE], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Palette.MUTED)
	draw_multiline_string(font, Vector2(56, 404), "Vật phẩm cùng loại tự xếp chồng. Trang bị mặc ở tab Nhân vật hoặc nhấn Enter tại đây.", HORIZONTAL_ALIGNMENT_LEFT, 390, 13, -1, Palette.MUTED)
	draw_detail(font, detail_rect())


func bag_rect(index: int) -> Rect2:
	var compact := tab == Tab.CHARACTER
	var origin := Vector2(372, 86) if compact else Vector2(56, 86)
	var cell := 48.0 if compact else 61.0
	var gap := 6.0 if compact else 5.0
	var grid_cell := Vector2(index % BAG_COLUMNS, index / BAG_COLUMNS)
	return Rect2(origin + grid_cell * (cell + gap), Vector2(cell, cell))


func draw_bag_grid(font: Font, has_focus: bool) -> void:
	for index in range(Inventory.SIZE):
		draw_item_slot(font, bag_rect(index), ninja.inventory.item_at(index), ninja.inventory.count_at(index), has_focus and bag_focus == index, "")


func draw_item_slot(font: Font, rect: Rect2, item: ItemData, count: int, selected: bool, empty_label: String) -> void:
	draw_rect(rect, Palette.EMPTY if rect.has_point(get_local_mouse_position()) else Palette.PANEL_DEEP)
	if item != null:
		Palette.item_icon(self, item, rect.grow(-6))
		if count > 1:
			draw_string(font, rect.end - Vector2(rect.size.x, 5), str(count), HORIZONTAL_ALIGNMENT_RIGHT, rect.size.x - 5, 13, Palette.WHITE)
	elif empty_label != "":
		draw_string(font, rect.position + Vector2(0, rect.size.y / 2.0 + 5), empty_label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 12, Palette.EMPTY.lightened(0.3))
	var border := Palette.BORDER
	if item != null:
		border = Palette.rarity_color(item.rarity)
	draw_rect(rect, border, false, 2.0)
	if selected:
		# Thick bright frame plus corner ticks so focus does not rely on colour alone.
		draw_rect(rect.grow(2), Palette.ACCENT, false, 3.0)
		draw_rect(Rect2(rect.position - Vector2(5, 5), Vector2(8, 3)), Palette.ACCENT)
		draw_rect(Rect2(rect.position - Vector2(5, 5), Vector2(3, 8)), Palette.ACCENT)


func focused_item() -> ItemData:
	if tab == Tab.CHARACTER and focus == Focus.EQUIPMENT:
		return ninja.equipment.get_item(equip_focus)
	return ninja.inventory.item_at(bag_focus)


func draw_detail(font: Font, rect: Rect2) -> void:
	Palette.panel(self, rect, Palette.PANEL_DEEP)
	var item := focused_item()
	var x := rect.position.x + 14
	var width := rect.size.x - 28
	if item == null:
		draw_string(font, Vector2(x, rect.position.y + 30), "Ô trống", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Palette.WHITE)
		draw_multiline_string(font, Vector2(x, rect.position.y + 61), "Chọn vật phẩm hoặc trang bị để xem chỉ số.", HORIZONTAL_ALIGNMENT_LEFT, width, 14, -1, Palette.MUTED)
		return
	var title_color := Palette.rarity_color(item.rarity)
	draw_string(font, Vector2(x, rect.position.y + 30), item.display_name, HORIZONTAL_ALIGNMENT_LEFT, width, 19, title_color)
	var type_label := item.type_label()
	if item.slot == ItemData.Slot.WEAPON:
		type_label += " · " + ItemData.RARITY_NAMES[item.rarity]
	draw_string(font, Vector2(x, rect.position.y + 52), type_label, HORIZONTAL_ALIGNMENT_LEFT, width, 13, Palette.ACCENT)
	var y := rect.position.y + 80
	var worn: ItemData = null
	var is_worn := tab == Tab.CHARACTER and focus == Focus.EQUIPMENT
	if item.is_equipment() and not is_worn:
		worn = ninja.equipment.get_item(item.slot)
	for line in stat_lines(item, worn):
		draw_string(font, Vector2(x, y), line[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Palette.WHITE)
		if line[1] != "":
			draw_string(font, Vector2(x, y), line[1], HORIZONTAL_ALIGNMENT_RIGHT, width, 15, line[2])
		y += 24
	if worn != null:
		draw_string(font, Vector2(x, y), "So với %s đang mặc" % worn.display_name, HORIZONTAL_ALIGNMENT_LEFT, width, 12, Palette.MUTED)
		y += 22
	if not item.effect_description.is_empty():
		var effect_color := item.trail_color if item.trail_color.a > 0.0 else title_color
		draw_multiline_string(font, Vector2(x, y), item.effect_description, HORIZONTAL_ALIGNMENT_LEFT, width, 13, -1, effect_color)
		y += 24
	y += 8
	draw_multiline_string(font, Vector2(x, y), item.description, HORIZONTAL_ALIGNMENT_LEFT, width, 14, -1, Palette.MUTED)

	if item.is_equipment() or item.kind == ItemData.Kind.CONSUMABLE:
		var verb := "Tháo" if is_worn else ("Mặc" if item.is_equipment() else "Dùng")
		draw_action(font, item_action_rect(rect), verb)
	if not is_worn and item.kind != ItemData.Kind.QUEST:
		var drop_label := "Xác nhận" if pending_drop == bag_focus else "Vứt"
		draw_action(font, drop_action_rect(rect), drop_label, Palette.WARN)


func item_action_rect(detail: Rect2) -> Rect2:
	return Rect2(detail.position.x + 14, detail.end.y - 56, 88, 44)


func drop_action_rect(detail: Rect2) -> Rect2:
	return Rect2(detail.end.x - 96, detail.end.y - 56, 82, 44)



## Rows of [label, comparison, comparison colour] for the detail panel.
func stat_lines(item: ItemData, worn: ItemData) -> Array:
	var lines := []
	var fields := [
		["Sát thương", "attack", false],
		["Máu", "health", false],
		["Giáp", "armor", false],
		["Tốc độ", "speed_pct", true],
	]
	for field in fields:
		var value: float = item.get(field[1])
		var other: float = worn.get(field[1]) if worn != null else 0.0
		if is_zero_approx(value) and (worn == null or is_zero_approx(other)):
			continue
		var label := "%s +%s" % [field[0], fmt(value, field[2])]
		var compare := ""
		var color := Palette.WHITE
		if worn != null and not is_equal_approx(value, other):
			var diff := value - other
			compare = "%s%s" % ["+" if diff > 0.0 else "-", fmt(absf(diff), field[2])]
			color = Palette.GOOD if diff > 0.0 else Palette.WARN
		lines.append([label, compare, color])
	if item.heal > 0:
		lines.append(["Hồi %d máu" % item.heal, "", Palette.WHITE])
	if item.stack_max > 1:
		lines.append(["Xếp chồng tối đa %d" % item.stack_max, "", Palette.WHITE])
	return lines


func fmt(value: float, is_percent: bool) -> String:
	return "%d%%" % roundi(value * 100.0) if is_percent else "%d" % roundi(value)


# Skills tab ----------------------------------------------------------------------

func draw_skills(font: Font) -> void:
	var progression := ninja.progression
	var header := "Cấp %d    Kinh nghiệm %d/%d    Điểm kỹ năng: %d" % [progression.level, progression.xp, progression.xp_to_next(), progression.skill_points]
	draw_string(font, Vector2(50, 92), header, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Palette.XP)
	var double_jump := "Nhảy Đúp · Mở sau lần đầu qua suối"
	if ninja.has_skill(Ninja.DOUBLE_JUMP_ID):
		double_jump = "Nhảy Đúp · Bấm Nhảy lần nữa trên không"
	draw_string(font, Vector2(510, 92), double_jump, HORIZONTAL_ALIGNMENT_RIGHT, 400, 14, Palette.MUTED)
	for slot in range(SkillCaster.SLOT_COUNT):
		draw_skill_row(font, slot, skill_rect(slot))


func skill_rect(slot: int) -> Rect2:
	return Rect2(50, 106 + slot * 94, 860, 86)


func skill_action_rect(slot: int) -> Rect2:
	var rect := skill_rect(slot)
	return Rect2(rect.end.x - 203, rect.position.y + 22, 188, 44)


func draw_skill_row(font: Font, slot: int, rect: Rect2) -> void:
	var caster := ninja.caster
	var skill := caster.get_skill(slot)
	var selected := slot == skill_focus
	Palette.panel(self, rect, Palette.PANEL_DEEP)
	if selected:
		draw_rect(rect.grow(1), Palette.ACCENT, false, 3.0)
	if skill == null:
		return
	var level := caster.level_of(skill.id)
	var icon := Rect2(rect.position + Vector2(12, 15), Vector2(56, 56))
	draw_rect(icon, Color(skill.color if level > 0 else Palette.EMPTY, 0.25))
	draw_rect(icon, Palette.BORDER, false, 1.0)
	if level > 0:
		Palette.skill_icon(self, skill, icon.grow(-8), skill.color)
	else:
		Palette.icon(self, &"lock", icon.grow(-8), Palette.MUTED)

	var x := rect.position.x + 84
	draw_string(font, Vector2(x, rect.position.y + 26), skill.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Palette.WHITE)
	for pip in range(skill.max_level()):
		var filled := pip < level
		var pip_rect := Rect2(x + 110 + pip * 16, rect.position.y + 14, 12, 12)
		draw_rect(pip_rect, Palette.XP if filled else Palette.EMPTY)
	var level_text := "Cấp %d/%d" % [level, skill.max_level()] if level > 0 else "Chưa mở khóa"
	draw_string(font, Vector2(x + 200, rect.position.y + 26), level_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Palette.MUTED)

	var shown := maxi(level, 1)
	draw_string(font, Vector2(x, rect.position.y + 50), "Hiện tại: " + skill.summary(shown), HORIZONTAL_ALIGNMENT_LEFT, 520, 14, Palette.WHITE if level > 0 else Palette.MUTED)
	if level > 0 and level < skill.max_level():
		draw_string(font, Vector2(x, rect.position.y + 72), "Cấp sau: " + skill.summary(level + 1), HORIZONTAL_ALIGNMENT_LEFT, 520, 14, Palette.GOOD)
	elif level == 0:
		draw_string(font, Vector2(x, rect.position.y + 72), skill.description, HORIZONTAL_ALIGNMENT_LEFT, 520, 14, Palette.MUTED)

	var status := ""
	var status_color := Palette.MUTED
	match caster.can_upgrade(slot, ninja.progression):
		SkillCaster.Result.OK:
			draw_action(font, skill_action_rect(slot), "Nâng cấp (%d điểm)" % skill.at_level(level + 1).cost)
		SkillCaster.Result.MAX_LEVEL:
			status = "Đã tối đa"
		SkillCaster.Result.LOCKED:
			status = "Nhặt Mảnh Vỏ Cây để mở"
		SkillCaster.Result.LEVEL_TOO_LOW:
			status = "Cần cấp nhân vật %d" % skill.at_level(level + 1).required_level
			status_color = Palette.WARN
		SkillCaster.Result.NO_POINTS:
			status = "Cần %d điểm kỹ năng" % skill.at_level(level + 1).cost
			status_color = Palette.WARN
	draw_string(font, Vector2(rect.end.x - 250, rect.position.y + 50), status, HORIZONTAL_ALIGNMENT_RIGHT, 236, 14, status_color)


# Map tab -------------------------------------------------------------------------

func draw_map(font: Font) -> void:
	var area: AreaMap = world.area_map
	var view := area.view
	var frame := Rect2(50, 100, 860, 300)
	map_scale = minf(frame.size.x / view.size.x, frame.size.y / view.size.y)
	map_origin = frame.position + (frame.size - view.size * map_scale) / 2.0 - view.position * map_scale
	var bounds := Rect2(to_map(view.position), view.size * map_scale)

	draw_string(font, Vector2(50, 104), "%s · đã khám phá %d%%" % [area.title, roundi(area.explored_ratio() * 100.0)], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Palette.WHITE)
	draw_rect(bounds, Color("#24384d"))
	for piece in area.terrain:
		var shown := Rect2(to_map(piece.position), piece.size * map_scale).intersection(bounds)
		if shown.has_area():
			draw_rect(shown, Color("#5a9a79"))
			draw_rect(Rect2(shown.position, Vector2(shown.size.x, 2)), Color("#a3cca0"))
	# Fog over cells not visited yet.
	for row in range(area.rows):
		for column in range(area.columns):
			if area.is_discovered(column, row):
				continue
			var cell_rect := Rect2(to_map(Vector2(column, row) * area.cell), area.cell * map_scale).intersection(bounds)
			if cell_rect.has_area():
				draw_rect(cell_rect, Palette.PANEL_DEEP)
	draw_rect(bounds, Palette.BORDER, false, 1.0)

	for marker in world.map_markers():
		if not marker.always and not area.is_discovered_at(marker.pos):
			continue
		draw_marker(marker.kind, to_map(marker.pos))

	var player := to_map(ninja.position + Vector2(0, -10))
	var f := ninja.facing
	draw_colored_polygon(PackedVector2Array([player + Vector2(9 * f, 0), player + Vector2(-6 * f, -7), player + Vector2(-6 * f, 7)]), Palette.ACCENT)

	var legend := [
		["player", "Bạn"], ["gate", "Cổng rừng"], ["quest", "Mục tiêu nhiệm vụ"], ["sign", "Điểm hồi sinh"], ["item", "Vật phẩm rơi"],
	]
	var x := 60.0
	for entry in legend:
		draw_marker(entry[0], Vector2(x + 6, 432))
		draw_string(font, Vector2(x + 18, 437), entry[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Palette.MUTED)
		x += font.get_string_size(entry[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 52.0
	draw_string(font, Vector2(60, 466), "Vùng tối là nơi chưa đi qua. Mục tiêu nhiệm vụ luôn hiện kể cả khi chưa khám phá.", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Palette.MUTED)


func to_map(point: Vector2) -> Vector2:
	return map_origin + point * map_scale


func draw_marker(kind: String, at: Vector2) -> void:
	var rect := Rect2(at.x - 8, at.y - 13, 16, 13)
	match kind:
		"player":
			draw_colored_polygon(PackedVector2Array([at + Vector2(7, 0), at + Vector2(-5, -6), at + Vector2(-5, 6)]), Palette.ACCENT)
		"gate":
			Palette.icon(self, &"gate", rect, Palette.ACCENT)
		"quest":
			Palette.icon(self, &"quest", rect, Palette.XP)
		"sign":
			Palette.icon(self, &"lantern", rect, Palette.XP)
		"item":
			draw_circle(at + Vector2(0, -4), 3.5, Palette.WHITE)
