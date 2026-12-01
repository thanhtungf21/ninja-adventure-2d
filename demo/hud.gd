extends Control
## In-game HUD: objective, health, mana, level, the four skill slots and short toasts.

const PANEL := Palette.PANEL
const BORDER := Palette.BORDER
const WHITE := Palette.WHITE
const MUTED := Palette.MUTED
const ACCENT := Palette.ACCENT
const HEALTH := Palette.HEALTH
const MANA := Palette.MANA
const EMPTY := Palette.EMPTY
const WARN := Palette.WARN
const SLOT_BG := Palette.PANEL_DEEP
const TOAST_TIME := 2.4

const SLOT_SIZE := 46.0
const SLOT_GAP := 24.0
const SLOT_KEYS := ["K", "U", "I", "O"]

var ninja: Ninja
var objective := ""
var complete := false
var toasts: Array[Dictionary] = []


func _process(delta: float) -> void:
	for toast_entry in toasts:
		toast_entry.time -= delta
	toasts = toasts.filter(func(entry: Dictionary) -> bool: return entry.time > 0.0)


## Shows a short message under the top panel. The newest three stay visible.
func toast(text: String) -> void:
	toasts.append({"text": text, "time": TOAST_TIME})
	if toasts.size() > 3:
		toasts.pop_front()


func bind(target: Ninja) -> void:
	ninja = target


func refresh(new_objective: String, finished: bool) -> void:
	objective = new_objective
	complete = finished
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	panel(Rect2(22, 20, 916, 70))
	draw_string(font, Vector2(42, 45), "RỪNG BỜ SUỐI", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ACCENT)
	draw_string(font, Vector2(42, 71), objective, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, WHITE)
	if ninja != null:
		draw_resources(font)
		draw_skill_bar(font)
	else:
		panel(Rect2(22, 452, 916, 70))
	draw_toasts(font)

	if complete:
		draw_rect(Rect2(0, 0, 960, 540), Color(0.03, 0.08, 0.13, 0.60))
		panel(Rect2(233, 193, 494, 150))
		draw_string(font, Vector2(255, 242), "Đã vượt Rừng Bờ Suối!", HORIZONTAL_ALIGNMENT_CENTER, 450, 29, WHITE)
		draw_string(font, Vector2(255, 279), "Bạn đã mở Lướt Gió và đến được cổng rừng.", HORIZONTAL_ALIGNMENT_CENTER, 450, 17, ACCENT)
		draw_string(font, Vector2(255, 311), "Nhấn R để chơi lại từ đầu", HORIZONTAL_ALIGNMENT_CENTER, 450, 16, MUTED)


func draw_resources(font: Font) -> void:
	var health := ninja.health
	draw_meter(font, 40, "MÁU", float(health.current) / float(health.max_health), HEALTH, "%d/%d" % [health.current, health.max_health])
	var caster := ninja.caster
	draw_meter(font, 60, "MANA", caster.mana / caster.max_mana, MANA, "%d" % int(caster.mana))
	var progression := ninja.progression
	draw_string(font, Vector2(716, 82), "CẤP %d" % progression.level, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Palette.XP)
	var xp_bar := Rect2(770, 76, 110, 4)
	draw_rect(xp_bar, EMPTY)
	draw_rect(Rect2(xp_bar.position, Vector2(xp_bar.size.x * progression.xp / progression.xp_to_next(), 4)), Palette.XP)
	if progression.skill_points > 0:
		draw_string(font, Vector2(888, 82), "+%d điểm" % progression.skill_points, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Palette.XP)


func draw_meter(font: Font, baseline: float, label: String, ratio: float, color: Color, value: String) -> void:
	draw_string(font, Vector2(716, baseline), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, MUTED)
	var bar := Rect2(770, baseline - 10, 110, 10)
	draw_rect(bar, EMPTY)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(ratio, 0.0, 1.0), bar.size.y)), color)
	draw_string(font, Vector2(888, baseline), value, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, WHITE)


