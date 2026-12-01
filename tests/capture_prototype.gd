extends SceneTree
## Chụp từng phòng Rừng Bờ Suối và bản đồ khu của bản mẫu để so với ảnh duyệt.
## Cần render, nên chạy trên màn hình ảo, không chạy trực tiếp có cửa sổ:
##   GODOT=/path/to/godot tools/godot_offscreen.sh --path . --script res://tests/capture_prototype.gd -- /thư/mục/ra
## Không truyền thư mục thì ảnh lưu vào user://captures.

const ATLAS := preload("res://world/prototype/atlas.tscn")
const SPOTS := [
	[&"forest_gate", Vector2(480, 429)], [&"forest_steps", Vector2(900, 349)],
	[&"forest_steps", Vector2(1500, 429)], [&"forest_canopy", Vector2(700, 299)],
	[&"forest_lantern", Vector2(300, 429)], [&"forest_hollow", Vector2(400, 429)],
	[&"forest_chasm", Vector2(500, 429)], [&"forest_chasm", Vector2(1650, 429)],
	[&"forest_flood", Vector2(700, 399)], [&"forest_flood", Vector2(1400, 429)],
	[&"forest_roots", Vector2(800, 399)], [&"forest_roots", Vector2(2500, 399)],
]


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if not args.is_empty() else ProjectSettings.globalize_path("user://captures")
	DirAccess.make_dir_recursive_absolute(out)
	var atlas: Node2D = ATLAS.instantiate()
	atlas.save_path = "user://capture_prototype.cfg"
	root.add_child(atlas)
	await process_frame
	atlas.flags.append(&"forest_rope")
	for index in range(SPOTS.size()):
		atlas._enter(SPOTS[index][0], &"")
		atlas.runner.place(SPOTS[index][1])
		atlas._follow_camera()
		await settle()
		_shot(out, "%02d_%s" % [index, SPOTS[index][0]])
	atlas._open_map()
	atlas.world_map._locate()
	await settle()
	_shot(out, "map_locate")
	atlas.world_map._switch_view(&"forest")
	atlas.world_map.scale_map = atlas.world_map.home_scale
	atlas.world_map._refresh()
	await settle()
	_shot(out, "map_region")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(atlas.save_path))
	print("captures: ", out)
	quit()


func settle() -> void:
	for frame in range(8):
		await process_frame


func _shot(out: String, name: String) -> void:
	root.get_texture().get_image().save_png(out.path_join(name + ".png"))
