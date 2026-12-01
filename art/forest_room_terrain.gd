extends RefCounted
## Draws continuous stone profiles from the rooms' collision rectangles.

const BEDROCK := Color("#273741")
const ROCK_COLORS := [Color("#425565"), Color("#3d4e59"), Color("#4d5b65"), Color("#52626b")]
const MOSS := Color("#71834e")
const LICHEN := Color("#a1a96a")
const REFERENCE := preload("res://art/forest_reference.png")
const STONE_SWATCHES := [Vector2(819, 451), Vector2(985, 424), Vector2(650, 1149)]

var terrain: Array[Rect2]
var room_width: float
var canopy: bool
var surfaces: Array[PackedVector2Array] = []
var shelves: Array[PackedVector2Array] = []
var faces: Array[Dictionary] = []


func build() -> void:
	if canopy:
		_build_outcrop(terrain[0], 61.0)
		_build_outcrop(terrain[1], 45.0)
		var wall := terrain[2]
		var wall_edge := PackedVector2Array([Vector2(wall.position.x, -70), Vector2(wall.position.x - 3, 112),
			Vector2(wall.position.x + 3, 212), Vector2(wall.position.x - 2, 318), Vector2(wall.position.x + 5, 422),
			Vector2(wall.position.x - 2, 610), Vector2(room_width + 90, 610), Vector2(room_width + 90, -70)])
		surfaces.append(wall_edge)
	else:
		_build_ground()
	for index in range(surfaces.size()):
		_scatter_faces(surfaces[index], 3901 + index * 193 + int(canopy) * 233)


func _build_ground() -> void:
	var top := PackedVector2Array([Vector2(-80, terrain[0].position.y)])
	for index in range(terrain.size() - 1):
		var slab := terrain[index]
		var edge := slab.end.x
		var next_y := terrain[index + 1].position.y
		var cut := signf(next_y - slab.position.y) * 5.0
		top.append(Vector2(edge - 7, slab.position.y))
		top.append(Vector2(edge, slab.position.y + cut))
		top.append(Vector2(edge, next_y - cut))
		top.append(Vector2(edge + 7, next_y))
	top.append(Vector2(room_width + 80, terrain.back().position.y))
	shelves.append(top)
	var silhouette := top.duplicate()
	silhouette.append(Vector2(room_width + 80, 618))
	silhouette.append(Vector2(-80, 618))
	surfaces.append(silhouette)


func _build_outcrop(slab: Rect2, depth: float) -> void:
	var x := slab.position.x
	var y := slab.position.y
	var end := slab.end.x
	var w := slab.size.x
	var rim := PackedVector2Array([Vector2(x - 4, y + 8), Vector2(x + 5, y), Vector2(end - 8, y), Vector2(end + 2, y + 8)])
	shelves.append(rim)
	var silhouette := rim.duplicate()
	silhouette.append_array(PackedVector2Array([Vector2(end - 5, y + 24), Vector2(end - 30, y + depth * 0.64),
		Vector2(x + w * 0.57, y + depth), Vector2(x + w * 0.31, y + depth * 0.84),
		Vector2(x + 12, y + depth * 0.55)]))
	surfaces.append(silhouette)


func _scatter_faces(mask: PackedVector2Array, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var bounds := Rect2(mask[0], Vector2.ZERO)
	for point in mask:
		bounds = bounds.expand(point)
	var y := bounds.position.y - 25.0
	while y < bounds.end.y:
		var rise := rng.randf_range(32.0, 68.0)
		var x := bounds.position.x - rng.randf_range(26.0, 110.0)
		while x < bounds.end.x:
			var width := rng.randf_range(37.0, 110.0)
			var tilt := rng.randf_range(-12, 17)
			var stone := PackedVector2Array([Vector2(x + 5, y + rise * 0.29),
				Vector2(x + width * 0.31, y + tilt), Vector2(x + width - 6, y + 6 + tilt),
				Vector2(x + width + tilt, y + rise * 0.46), Vector2(x + width * 0.61, y + rise - 3),
				Vector2(x + width * 0.22, y + rise + 9)])
			var tint: Color = ROCK_COLORS[rng.randi_range(0, ROCK_COLORS.size() - 1)]
			tint = tint.darkened(clampf((y - 380.0) / 900.0, 0.0, 0.24))
			var swatch: Vector2 = STONE_SWATCHES[rng.randi_range(0, STONE_SWATCHES.size() - 1)]
			var sample_point := swatch + Vector2(rng.randf_range(3, 27), rng.randf_range(12, 25))
			_add_face(stone, mask, tint.darkened(0.12), sample_point - Vector2(x, y))
			var light := PackedVector2Array([stone[0], stone[1], stone[2],
				Vector2(x + width * 0.70, y + rise * 0.34), Vector2(x + width * 0.32, y + rise * 0.62)])
			_add_face(light, mask, Color(tint.lightened(0.2), 0.28))
			x += width - 1.0
		y += rise * 0.85


func _add_face(polygon: PackedVector2Array, mask: PackedVector2Array, tint: Color,
		sample_offset := Vector2.INF) -> void:
	for clipped: PackedVector2Array in Geometry2D.intersect_polygons(polygon, mask):
		if clipped.size() < 3 or Geometry2D.triangulate_polygon(clipped).is_empty():
			continue
		var uv := PackedVector2Array()
		if sample_offset != Vector2.INF:
			for point in clipped:
				uv.append((point + sample_offset) / REFERENCE.get_size())
		faces.append({"outline": clipped, "tint": tint, "uv": uv})


func paint(canvas: CanvasItem) -> void:
	for surface in surfaces:
		canvas.draw_colored_polygon(surface, BEDROCK)
	for face in faces:
		if face.uv.is_empty():
			canvas.draw_colored_polygon(face.outline, face.tint)
		else:
			canvas.draw_colored_polygon(face.outline, face.tint)
			canvas.draw_colored_polygon(face.outline, Color(0.78, 0.83, 0.88, 0.48), face.uv, REFERENCE)
	for shelf in shelves:
		_draw_rim(canvas, shelf)


func _draw_rim(canvas: CanvasItem, shelf: PackedVector2Array) -> void:
	canvas.draw_polyline(shelf, Color("#4c5540"), 10.0)
	canvas.draw_polyline(shelf, MOSS.darkened(0.16), 5.0)
	for index in range(shelf.size() - 1):
		var from := shelf[index]
		var to := shelf[index + 1]
		var length := from.distance_to(to)
		var direction := (to - from).normalized()
		var distance := 3.0
		while distance < length - 3.0:
			var at := (from + direction * distance).round()
			var variant := absi(int(at.x) * 61 + int(at.y) * 37) % 29
			var finish := at + direction * minf(5 + variant % 11, length - distance)
			canvas.draw_line(at, finish, LICHEN.darkened(variant / 100.0), 2.0)
			if direction.x > 0.9 and variant > 10:
				var drip := Vector2(2 + variant % 5, 6 + variant % 20)
				canvas.draw_colored_polygon(PackedVector2Array([at - Vector2(3, 1), at + Vector2(4, 0),
					at + drip, at + drip * 0.73 - Vector2(3, 0)]), MOSS.darkened(variant / 97.0))
			if direction.x > 0.9 and variant % 4 != 0:
				for blade in range(3):
					var foot := at + Vector2(blade * 3 - 3, 1)
					var tip := foot + Vector2(3 - blade * 2, -3 - (variant + blade * 5) % 9)
					canvas.draw_line(foot, tip, MOSS.lightened((variant % 10) / 31.0), 2.0)
			distance += 10.0 + variant % 17
