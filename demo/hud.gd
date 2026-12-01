extends Control
## Forest HUD with resource meters, action slots and contextual feedback.

signal restart_requested

const GameMenu := preload("res://demo/game_menu.gd")

const SLOT_KEYS := ["K", "U", "I", "O"]
const SLOT_ACTIONS := [&"skill_1", &"skill_2", &"skill_3", &"skill_4"]
const BAG := Rect2(816, 18, 51, 48)
const MAP := Rect2(888, 18, 51, 48)
const REPLAY := Rect2(385, 304, 190, 44)
const TOUCH_ACTIONS := [&"move_left", &"move_right", &"crouch", &"block", &"attack", &"jump"]
const TOUCH_LABELS := ["", "", "Ngồi", "Đỡ", "Đánh", "Nhảy"]

var ninja: Ninja
var objective := ""
var complete := false
var touch_mode := false
var toasts: Array[Dictionary] = []
var skill_buttons: Array[Button] = []
var touch_buttons: Array[TouchScreenButton] = []
var climb_button: TouchScreenButton
var bag_button: Button
var map_button: Button
var replay_button: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_mode = DisplayServer.is_touchscreen_available()


func bind(target: Ninja, menu: GameMenu) -> void:
	ninja = target
	bag_button = add_hotspot(BAG.grow(8) if touch_mode else BAG, "Mở túi đồ", func(): menu.open(GameMenu.Tab.BAG))
	map_button = add_hotspot(MAP.grow(8) if touch_mode else MAP, "Bản đồ (M)", func(): menu.open(GameMenu.Tab.MAP))
	replay_button = add_hotspot(REPLAY, "Chơi lại (R)", func(): restart_requested.emit())
	replay_button.hide()
	for slot in range(SkillCaster.SLOT_COUNT):
		var rect := skill_rect(slot)
		var skill := ninja.caster.get_skill(slot)
		if touch_mode:
			add_touch(rect, SLOT_ACTIONS[slot])
		else:
			skill_buttons.append(add_hotspot(rect, skill.display_name, try_skill.bind(slot)))
	if touch_mode:
		for slot in range(TOUCH_ACTIONS.size()):
			add_touch(touch_rect(slot), TOUCH_ACTIONS[slot])
		climb_button = add_touch(climb_rect(), &"menu_up")
		climb_button.hide()


func add_hotspot(rect: Rect2, label: String, callback: Callable) -> Button:
	var button := Button.new()
	button.position = rect.position
	button.size = rect.size
	button.accessibility_name = label
	button.tooltip_text = label
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.flat = true
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.pressed.connect(callback)
	button.mouse_entered.connect(queue_redraw)
	button.mouse_exited.connect(queue_redraw)
	add_child(button)
	return button


func add_touch(rect: Rect2, action: StringName) -> TouchScreenButton:
	var button := TouchScreenButton.new()
	button.position = rect.get_center()
	var hit_area := RectangleShape2D.new()
	hit_area.size = rect.size
	button.shape = hit_area
	button.action = action
	touch_buttons.append(button)
	add_child(button)
	return button


func try_skill(slot: int) -> void:
	if ninja.finished or get_tree().paused:
		return
	ninja.cast_slot(slot)


func _process(delta: float) -> void:
	for entry in toasts:
		entry.time -= delta
	toasts = toasts.filter(func(entry: Dictionary) -> bool: return entry.time > 0.0)


func toast(text: String) -> void:
	toasts.append({"text": text, "time": 2.8})
	if toasts.size() > 3:
		toasts.pop_front()


func refresh(new_objective: String, finished: bool) -> void:
	objective = new_objective
	if finished != complete:
		complete = finished
		bag_button.visible = not complete
		map_button.visible = not complete
		replay_button.visible = complete
		for button in skill_buttons:
			button.visible = not complete
		for button in touch_buttons:
			button.visible = not complete
	if climb_button != null:
		climb_button.visible = ninja.traversal.enabled and not complete
	queue_redraw()


