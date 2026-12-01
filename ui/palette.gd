class_name Palette
extends RefCounted
## Shared UI colours and drawing helpers for the HUD and menus.

const Icons := preload("res://ui/icons.gd")

const PANEL := Color("#202d34")
const PANEL_DEEP := Color("#162228")
const BORDER := Color("#566c66")
const WHITE := Color("#fff1d9")
const MUTED := Color("#bdcdc2")
const ACCENT := Color("#9bdfbd")
const HEALTH := Color("#ed947c")
const MANA := Color("#8acbdf")
const XP := Color("#efbe7c")
const EMPTY := Color("#3c5259")
const WARN := Color("#ffaa94")
const GOOD := Color("#a9deb0")
const POISON := Color("#d6abf1")
const RARE := Color("#a7c7ef")
const INK := Color("#19272d")


static func rarity_color(rarity: ItemData.Rarity) -> Color:
	match rarity:
		ItemData.Rarity.GOOD: return GOOD
		ItemData.Rarity.RARE: return RARE
		ItemData.Rarity.LEGENDARY: return XP
		_: return MUTED


static func panel(canvas: CanvasItem, rect: Rect2, fill := PANEL) -> void:
	canvas.draw_rect(Rect2(rect.position + Vector2(3, 4), rect.size), Color(0.04, 0.08, 0.09, 0.30))
	canvas.draw_rect(rect, fill)
	canvas.draw_rect(rect, BORDER, false, 1.0)
	canvas.draw_rect(Rect2(rect.position + Vector2(1, 1), Vector2(rect.size.x - 2, 2)), BORDER)


static func item_icon(canvas: CanvasItem, item: ItemData, rect: Rect2) -> void:
	Icons.item(canvas, item, rect)


static func icon(canvas: CanvasItem, id: StringName, rect: Rect2, color := WHITE) -> void:
	Icons.draw(canvas, id, rect, color)


static func skill_icon(canvas: CanvasItem, data: SkillData, rect: Rect2, color: Color) -> void:
	Icons.skill(canvas, data, rect, color)
