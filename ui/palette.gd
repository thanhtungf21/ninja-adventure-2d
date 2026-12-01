class_name Palette
extends RefCounted
## Shared UI colours and drawing helpers for the HUD and menus.

const PANEL := Color("#142032")
const PANEL_DEEP := Color("#0d1726")
const BORDER := Color("#3b716e")
const WHITE := Color("#f7f3e8")
const MUTED := Color("#b2c7ce")
const ACCENT := Color("#89e8ca")
const HEALTH := Color("#f78b92")
const MANA := Color("#6fa8ff")
const XP := Color("#ffd79b")
const EMPTY := Color("#3d4c63")
const WARN := Color("#ff8a7a")
const GOOD := Color("#8fe39a")
const RARE := Color("#9fc4ff")
const INK := Color("#142738")


static func panel(canvas: CanvasItem, rect: Rect2, fill := PANEL) -> void:
	canvas.draw_rect(rect, fill)
	canvas.draw_rect(rect, BORDER, false, 1.0)


## Placeholder item icon drawn from shapes, sized to `rect`.
static func item_icon(canvas: CanvasItem, item: ItemData, rect: Rect2) -> void:
	var c := rect.get_center()
	var s := rect.size.x / 48.0
	var col := item.color
	match item.slot:
		ItemData.Slot.WEAPON:
			canvas.draw_line(c + Vector2(-12, 12) * s, c + Vector2(12, -12) * s, col, 5.0 * s)
			canvas.draw_line(c + Vector2(-14, 6) * s, c + Vector2(-6, 14) * s, INK.lightened(0.4), 4.0 * s)
		ItemData.Slot.HAT:
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(-16, 6) * s, c + Vector2(0, -12) * s, c + Vector2(16, 6) * s]), col)
			canvas.draw_rect(Rect2(c + Vector2(-18, 5) * s, Vector2(36, 5) * s), col.darkened(0.25))
		ItemData.Slot.ARMOR:
			canvas.draw_rect(Rect2(c + Vector2(-11, -12) * s, Vector2(22, 24) * s), col)
			canvas.draw_rect(Rect2(c + Vector2(-17, -12) * s, Vector2(6, 12) * s), col.darkened(0.2))
			canvas.draw_rect(Rect2(c + Vector2(11, -12) * s, Vector2(6, 12) * s), col.darkened(0.2))
		ItemData.Slot.BOOTS:
			canvas.draw_rect(Rect2(c + Vector2(-10, -12) * s, Vector2(9, 20) * s), col)
			canvas.draw_rect(Rect2(c + Vector2(-10, 4) * s, Vector2(20, 7) * s), col.darkened(0.2))
		_:
			if item.kind == ItemData.Kind.CONSUMABLE:
				canvas.draw_circle(c + Vector2(0, 4) * s, 10.0 * s, col)
				canvas.draw_rect(Rect2(c + Vector2(-4, -14) * s, Vector2(8, 9) * s), MUTED)
			else:
				canvas.draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -13) * s, c + Vector2(9, 0) * s, c + Vector2(0, 12) * s, c + Vector2(-9, 0) * s
				]), col)