func _draw() -> void:
	if ninja == null:
		return
	var font := ThemeDB.fallback_font
	draw_resources(font)
	draw_objective(font)
	draw_nav(font, BAG, bag_button, &"bag", "Túi")
	draw_nav(font, MAP, map_button, &"map", "Bản đồ")
	draw_skill_bar(font)
	draw_toasts(font)

	if complete:
		draw_rect(Rect2(0, 0, 960, 540), Color(0.05, 0.09, 0.10, 0.68))
		Palette.panel(self, Rect2(234, 188, 492, 184))
		Palette.icon(self, &"gate", Rect2(461, 199, 38, 34), Palette.XP)
		draw_string(font, Vector2(248, 259), "Đã vượt Rừng Bờ Suối!", HORIZONTAL_ALIGNMENT_CENTER, 464, 28, Palette.WHITE)
		draw_string(font, Vector2(248, 285), "Bạn đã mở Lướt Gió và tới cổng rừng.", HORIZONTAL_ALIGNMENT_CENTER, 464, 16, Palette.MUTED)
		draw_hud_button(font, REPLAY, replay_button, &"gate", "Chơi lại", "" if touch_mode else "R")


func widget(rect: Rect2, active := false) -> void:
	var fill := Color("#1b2b31")
	fill.a = 0.91 if active else 0.79
	var border := Color("#a0ac82") if active else Color("#728172")
	draw_rect(Rect2(rect.position + Vector2(1, 2), rect.size), Color(0.05, 0.09, 0.09, 0.42))
	draw_rect(rect, fill)
	draw_rect(rect, Color(border, 0.72), false, 1.0)


func draw_nav(font: Font, rect: Rect2, button: Button, icon: StringName, label: String) -> void:
	widget(rect, button.is_hovered() or button.button_pressed)
	Palette.icon(self, icon, Rect2(rect.position + Vector2(12, 5), Vector2(27, 25)), Palette.XP)
	draw_string(font, rect.position + Vector2(0, 40), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 11, Palette.WHITE)


func draw_objective(font: Font) -> void:
	var rect := objective_rect(font)
	widget(rect)
	Palette.icon(self, &"quest", Rect2(rect.position + Vector2(9, 6), Vector2(20, 20)), Palette.XP)
	draw_string(font, rect.position + Vector2(32, 20), objective, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Palette.WHITE)


