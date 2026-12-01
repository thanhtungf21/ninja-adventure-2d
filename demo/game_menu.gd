extends Control
## Pause menu with four tabs: character (equipment + bag), bag, skills and map.
## Keyboard only: arrows/WASD move, Enter/J confirm, X drop, Q/E switch tab, Tab/Esc close.

enum Tab { CHARACTER, BAG, SKILLS, MAP }
enum Focus { EQUIPMENT, BAG }

const TAB_NAMES := ["Nhân vật", "Túi đồ", "Kỹ năng", "Bản đồ"]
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
var tab := Tab.CHARACTER
var focus := Focus.BAG
var equip_focus: int = ItemData.Slot.WEAPON
var bag_focus := 0
var skill_focus := 0
var message := ""
var message_time := 0.0
## Bag index waiting for a second X press to confirm dropping equipment.
var pending_drop := -1
var map_origin := Vector2.ZERO
var map_scale := 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	size = Vector2(960, 540)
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
	queue_redraw()


func switch_tab(step: int) -> void:
	tab = posmod(tab + step, TAB_NAMES.size()) as Tab
	pending_drop = -1
	if tab == Tab.BAG:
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
			var item := ninja.equipment.get_item(equip_focus)
			if item == null:
				say("Ô %s đang trống" % ItemData.SLOT_NAMES[equip_focus])
			elif ninja.equipment.unequip(equip_focus, ninja.inventory):
				say("Đã tháo %s" % item.display_name)
			else:
				say("Túi đầy, không tháo được")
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
		pending_drop = -1
		var result := ninja.use_item(bag_focus)
		say(result if result != "" else "Ô trống")
	elif Input.is_action_just_pressed("drop_item"):
		drop_focused()


func drop_focused() -> void:
	var item := ninja.inventory.item_at(bag_focus)
	if item == null:
		return
	if item.kind == ItemData.Kind.QUEST:
		say("Không thể vứt vật phẩm nhiệm vụ")
		return
	if item.is_equipment() and pending_drop != bag_focus:
		pending_drop = bag_focus
		say("Nhấn X lần nữa để vứt %s" % item.display_name)
		return
	pending_drop = -1
	ninja.inventory.remove_at(bag_focus, ninja.inventory.count_at(bag_focus))
	say("Đã vứt %s" % item.display_name)


func handle_skills() -> void:
	var step := direction_pressed()
	if step.y != 0:
		skill_focus = clampi(skill_focus + step.y, 0, SkillCaster.SLOT_COUNT - 1)
	elif confirm_pressed():
		var skill := ninja.caster.get_skill(skill_focus)
		var result := ninja.caster.upgrade(skill_focus, ninja.progression)
		if result == SkillCaster.Result.OK:
			say("%s lên cấp %d" % [skill.display_name, ninja.caster.level_of(skill.id)])
		else:
			say(RESULT_TEXT.get(result, "Không nâng được"))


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
	draw_footer(font)


