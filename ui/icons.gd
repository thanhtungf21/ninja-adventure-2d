extends RefCounted
## Compact glyphs shared by the HUD, menu, map and pickups.

const ActorArt := preload("res://art/actor_art.gd")
const WeaponArt := preload("res://art/weapon_art.gd")

const PIXELS := {
	&"settings": [
		"..#.....#...",
		"..#.....#...",
		"############",
		"..#.....#...",
		"............",
		".....#...#..",
		"############",
		".....#...#..",
	],
	&"status_star": [
		"...#...",
		"...#...",
		"..###..",
		"#######",
		"..###..",
		"...#...",
		"...#...",
	],
	&"status_bleed": [
		"..#..",
		".###.",
		".###.",
		"#####",
		".###.",
	],
	&"status_poison": [
		".###.",
		"##..#",
		"#...#",
		"#...#",
		".###.",
	],
	&"status_vines": [
		".##.....##..",
		"...##.##....",
		"##..###..###",
		"..###..###..",
		"###.......##",
	],
	&"left": [
		".....##.....",
		"....###.....",
		"...#######..",
		"..########..",
		"...#######..",
		"....###.....",
		".....##.....",
	],
	&"right": [
		".....##.....",
		".....###....",
		"..#######...",
		"..########..",
		"..#######...",
		".....###....",
		".....##.....",
	],
	&"dash": [
		".........#..",
		"....####..#.",
		"..##....#..#",
		".......##..#",
		".#######..#.",
		"#.......##..",
		"......##....",
		"..####......",
	],
	&"slash": [
		".....###....",
		"...##...##..",
		"..#......#..",
		".#.....###..",
		".#...###..#.",
		"..####...#..",
		"........#...",
		".....###....",
	],
	&"shuriken": [
		"......#.....",
		".....##.....",
		".....##...#.",
		"##..#######.",
		"..####.##...",
		".###.###....",
		"#...###.....",
		".....##.....",
		".....#......",
	],
	&"heal": [
		"....##......",
		"....##......",
		"..######..#.",
		"..######.###",
		"....##....#.",
		"....##......",
		"............",
		"..#.........",
	],
	&"person": [
		"....####....",
		"...######...",
		"...######...",
		"....####....",
		"...######...",
		"..########..",
		".##########.",
	],
	&"bag": [
		"....####....",
		"....#..#....",
		"..########..",
		".#........#.",
		".##########.",
		".#...##...#.",
		".#........#.",
		"..########..",
	],
	&"map": [
		"...#...###..",
		".##.###...#.",
		".#...#...##.",
		".#...#..#.#.",
		".#...###..#.",
		".#...#....#.",
		".#..#...##..",
		"..##.###....",
	],
	&"quest": [
		".....##.....",
		"....####....",
		"...######...",
		"..###..###..",
		"...######...",
		"....####....",
		".....##.....",
	],
	&"health": [
		"..###..###..",
		".#####.####.",
		".##########.",
		"..########..",
		"...######...",
		"....####....",
		".....##.....",
	],
	&"mana": [
		".....##.....",
		"....####....",
		"...######...",
		"..########..",
		"..###.####..",
		"..########..",
		"....####....",
	],
	&"lock": [
		"....####....",
		"...#....#...",
		"...#....#...",
		"..########..",
		"..###..###..",
		"..###..###..",
		"..########..",
	],
	&"gate": [
		"..########..",
		".##########.",
		"..##....##..",
		"..##.##.##..",
		"..##.##.##..",
		"..##....##..",
		"..##....##..",
	],
	&"lantern": [
		"....####....",
		"...######...",
		"..##.##.##..",
		"..########..",
		"..##.##.##..",
		"...######...",
		"....####....",
	],
	&"wood": [
		"..........+#",
		"........+oo#",
		".......+oo#.",
		"......+oo#..",
		".....+oo#...",
		"..##+oo#....",
		"..o###......",
		"...oo#......",
		"..oo#o#.....",
		".oo#.##.....",
		"###.........",
	],
	&"bamboo": [
		"..........+#",
		".........+o#",
		"........+o#.",
		".......++#..",
		"......+o#...",
		"..##.+o#....",
		"..+#++#.....",
		"...o##......",
		"..oo#o#.....",
		".oo#.##.....",
		"###.........",
	],
	&"hat": [
		".....##.....",
		"....#++#....",
		"...#++++#...",
		"..#++oo++#..",
		".#++oooo++#.",
		"############",
		".#oooooooo#.",
		"..########..",
	],
	&"armor": [
		"..###..###..",
		".#oo+##+oo#.",
		"#oo++++++oo#",
		"#oo+++ooo+o#",
		"###++ooo+###",
		"..#oo++oo#..",
		"..#++++++#..",
		"..#oooooo#..",
		"..########..",
	],
	&"boots": [
		"..#####.....",
		"..#++o#.....",
		"..#o++#.....",
		"..#++o#.....",
		"..#ooo####..",
		"..#oo++++o#.",
		"..#########.",
		"...#######..",
	],
	&"potion": [
		"....####....",
		"....++++....",
		"....#++#....",
		"...#++++#...",
		"..#+ooo+##..",
		"..#+o+ooo#..",
		"..#oooooo#..",
		"...######...",
	],
	&"shard": [
		"......###...",
		".....#++#...",
		"....#++o#...",
		"...#+ooo#...",
		"..#++oo#....",
		"..#o+oo#....",
		"...#o+#.....",
		"...###......",
	],
}