func objective_rect(font: Font) -> Rect2:
	var width := ceilf(font.get_string_size(objective, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x) + 44.0
	return Rect2(Vector2((960.0 - width) * 0.5, 20).round(), Vector2(width, 30))


func draw_hud_button(font: Font, rect: Rect2, button: Button, icon: StringName, label: String, key: String) -> void:
	widget(rect, button.is_hovered())
	Palette.icon(self, icon, Rect2(rect.position + Vector2(12, 7), Vector2(26, 28)), Palette.XP)
	draw_string(font, rect.position + Vector2(48, 28), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Palette.WHITE)
	draw_string(font, rect.position + Vector2(0, 28), key, HORIZONTAL_ALIGNMENT_RIGHT, rect.size.x - 14, 12, Palette.MUTED)


func draw_resources(font: Font) -> void:
	widget(Rect2(21, 18, 174, 56))
	var health := ninja.health
	var caster := ninja.caster
	draw_meter(font, 35, &"health", float(health.current) / float(health.max_health), Palette.HEALTH, "%d/%d" % [health.current, health.max_health])
	draw_meter(font, 51, &"mana", caster.mana / caster.max_mana, Palette.MANA, "%d/%d" % [int(caster.mana), int(caster.max_mana)])
	var progression := ninja.progression
	draw_string(font, Vector2(32, 66), "Cấp %d" % progression.level, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Palette.XP)
	var xp_bar := Rect2(70, 61, 57, 3)
	draw_rect(xp_bar, Palette.EMPTY)
	draw_rect(Rect2(xp_bar.position, Vector2(xp_bar.size.x * progression.xp / progression.xp_to_next(), 3)), Palette.XP)
	if progression.skill_points > 0:
		draw_string(font, Vector2(130, 66), "+%d điểm" % progression.skill_points, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Palette.XP)


func draw_meter(font: Font, baseline: float, id: StringName, ratio: float, color: Color, value: String) -> void:
	Palette.icon(self, id, Rect2(28, baseline - 11, 18, 13), color)
	var bar := Rect2(49, baseline - 8, 78, 7)
	draw_rect(bar, Palette.PANEL_DEEP)
	var fill := Vector2(bar.size.x * clampf(ratio, 0.0, 1.0), bar.size.y)
	if fill.x > 0:
		draw_rect(Rect2(bar.position, fill), color.darkened(0.18))
		draw_rect(Rect2(bar.position, Vector2(fill.x, 2)), color)
	draw_string(font, Vector2(130, baseline), value, HORIZONTAL_ALIGNMENT_RIGHT, 54, 11, Palette.WHITE)


func draw_toasts(font: Font) -> void:
	for index in range(toasts.size()):
		var entry: Dictionary = toasts[index]
		var alpha := clampf(entry.time / 0.4, 0.0, 1.0)
		var rect := Rect2(280, 57 + index * 26, 400, 23)
		draw_rect(rect, Color(Palette.PANEL_DEEP, 0.96 * alpha))
		draw_rect(Rect2(rect.position, Vector2(3, rect.size.y)), Color(Palette.XP, alpha))
		draw_string(font, rect.position + Vector2(0, 18), entry.text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 14, Color(Palette.WHITE, alpha))


func skill_rect(slot: int) -> Rect2:
	if touch_mode:
		return Rect2(326 + slot * 77, 459, 70, 64)
	return Rect2(369 + slot * 56, 477, 53, 47)


func touch_rect(slot: int) -> Rect2:
	var x := 21 + slot * 67 if slot < 3 else 740 + (slot - 3) * 67
	return Rect2(x, 459, 64, 64)


func climb_rect() -> Rect2:
	return Rect2(222, 459, 64, 64)


func draw_skill_bar(font: Font) -> void:
	for slot in range(SkillCaster.SLOT_COUNT):
		draw_slot(font, skill_rect(slot), slot)
	if touch_mode:
		for slot in range(TOUCH_ACTIONS.size()):
			var rect := touch_rect(slot)
			var active := Input.is_action_pressed(TOUCH_ACTIONS[slot])
			widget(rect, active)
			if slot < 2:
				Palette.icon(self, &"left" if slot == 0 else &"right", rect.grow(-14), Palette.WHITE)
			else:
				var label: String = TOUCH_LABELS[slot]
				if slot == 2 and ninja.traversal.mode != Ninja.RiverTraversal.Mode.DRY:
					label = "Lặn"
				draw_string(font, rect.position + Vector2(0, 38), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 16, Palette.WHITE)
		if climb_button != null and climb_button.visible:
			var rect := climb_rect()
			widget(rect, Input.is_action_pressed("menu_up"))
			draw_string(font, rect.position + Vector2(0, 38), "Lên", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 16, Palette.WHITE)
	elif ninja.position.x < 161.0 and not ninja.finished:
		var hint := Rect2(21, 503, 277, 21)
		widget(hint)
		draw_string(font, hint.position + Vector2(8, 14), "A/D  Đi    Space  Nhảy    J  Chém    L  Đỡ", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Palette.MUTED)


func draw_slot(font: Font, rect: Rect2, slot: int) -> void:
	var caster := ninja.caster
	var skill := caster.get_skill(slot)
	var result := caster.check(slot)
	var locked := result == SkillCaster.Result.LOCKED
	var hovered := not touch_mode and skill_buttons[slot].is_hovered()
	widget(rect, hovered)
	var icon_rect := Rect2(rect.get_center() - Vector2(16, 24 if touch_mode else 9), Vector2(32, 32))
	if locked:
		Palette.icon(self, &"lock", icon_rect, Palette.MUTED)
	else:
		Palette.skill_icon(self, skill, icon_rect, skill.color)
		var ratio := caster.cooldown_ratio(slot)
		if ratio > 0.0:
			draw_rect(Rect2(rect.position + Vector2(2, 2), Vector2(rect.size.x - 4, (rect.size.y - 4) * ratio)), Color(0.06, 0.10, 0.11, 0.8))
			draw_string(font, rect.position + Vector2(0, 29), "%.1f" % caster.cooldowns[slot], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 17, Palette.WHITE)
	if not touch_mode:
		draw_string(font, rect.position + Vector2(7, 16), SLOT_KEYS[slot], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Palette.WHITE)
	if not locked:
		var tint := Palette.WARN if result == SkillCaster.Result.NO_MANA else Palette.MANA
		draw_string(font, rect.position + Vector2(0, 16), "%d" % int(caster.current(slot).mana_cost), HORIZONTAL_ALIGNMENT_RIGHT, rect.size.x - 6, 11, tint)
	if touch_mode:
		draw_string(font, rect.position + Vector2(0, 55), skill.display_name, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 11, Palette.MUTED if locked else Palette.WHITE)
	if caster.fail_flash[slot] > 0.0:
		draw_rect(rect, Palette.WARN, false, 2.0)
	elif result == SkillCaster.Result.OK:
		draw_rect(Rect2(rect.position + Vector2(2, 2), Vector2(rect.size.x - 4, 2)), Palette.ACCENT)
