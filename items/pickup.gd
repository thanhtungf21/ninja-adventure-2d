class_name Pickup
extends Node2D
## Item lying in the world. The level collects it when the player walks over it.

var item: ItemData
var count := 1
var elapsed := 0.0
## Seconds before "bag full" may be shown again for this pickup.
var full_notice := 0.0


func _init(what: ItemData, amount := 1) -> void:
	item = what
	count = amount


func _process(delta: float) -> void:
	elapsed += delta
	full_notice = maxf(0.0, full_notice - delta)
	queue_redraw()


func _draw() -> void:
	var lift := sin(elapsed * 5.0) * 4.0
	if item.slot == ItemData.Slot.WEAPON and item.rarity >= ItemData.Rarity.GOOD:
		var tint := Palette.rarity_color(item.rarity)
		draw_circle(Vector2(0, lift), 20, Color(tint, 0.10))
		draw_circle(Vector2(0, lift), 15, Color(tint, 0.30))
	else:
		draw_circle(Vector2(0, lift), 15, Color(item.color, 0.18))
	Palette.item_icon(self, item, Rect2(Vector2(-12, -12 + lift), Vector2(24, 24)))
	if count > 1:
		draw_string(ThemeDB.fallback_font, Vector2(6, 14 + lift), str(count), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Palette.WHITE)
