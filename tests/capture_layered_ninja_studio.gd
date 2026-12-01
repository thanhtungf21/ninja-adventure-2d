extends SceneTree
## Run with a graphics renderer and pass a directory after --.
## The PNG sequences can be assembled with tests/pack_layered_ninja_preview.mjs.

const RIG := preload("res://art/concepts/layered-ninja/rig.gd")
const FRAME_SIZE := Vector2i(960, 540)
const CLIPS := {&"idle": 30, &"run": 14, &"slash": 20}


class Studio extends Node2D:
	const LEFT := Vector2(224, 389)
	const RIGHT := Vector2(688, 389)
	const TEXT := Color("#f2ead9")
	const SECONDARY := Color("#afc3be")
	const EDGE := Color("#526f6c")
	const LABELS := {&"idle": "Đứng yên", &"run": "Chạy", &"slash": "Chém"}
	var motion := &"idle"
	var phase := 0.0
	var figures: Array[Node2D] = []
	var semibold := FontVariation.new()

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		semibold.base_font = ThemeDB.fallback_font
		semibold.variation_embolden = 0.55
		for index in range(2):
			var figure := Node2D.new()
			figure.position = LEFT if index == 0 else RIGHT
			figure.scale = Vector2(3.5, 3.5)
			figure.draw.connect(_draw_figure.bind(figure, 0 if index == 0 else 3))
			add_child(figure)
			figures.append(figure)

	func set_frame(next_motion: StringName, progress: float) -> void:
		motion = next_motion
		phase = progress
		queue_redraw()
		for figure in figures:
			figure.queue_redraw()

	func _draw_figure(figure: Node2D, equipment_layers: int) -> void:
		RIG.draw(figure, motion, phase, 1.0, equipment_layers)

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 960, 540), Color("#203236"))
		draw_rect(Rect2(24, 24, 912, 492), Color("#293e42"))
		draw_line(Vector2(480, 86), Vector2(480, 468), EDGE, 1.0)
		for base in [LEFT, RIGHT]:
			var center: Vector2 = base + Vector2(13, -96)
			draw_gradient(center)
			draw_set_transform(base + Vector2(10, 5), 0.0, Vector2(1.0, 0.18))
			draw_circle(Vector2.ZERO, 94.0, Color("#233639"), true, -1.0, true)
			draw_set_transform(Vector2.ZERO)
			draw_line(base + Vector2(-155, 8), base + Vector2(166, 8), EDGE, 1.0)
		draw_string(semibold, Vector2(48, 82), "Không mặc trang bị", HORIZONTAL_ALIGNMENT_CENTER, 384, 26, TEXT)
		draw_string(semibold, Vector2(528, 82), "Mặc đủ trang bị", HORIZONTAL_ALIGNMENT_CENTER, 384, 26, TEXT)
		draw_string(ThemeDB.fallback_font, Vector2(48, 449), "Khố vải, dây quấn và kiếm gỗ",
			HORIZONTAL_ALIGNMENT_CENTER, 384, 18, SECONDARY)
		draw_string(ThemeDB.fallback_font, Vector2(528, 449), "Giáp ngực, mũ, giáp chân và kiếm gỗ",
			HORIZONTAL_ALIGNMENT_CENTER, 384, 18, SECONDARY)
		draw_string(semibold, Vector2(48, 493), LABELS[motion], HORIZONTAL_ALIGNMENT_CENTER, 864, 18, TEXT)

	func draw_gradient(center: Vector2) -> void:
		draw_set_transform(center, 0.0, Vector2(1.15, 1.0))
		for radius in range(164, 20, -12):
			draw_circle(Vector2.ZERO, float(radius), Color(0.46, 0.58, 0.55, 0.052), true, -1.0, true)
		draw_set_transform(Vector2.ZERO)


func _initialize() -> void:
	capture.call_deferred()


func capture() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 1 or DisplayServer.get_name() == "headless":
		printerr("Run with a graphics renderer and pass one directory after --.")
		quit(2)
		return
	root.size = FRAME_SIZE
	var studio := Studio.new()
	root.add_child(studio)
	for motion in CLIPS:
		var folder: String = arguments[0].path_join(motion)
		var result := DirAccess.make_dir_recursive_absolute(folder)
		if result != OK:
			printerr("Could not create ", folder)
			quit(1)
			return
		var count: int = CLIPS[motion]
		for index in range(count):
			studio.set_frame(motion, float(index) / count)
			await process_frame
			await RenderingServer.frame_post_draw
			var frame := root.get_texture().get_image()
			if frame == null or frame.get_size() != FRAME_SIZE:
				printerr("Expected a 960 × 540 frame.")
				quit(1)
				return
			frame.convert(Image.FORMAT_RGBA8)
			result = frame.save_png(folder.path_join("%03d.png" % index))
			if result != OK:
				printerr("Could not write frame ", index, " for ", motion)
				quit(1)
				return
		print(motion, ": ", count, " frames")
	quit()