func draw_toasts(font: Font) -> void:
	for index in range(toasts.size()):
		var entry: Dictionary = toasts[index]
		var alpha := clampf(entry.time / 0.4, 0.0, 1.0)
		var rect := Rect2(280, 100 + index * 30, 400, 26)
		draw_rect(rect, Color(PANEL, 0.9 * alpha))
		draw_rect(rect, Color(BORDER, alpha), false, 1.0)
		draw_string(font, rect.position + Vector2(0, 18), entry.text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 14, Color(WHITE, alpha))


func draw_skill_bar(font: Font) -> void:
	panel(Rect2(22, 452, 916, 70))
	draw_string(font, Vector2(42, 480), "A/D  Di chuyển    Space  Nhảy    S  Ngồi    J  Đánh", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, WHITE)
	draw_string(font, Vector2(42, 506), "L  Đỡ / phản đòn    Tab  Túi đồ    M  Bản đồ    R  Về điểm lưu", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, WHITE)
	if ninja.blocking:
		draw_string(font, Vector2(540, 493), "ĐANG ĐỠ", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ACCENT)

	var caster := ninja.caster
	var left := 938.0 - 20.0 - SkillCaster.SLOT_COUNT * SLOT_SIZE - (SkillCaster.SLOT_COUNT - 1) * SLOT_GAP
	for slot in range(SkillCaster.SLOT_COUNT):
		var rect := Rect2(left + slot * (SLOT_SIZE + SLOT_GAP), 458, SLOT_SIZE, SLOT_SIZE)
		draw_slot(font, rect, slot, caster)


func draw_slot(font: Font, rect: Rect2, slot: int, caster: SkillCaster) -> void:
	var skill := caster.get_skill(slot)
	draw_rect(rect, SLOT_BG)
	if skill == null:
		draw_rect(rect, EMPTY, false, 1.0)
		return

	var result := caster.check(slot)
	var locked := result == SkillCaster.Result.LOCKED
	var tint := skill.color if not locked else EMPTY
	draw_rect(rect.grow(-4), Color(tint, 0.22))
	var ratio := caster.cooldown_ratio(slot)
	# Centre shows one thing only: lock, remaining seconds, or the skill mark.
	if locked:
		draw_rect(rect, Color(0, 0, 0, 0.45))
		draw_string(font, Vector2(rect.position.x, rect.position.y + 32), "KHÓA", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 12, MUTED)
	elif ratio > 0.0:
		# Shade drains from the top as the cooldown runs out.
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, rect.size.y * ratio)), Color(0, 0, 0, 0.62))
		draw_string(font, Vector2(rect.position.x, rect.position.y + 31), "%.1f" % caster.cooldowns[slot], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 16, WHITE)
	else:
		draw_string(font, Vector2(rect.position.x, rect.position.y + 31), skill.short_name, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 18, tint)

	var no_mana := result == SkillCaster.Result.NO_MANA
	draw_string(font, rect.position + Vector2(4, 13), SLOT_KEYS[slot], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, WHITE)
	draw_string(font, rect.position + Vector2(0, rect.size.y - 4), "%d" % int(caster.current(slot).mana_cost), HORIZONTAL_ALIGNMENT_RIGHT, rect.size.x - 4, 12, WARN if no_mana else MANA)
	draw_string(font, Vector2(rect.position.x - SLOT_GAP / 2.0 + 1.0, rect.end.y + 13), skill.display_name, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x + SLOT_GAP - 2.0, 12, MUTED if locked else WHITE)

	var border := BORDER
	if caster.fail_flash[slot] > 0.0:
		border = WARN
	elif result == SkillCaster.Result.OK:
		border = ACCENT
	draw_rect(rect, border, false, 2.0 if border != BORDER else 1.0)


func panel(rect: Rect2) -> void:
	draw_rect(rect, PANEL)
	draw_rect(rect, BORDER, false, 1.0)
