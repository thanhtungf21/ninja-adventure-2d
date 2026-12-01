extends Control

const PANEL := Color("#142032")
const BORDER := Color("#3b716e")
const WHITE := Color("#f7f3e8")
const MUTED := Color("#b2c7ce")
const ACCENT := Color("#89e8ca")

var health := 3
var objective := ""
var dash_status := ""
var complete := false


func refresh(new_health: int, new_objective: String, new_dash: String, finished: bool) -> void:
	if health != new_health or objective != new_objective or dash_status != new_dash or complete != finished:
		health = new_health
		objective = new_objective
		dash_status = new_dash
		complete = finished
		queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	panel(Rect2(22, 20, 916, 70))
	draw_string(font, Vector2(42, 45), "RỪNG BỜ SUỐI", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ACCENT)
	draw_string(font, Vector2(42, 71), objective, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, WHITE)

	draw_string(font, Vector2(751, 45), "MÁU", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, MUTED)
	for index in range(3):
		var color := Color("#f78b92") if index < health else Color("#3d4c63")
		draw_rect(Rect2(793 + 19 * index, 33, 13, 13), color)
	draw_string(font, Vector2(751, 70), dash_status, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ACCENT)

	panel(Rect2(22, 478, 916, 41))
	draw_string(font, Vector2(42, 505), "A / D  Di chuyển     Space  Nhảy     J  Đánh     K  Lướt Gió     R  Chơi lại", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, WHITE)

	if complete:
		draw_rect(Rect2(0, 0, 960, 540), Color(0.03, 0.08, 0.13, 0.60))
		panel(Rect2(233, 193, 494, 150))
		draw_string(font, Vector2(255, 242), "Đã vượt Rừng Bờ Suối!", HORIZONTAL_ALIGNMENT_CENTER, 450, 29, WHITE)
		draw_string(font, Vector2(255, 279), "Bạn đã mở Lướt Gió và đến được cổng rừng.", HORIZONTAL_ALIGNMENT_CENTER, 450, 17, ACCENT)
		draw_string(font, Vector2(255, 311), "Nhấn R để chơi lại", HORIZONTAL_ALIGNMENT_CENTER, 450, 16, MUTED)


func panel(rect: Rect2) -> void:
	draw_rect(rect, PANEL)
	draw_rect(rect, BORDER, false, 1.0)