func draw_tabs(font: Font) -> void:
	var x := 50.0
	for index in range(TAB_NAMES.size()):
		var active := index == tab
		var width := font.get_string_size(TAB_NAMES[index], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 28.0
		var rect := Rect2(x, 32, width, 32)
		if active:
			draw_rect(rect, Palette.PANEL_DEEP)
			draw_rect(Rect2(rect.position.x, rect.end.y - 3, rect.size.x, 3), Palette.ACCENT)
		draw_string(font, rect.position + Vector2(14, 22), TAB_NAMES[index], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Palette.WHITE if active else Palette.MUTED)
		x += width + 6.0
	draw_string(font, Vector2(560, 54), "Q ◀  ▶ E  đổi tab     Tab / Esc  đóng", HORIZONTAL_ALIGNMENT_RIGHT, 350, 13, Palette.MUTED)
	draw_line(Vector2(42, 66), Vector2(918, 66), Palette.BORDER, 1.0)


func draw_footer(font: Font) -> void:
	var hint := ""
	match tab:
		Tab.CHARACTER, Tab.BAG:
			hint = "Mũi tên / WASD  chọn     Enter / J  mặc · dùng · tháo     X  vứt"
		Tab.SKILLS:
			hint = "↑ ↓  chọn kỹ năng     Enter / J  nâng cấp"
		Tab.MAP:
			hint = "M / Tab  đóng bản đồ"
	draw_line(Vector2(42, 488), Vector2(918, 488), Palette.BORDER, 1.0)
	draw_string(font, Vector2(50, 509), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Palette.MUTED)
	if message_time > 0.0:
		draw_string(font, Vector2(560, 509), message, HORIZONTAL_ALIGNMENT_RIGHT, 350, 14, Palette.ACCENT)


# Character tab -------------------------------------------------------------------

func draw_character(font: Font) -> void:
	var doll_origin := Vector2(58, 86)
	var cell := 60.0
	# Simple figure behind the slots.
	var body := doll_origin + Vector2(cell * 1.5, cell * 1.55)
	draw_circle(body + Vector2(0, -26), 16, Palette.INK.lightened(0.15))
	draw_rect(Rect2(body + Vector2(-16, -10), Vector2(32, 40)), Palette.INK.lightened(0.15))
	for slot in DOLL:
		var at: Vector2i = DOLL[slot]
		var rect := Rect2(doll_origin + Vector2(at.x * cell * 1.15, at.y * cell * 1.1), Vector2(cell - 6, cell - 6))
		var item := ninja.equipment.get_item(slot)
		draw_item_slot(font, rect, item, 1, focus == Focus.EQUIPMENT and equip_focus == slot, ItemData.SLOT_NAMES[slot])

	draw_stats(font, Rect2(50, 300, 300, 180))
	draw_bag_grid(font, Vector2(372, 86), 48.0, 6.0, focus == Focus.BAG)
	draw_string(font, Vector2(372, 322), "Túi %d/%d" % [ninja.inventory.used_slots(), Inventory.SIZE], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Palette.MUTED)
	draw_detail(font, Rect2(706, 80, 212, 400))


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
			var label := "→ %s %s" % [stat_text(next, row[2]), "▲" if up else "▼"]
			draw_string(font, Vector2(rect.position.x + 190, y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Palette.GOOD if up else Palette.WARN)
	if ninja.stats.speed_bonus >= CharacterStats.SPEED_CAP:
		draw_string(font, rect.position + Vector2(14, rect.size.y - 10), "Tốc độ đã đạt giới hạn +15%", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Palette.MUTED)


func stat_text(value: float, _is_speed: bool) -> String:
	return "%d" % roundi(value)


# Bag tab -------------------------------------------------------------------------

func draw_bag_tab(font: Font) -> void:
	draw_bag_grid(font, Vector2(56, 86), 58.0, 8.0, true)
	draw_string(font, Vector2(56, 380), "Túi %d/%d" % [ninja.inventory.used_slots(), Inventory.SIZE], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Palette.MUTED)
	draw_multiline_string(font, Vector2(56, 404), "Vật phẩm cùng loại tự xếp chồng. Trang bị mặc ở tab Nhân vật hoặc nhấn Enter tại đây.", HORIZONTAL_ALIGNMENT_LEFT, 390, 13, -1, Palette.MUTED)
	draw_detail(font, Rect2(470, 80, 448, 400))


func draw_bag_grid(font: Font, origin: Vector2, cell: float, gap: float, has_focus: bool) -> void:
	for index in range(Inventory.SIZE):
		var column := index % BAG_COLUMNS
		var row := index / BAG_COLUMNS
		var rect := Rect2(origin + Vector2(column * (cell + gap), row * (cell + gap)), Vector2(cell, cell))
		draw_item_slot(font, rect, ninja.inventory.item_at(index), ninja.inventory.count_at(index), has_focus and bag_focus == index, "")


func draw_item_slot(font: Font, rect: Rect2, item: ItemData, count: int, selected: bool, empty_label: String) -> void:
	draw_rect(rect, Palette.PANEL_DEEP)
	if item != null:
		Palette.item_icon(self, item, rect.grow(-6))
		if count > 1:
			draw_string(font, rect.end - Vector2(rect.size.x, 5), str(count), HORIZONTAL_ALIGNMENT_RIGHT, rect.size.x - 5, 13, Palette.WHITE)
	elif empty_label != "":
		draw_string(font, rect.position + Vector2(0, rect.size.y / 2.0 + 5), empty_label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 12, Palette.EMPTY.lightened(0.3))
	var border := Palette.BORDER
	if item != null and item.rarity == ItemData.Rarity.RARE:
		border = Palette.RARE
	draw_rect(rect, border, false, 1.0)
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
		draw_string(font, Vector2(x, rect.position.y + 30), "Ô trống", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Palette.MUTED)
		return
	var title_color := Palette.RARE if item.rarity == ItemData.Rarity.RARE else Palette.WHITE
	draw_string(font, Vector2(x, rect.position.y + 30), item.display_name, HORIZONTAL_ALIGNMENT_LEFT, width, 19, title_color)
	draw_string(font, Vector2(x, rect.position.y + 52), item.type_label(), HORIZONTAL_ALIGNMENT_LEFT, width, 13, Palette.ACCENT)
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
	y += 8
	draw_multiline_string(font, Vector2(x, y), item.description, HORIZONTAL_ALIGNMENT_LEFT, width, 14, -1, Palette.MUTED)

	var actions := ""
	if is_worn:
		actions = "Enter  Tháo ra"
	elif item.is_equipment():
		actions = "Enter  Mặc     X  Vứt"
	elif item.kind == ItemData.Kind.CONSUMABLE:
		actions = "Enter  Dùng     X  Vứt"
	elif item.kind != ItemData.Kind.QUEST:
		actions = "X  Vứt"
	draw_string(font, Vector2(x, rect.end.y - 16), actions, HORIZONTAL_ALIGNMENT_LEFT, width, 14, Palette.ACCENT)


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
			compare = "%s%s %s" % ["+" if diff > 0.0 else "−", fmt(absf(diff), field[2]), "▲" if diff > 0.0 else "▼"]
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
	for slot in range(SkillCaster.SLOT_COUNT):
		draw_skill_row(font, slot, Rect2(50, 106 + slot * 94, 860, 86))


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
	draw_string(font, icon.position + Vector2(0, 36), skill.short_name, HORIZONTAL_ALIGNMENT_CENTER, icon.size.x, 20, skill.color if level > 0 else Palette.MUTED)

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
			status = "Enter  Nâng cấp (%d điểm)" % skill.at_level(level + 1).cost
			status_color = Palette.ACCENT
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

	draw_string(font, Vector2(50, 88), "%s · đã khám phá %d%%" % [area.title, roundi(area.explored_ratio() * 100.0)], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Palette.WHITE)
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
	match kind:
		"player":
			draw_colored_polygon(PackedVector2Array([at + Vector2(7, 0), at + Vector2(-5, -6), at + Vector2(-5, 6)]), Palette.ACCENT)
		"gate":
			draw_rect(Rect2(at + Vector2(-6, -14), Vector2(12, 14)), Palette.ACCENT, false, 2.0)
		"quest":
			draw_colored_polygon(PackedVector2Array([at + Vector2(0, -16), at + Vector2(6, -8), at + Vector2(0, 0), at + Vector2(-6, -8)]), Palette.XP)
		"sign":
			draw_rect(Rect2(at + Vector2(-1, -12), Vector2(2, 12)), Palette.MUTED)
			draw_rect(Rect2(at + Vector2(-5, -12), Vector2(10, 5)), Palette.MUTED)
		"item":
			draw_circle(at + Vector2(0, -4), 3.5, Palette.WHITE)
