extends SceneTree
## Renders the weapon concept sheet for review. Needs the regular renderer:
## godot --path . --script res://art/concepts/render_weapon_concepts.gd
## Output: art/concepts/weapons_v2.png

const OUT := "res://art/concepts/weapons_v2.png"
const SIZE := Vector2i(1280, 1160)


class Sheet extends Node2D:
	const WeaponArt := preload("res://art/weapon_art.gd")
	const ActorArt := preload("res://art/actor_art.gd")
	const SlashFx := preload("res://art/slash_fx.gd")
	const BACKDROP := preload("res://art/bamboo_backdrop.png")
	const TOP := 84.0
	const ROW_H := 176.0
	const HEAD_W := 210.0
	const CELL_W := 340.0
	const PREVIEW_SCALE := 1.25
	## Grip points on the actor atlas (idle, slash) and their pivots and size factors.
	const GRIP := {&"idle": Vector2(208, 296), &"slash": Vector2(512, 670)}
	const PIVOT := {&"idle": Vector2(166, 379), &"slash": Vector2(457, 762)}
	const FACTOR := {&"idle": 0.280, &"slash": 0.306}
	const QUALITY := [["Thường", Color("#bdcdc2")], ["Tốt", Color("#a9deb0")], ["Hiếm", Color("#a7c7ef")]]

	## One row per weapon type: shared moveset, then three items of rising quality.
	const ROWS := [
		{"type": "Kiếm", "moves": ["Cân bằng · chuỗi 3 nhát", "0.28s · tầm 68"], "sweep": 0, "radius": 49.0,
			"idle": -0.42, "slash": -0.24, "items": [
				{"id": &"wooden_sword", "name": "Kiếm Gỗ", "effect": "Công +5", "trail": Color("#fbebc2")},
				{"id": &"bamboo_sword", "name": "Kiếm Tre", "effect": "Công +10", "trail": Color("#e2f3b6")},
				{"id": &"gold_bamboo_sword", "name": "Kiếm Kim Trúc", "effect": "Công +16", "special": "chỉ sát thương", "trail": Color("#ffd86b")},
			]},
		{"type": "Côn", "moves": ["Quét rộng, đẩy lùi · 2 nhát", "0.40s · tầm 102"], "sweep": 1, "radius": 74.0,
			"idle": -0.42, "slash": -0.24, "items": [
				{"id": &"bamboo_staff", "name": "Côn Tre", "effect": "Công +7", "trail": Color("#fbebc2")},
				{"id": &"ironwood_staff", "name": "Côn Lim", "effect": "Công +12", "trail": Color("#f1cf9a")},
				{"id": &"thunder_staff", "name": "Lôi Côn", "effect": "Công +12", "special": "đòn kết gây choáng", "trail": Color("#9fd8ff"), "fx": Color("#e8f6ff")},
			]},
		{"type": "Song đao", "moves": ["Hai đao, nhanh · chuỗi 4 nhát", "0.20s · tầm 54"], "sweep": 0, "radius": 34.0,
			"idle": -0.42, "slash": -0.30, "pair": true, "items": [
				{"id": &"stream_sabers", "name": "Song Đao Đá Suối", "effect": "Công +4", "trail": Color("#fbebc2")},
				{"id": &"steel_sabers", "name": "Song Đao Thép", "effect": "Công +7", "trail": Color("#e3ecee")},
				{"id": &"blood_moon_sabers", "name": "Song Đao Huyết Nguyệt", "effect": "Công +7", "special": "chảy máu cộng dồn", "trail": Color("#e8565a"), "fx": Color("#a83a32")},
			]},
		{"type": "Thương", "moves": ["Đâm thẳng, xa, hẹp · 2 nhát", "0.34s · tầm 120"], "sweep": 2, "radius": 72.0,
			"idle": -0.95, "slash": -0.02, "items": [
				{"id": &"bamboo_spear", "name": "Thương Tre", "effect": "Công +6", "trail": Color("#fbebc2")},
				{"id": &"iron_spear", "name": "Thương Sắt", "effect": "Công +11", "trail": Color("#f3b39a")},
				{"id": &"root_spear", "name": "Thương Rễ Trói", "effect": "Công +11", "special": "trói chân, làm chậm", "trail": Color("#8fe0c4"), "fx": Color("#7fae4a")},
			]},
		{"type": "Đại đao", "moves": ["Nặng, phá giáp · 1 nhát", "0.55s · tầm 81"], "sweep": 3, "radius": 54.0,
			"idle": -0.42, "slash": -0.24, "items": [
				{"id": &"wood_glaive", "name": "Đại Đao Mộc", "effect": "Công +15", "trail": Color("#fbebc2")},
				{"id": &"steel_glaive", "name": "Đại Đao Thép", "effect": "Công +22", "trail": Color("#e3ecee")},
				{"id": &"amber_glaive", "name": "Đại Đao Hổ Phách", "effect": "Công +22", "special": "hất tung quái", "trail": Color("#ffb45c"), "fx": Color("#ffd28a")},
			]},
		{"type": "Liềm", "moves": ["Móc rồi kéo quái về · 2 nhát", "0.30s · tầm 62"], "sweep": 0, "radius": 40.0,
			"idle": -0.30, "slash": -0.10, "items": [
				{"id": &"grass_sickle", "name": "Liềm Cỏ", "effect": "Công +5", "trail": Color("#fbebc2")},
				{"id": &"steel_sickle", "name": "Liềm Thép", "effect": "Công +9", "trail": Color("#e3ecee")},
				{"id": &"spore_sickle", "name": "Liềm Bào Tử", "effect": "Công +9", "special": "trúng độc theo thời gian", "trail": Color("#c39be8"), "fx": Color("#d6e08a")},
			]},
	]

	var equipment := Equipment.new()
	var rng := RandomNumberGenerator.new()

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(equipment)
		rng.seed = 3

	func _draw() -> void:
		var font := ThemeDB.fallback_font
		draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE)), Palette.PANEL_DEEP)
		draw_string(font, Vector2(24, 34), "Mô hình vũ khí · bản 2 · đã duyệt", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Palette.WHITE)
		draw_string(font, Vector2(24, 56), "Mỗi hàng là một loại vũ khí: cùng bộ đòn, cùng hình vệt chém. Món cùng loại khác nhau ở phẩm chất, sát thương, màu vệt và hiệu ứng đặc biệt.", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Palette.MUTED)
		draw_string(font, Vector2(24, 74), "Ảnh rời 1 px = 1 px trong game (cỡ nhỏ bên trái), phóng to bên cạnh. Ninja cỡ 1.25× màn chơi, nền rừng thật.", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Palette.MUTED)
		for index in range(ROWS.size()):
			draw_row(font, ROWS[index], Vector2(16, TOP + 8 + index * ROW_H))

	func draw_row(font: Font, row: Dictionary, origin: Vector2) -> void:
		var head := Rect2(origin, Vector2(HEAD_W, ROW_H - 8))
		Palette.panel(self, head, Palette.PANEL)
		draw_string(font, origin + Vector2(12, 24), row.type, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Palette.WHITE)
		draw_string(font, origin + Vector2(12, 44), row.moves[0], HORIZONTAL_ALIGNMENT_LEFT, HEAD_W - 20, 12, Palette.ACCENT)
		draw_string(font, origin + Vector2(12, 60), row.moves[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Palette.MUTED)
		var stage := Rect2(origin + Vector2(10, 68), Vector2(HEAD_W - 20, ROW_H - 84))
		backdrop(stage)
		holding(row, row.items[0].id, &"idle", Vector2(stage.position.x + 70, stage.end.y - 8))
		draw_string(font, stage.position + Vector2(6, 13), "Đứng", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Palette.WHITE)
		for column in range(3):
			draw_cell(font, row, row.items[column], column, origin + Vector2(HEAD_W + 8 + column * (CELL_W + 8), 0))

	func draw_cell(font: Font, row: Dictionary, item: Dictionary, quality: int, origin: Vector2) -> void:
		var rect := Rect2(origin, Vector2(CELL_W, ROW_H - 8))
		var tint: Color = QUALITY[quality][1]
		Palette.panel(self, rect)
		draw_rect(Rect2(origin, Vector2(3, rect.size.y)), tint)
		draw_string(font, origin + Vector2(12, 22), item.name, HORIZONTAL_ALIGNMENT_LEFT, 160, 14, Palette.WHITE)
		draw_string(font, origin + Vector2(12, 39), "%s · %s" % [QUALITY[quality][0], item.effect], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, tint)
		if item.has("special"):
			draw_string(font, origin + Vector2(12, 55), item.special, HORIZONTAL_ALIGNMENT_LEFT, 160, 11, item.trail)

		# Loose sprite: 1× and zoomed.
		var id: StringName = item.id
		var sprite := WeaponArt.sprite(id)
		var shelf := Rect2(origin + Vector2(10, 64), Vector2(156, ROW_H - 80))
		draw_rect(shelf, Palette.INK)
		var zoom := 4.0 if sprite.size.x <= 24 else (3.0 if sprite.size.x <= 36 else 2.0)
		draw_texture(sprite.texture, shelf.position + Vector2(6, 6))
		var big := shelf.position + Vector2((shelf.size.x - sprite.size.x * zoom) / 2.0, (shelf.size.y - sprite.size.y * zoom) / 2.0 + 6)
		draw_set_transform(big, 0.0, Vector2(zoom, zoom))
		draw_texture(sprite.texture, Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)
		draw_string(font, shelf.position + Vector2(shelf.size.x - 22, 12), "%d×" % int(zoom), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Palette.MUTED)

		# Swing preview with this item's trail colour and effect bits.
		var stage := Rect2(origin + Vector2(174, 8), Vector2(CELL_W - 182, ROW_H - 24))
		backdrop(stage)
		var feet := Vector2(stage.position.x + 42, stage.end.y - 8)
		holding(row, id, &"slash", feet, item.trail)
		if item.has("fx"):
			var at := feet + Vector2(row.radius * 0.9, -29) * PREVIEW_SCALE
			at.x = minf(at.x, stage.end.x - 18)
			effect_bits(at, item.fx)

	func backdrop(stage: Rect2) -> void:
		draw_texture_rect_region(BACKDROP, stage, Rect2(Vector2(420, 260), stage.size * 0.6), Color("#9db7b6"))
		draw_rect(Rect2(Vector2(stage.position.x, stage.end.y - 9), Vector2(stage.size.x, 9)), Color("#4f6b3a"))

	func holding(row: Dictionary, id: StringName, pose: StringName, feet: Vector2, trail := Color.TRANSPARENT) -> void:
		var visual: float = FACTOR[pose] * PREVIEW_SCALE
		var hand: Vector2 = feet + (GRIP[pose] - PIVOT[pose]) * visual
		var angle: float = row[pose]
		var weapon_scale: float = PREVIEW_SCALE * FACTOR[pose] / 0.280
		if row.get("pair", false):
			WeaponArt.draw(self, id, hand + Vector2(-8, 3) * PREVIEW_SCALE, angle - 0.5, weapon_scale)
		if trail.a > 0.0:
			draw_set_transform(feet + Vector2(0, -29) * PREVIEW_SCALE, 0.0, Vector2(PREVIEW_SCALE, PREVIEW_SCALE))
			SlashFx.draw(self, row.sweep, row.radius, Color(trail, 0.85), trail.darkened(0.25))
			draw_set_transform(Vector2.ZERO)
		ActorArt.ninja(self, equipment.get_item(ItemData.Slot.WEAPON), 1.0, pose, 0.0, equipment, false, PREVIEW_SCALE * 2.0, feet)
		WeaponArt.draw(self, id, hand, angle, weapon_scale)

	func effect_bits(at: Vector2, color: Color) -> void:
		for index in range(7):
			var offset := Vector2(rng.randf_range(-10, 14), rng.randf_range(-12, 10))
			var size := float(rng.randi_range(2, 4))
			draw_rect(Rect2((at + offset).round(), Vector2(size, size)), color)


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	var port := SubViewport.new()
	port.size = SIZE
	port.transparent_bg = false
	port.render_target_update_mode = SubViewport.UPDATE_ONCE
	port.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(port)
	port.add_child(Sheet.new())
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	port.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT))
	print("Saved ", OUT)
	quit(0)
