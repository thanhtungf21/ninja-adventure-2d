extends SceneTree
## Rebuild with Godot's regular renderer at 960 × 540:
## godot --path . --resolution 960x540 --script res://ui/loading/render_splash.gd


class SplashCard extends Node2D:
	const SIZE := Vector2(960, 540)
	const BACKDROP := preload("res://art/bamboo_backdrop.png")
	const FOREST := preload("res://art/forest_art.gd")
	const ACTOR := preload("res://art/actor_art.gd")
	const WOODEN_SWORD := preload("res://items/data/wooden_sword.tres")
	const GOLD := Color("#e9b678")
	const CREAM := Color("#fff0d4")

	var equipment := Equipment.new()
	var title_font := FontVariation.new()

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		title_font.base_font = ThemeDB.fallback_font
		title_font.variation_embolden = 0.75
		add_child(equipment)
		equipment.set_item(ItemData.Slot.WEAPON, WOODEN_SWORD)

	func _draw() -> void:
		draw_texture_rect(BACKDROP, Rect2(Vector2.ZERO, SIZE), false, Color("#85a3a7"))
		FOREST.tree(self, Vector2(-15, 495), 501)
		FOREST.boulders(self, Vector2(939, 454), 157)
		FOREST.boulders(self, Vector2(493, 452), 73, Color("#849e94"))
		FOREST.meadow(self, Rect2(0, 449, 960, 91))
		FOREST.gate(self, Vector2(783, 449), true)
		var lamplight := Vector2(572, 361)
		draw_circle(lamplight, 57, Color(0.95, 0.61, 0.28, 0.05))
		draw_circle(lamplight, 34, Color(0.95, 0.61, 0.28, 0.09))
		FOREST.checkpoint(self, Vector2(547, 450), true, 0)
		ACTOR.ninja(self, WOODEN_SWORD, 1.0, &"idle", 0.0, equipment, false, 3.08, Vector2(654, 450))

		draw_gradient(Rect2(0, 0, 729, 540), Color("#142327"), Color(0.08, 0.14, 0.16, 0.0), false)
		draw_gradient(Rect2(0, 442, 960, 98), Color(0.08, 0.14, 0.16, 0.0), Color("#131f26"), true)
		draw_title()

	func draw_gradient(rect: Rect2, first: Color, last: Color, vertical: bool) -> void:
		var points := PackedVector2Array([
			rect.position, Vector2(rect.end.x, rect.position.y),
			rect.end, Vector2(rect.position.x, rect.end.y),
		])
		var colors := PackedColorArray([first, first, last, last] if vertical else [first, last, last, first])
		draw_polygon(points, colors)

	func draw_title() -> void:
		draw_rect(Rect2(79, 161, 27, 2), GOLD)
		draw_string(ThemeDB.fallback_font, Vector2(119, 168), "RỪNG BỜ SUỐI", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, GOLD)
		draw_string(title_font, Vector2(76, 237), "NINJA", HORIZONTAL_ALIGNMENT_LEFT, -1, 80, CREAM)
		var second_line := "ADVENTURE 2D"
		draw_string(title_font, Vector2(80, 291), second_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 50, CREAM)


func _initialize() -> void:
	render.call_deferred()


func render() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Run with a graphics renderer to capture the splash.")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	root.add_child(SplashCard.new())
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image.is_empty() or image.get_size() != Vector2i(960, 540):
		printerr("Expected a 960 × 540 boot splash.")
		quit(1)
		return
	var result := image.save_png("res://art/loading_splash.png")
	if result != OK:
		printerr("Could not save the boot splash (%s)." % result)
	quit(0 if result == OK else 1)