static func draw(canvas: CanvasItem, id: StringName, rect: Rect2, color: Color, shaded := false) -> void:
	var pattern: Array = PIXELS[id]
	var columns := float(String(pattern[0]).length())
	var unit := floorf(minf(rect.size.x / columns, rect.size.y / float(pattern.size())))
	unit = maxf(unit, 1.0)
	var start := (rect.get_center() - Vector2(columns, pattern.size()) * unit * 0.5).round()
	for y in range(pattern.size()):
		var row: String = pattern[y]
		var x := 0
		while x < row.length():
			var symbol := row[x]
			var end := x + 1
			while end < row.length() and row[end] == symbol:
				end += 1
			if symbol != ".":
				var tint := color
				if shaded:
					match symbol:
						"#": tint = color.darkened(0.58)
						"+": tint = color.lerp(Color("#fff1cd"), 0.5)
				canvas.draw_rect(Rect2(start + Vector2(x, y) * unit, Vector2(end - x, 1) * unit), tint)
			x = end


static func skill(canvas: CanvasItem, data: SkillData, rect: Rect2, color: Color) -> void:
	var ids := [&"dash", &"slash", &"shuriken", &"heal"]
	draw(canvas, ids[data.kind], rect, color)


static func item(canvas: CanvasItem, data: ItemData, rect: Rect2) -> void:
	if ActorArt.uses_loose_sprite(data):
		weapon_sprite(canvas, data.id, rect)
		return
	var id := &"shard"
	match data.slot:
		ItemData.Slot.WEAPON: id = &"bamboo" if data.id == &"bamboo_sword" else &"wood"
		ItemData.Slot.HAT: id = &"hat"
		ItemData.Slot.ARMOR: id = &"armor"
		ItemData.Slot.BOOTS: id = &"boots"
		_:
			if data.kind == ItemData.Kind.CONSUMABLE:
				id = &"potion"
	draw(canvas, id, rect, data.color, true)


## The weapon's own in-hand sprite, laid diagonally to fill the slot, so icon and hand match.
static func weapon_sprite(canvas: CanvasItem, id: StringName, rect: Rect2) -> void:
	var data := WeaponArt.sprite(id)
	var size: Vector2 = data.size
	var fit := maxf(1.0, floorf(rect.size.length() * 0.92 / size.x))
	if size.x * fit > rect.size.length() * 0.92:
		fit = rect.size.length() * 0.92 / size.x
	canvas.draw_set_transform(rect.get_center(), -PI / 4.0, Vector2(fit, fit))
	canvas.draw_texture(data.texture, -size / 2.0)
	canvas.draw_set_transform(Vector2.ZERO)
