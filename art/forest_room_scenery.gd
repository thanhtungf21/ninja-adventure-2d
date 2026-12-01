extends Node2D

const ForestArt := preload("res://art/forest_art.gd")
const Terrain := preload("res://art/forest_room_terrain.gd")
const Bamboo := preload("res://art/bamboo_backdrop.png")
const Props := preload("res://art/concepts/environments/bo-mau-dao-cu.png")
const LEAVES := Rect2(1594, 37, 169, 127)
const LEAF_OUTLINE := [Vector2(1597, 132), Vector2(1612, 96), Vector2(1641, 78),
	Vector2(1665, 48), Vector2(1723, 40), Vector2(1744, 53), Vector2(1761, 106),
	Vector2(1747, 149), Vector2(1724, 163), Vector2(1693, 142), Vector2(1668, 144),
	Vector2(1646, 149), Vector2(1625, 137)]

var section: Node2D
var camera: Camera2D
var tree: Node2D
var pole: Node2D
var contact: Node2D
var reaction := 0.0
var canopy := false
var glow: GradientTexture2D
var land := Terrain.new()


func _ready() -> void:
	land.terrain = section.terrain
	land.room_width = section.room_size.x
	land.canopy = canopy
	land.build()
	var falloff := Gradient.new()
	falloff.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
	falloff.colors = PackedColorArray([Color("e6e8a5"), Color(0.79, 0.91, 0.72, 0.30), Color.TRANSPARENT])
	glow = GradientTexture2D.new()
	glow.width = 128
	glow.height = 128
	glow.gradient = falloff
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2.ONE * 0.5
	glow.fill_to = Vector2(1, 0.5)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var bounds := Rect2(-Vector2(78, 66), section.room_size + Vector2(156, 132))
	var drift := (camera.get_screen_center_position().x - 480.0) * 0.53
	draw_rect(bounds, Color("#406969" if canopy else "#57756b"))
	var backdrop_origin := Vector2(drift - 98, -88)
	var backdrop_size := Vector2(1720, 700) if not canopy else Vector2(1160, 700)
	draw_texture_rect(Bamboo, Rect2(backdrop_origin, backdrop_size), false, Color("#92b4b6" if canopy else "#afc5a8"))
	draw_texture_rect(glow, Rect2(Vector2(drift + (212.0 if canopy else 605.0), -325), Vector2(780, 780)), false,
		Color(0.81, 0.97, 0.92, 0.36) if canopy else Color(1.0, 0.91, 0.62, 0.5))
	if canopy:
		_bamboo(Vector2(101, 612), 477, Color("#384f53"))
		_distant_tree(Vector2(260, 699), 790.0, false, Color(0.24, 0.43, 0.41, 0.65))
		_distant_tree(Vector2(913, 698), 926.0, true, Color(0.14, 0.31, 0.34, 0.72))
		_vines(Vector2(795, 45), 114.0)
	else:
		_bamboo(Vector2(235 + drift * 0.27, 438), 396, Color("#4e6655"))
		_bamboo(Vector2(1020 + drift * 0.36, 440), 342, Color("#526b56"))
		_distant_tree(Vector2(1660 + drift * 0.20, 676), 820.0, true, Color(0.21, 0.38, 0.31, 0.62))

	land.paint(self)
	_draw_props()
	_draw_motes(drift)


func _draw_props() -> void:
	var sway := sin(section.elapsed * 20.0) * reaction * 0.009 if contact == tree else 0.0
	_wood(tree.position + Vector2(0, 3), tree.height + 70.0, sway)
	for y in range(24, int(tree.height), 28):
		var grip := tree.position - Vector2(0, y)
		draw_rect(Rect2(grip + Vector2(-7, 0), Vector2(16, 6)), Color("#3e2b2d"))
		draw_rect(Rect2(grip + Vector2(-6, -1), Vector2(14, 3)), Color("#bf9f64"))
	if canopy:
		_leaf_cluster(Rect2(tree.position + Vector2(-60, -356), Vector2(111, 83)), Color.WHITE)
		_fern(Vector2(682, 299), 31, Color("#72935f"))
		_fern(Vector2(346, 239), 24, Color("#658657"))
		_vines(Vector2(456, 249), 68.0)
		_vines(Vector2(860, 306), 83.0)
		_root([Vector2(591, 305), Vector2(637, 325), Vector2(717, 329), Vector2(756, 348)], 7)
		_root([Vector2(902, 290), Vector2(888, 312), Vector2(862, 319), Vector2(828, 336)], 8)
		return

	ForestArt.boulders(self, Vector2(943, 355), 54, Color("#93a591"))
	_fern(Vector2(1080, 350), 37, Color("#8b9b5b"))
	_fern(Vector2(1430, 431), 28, Color("#859b59"))
	_fern(Vector2(1692, 433), 45, Color("#739258"))
	_fern(Vector2(1788, 431), 23, Color("#9b975f"))
	_bamboo(Vector2(1865, 433), 251, Color("#536940"))
	_root([Vector2(1519, 419), Vector2(1482, 438), Vector2(1401, 451), Vector2(1371, 476)], 11)
	_root([Vector2(1540, 428), Vector2(1591, 455), Vector2(1669, 461), Vector2(1710, 484)], 9)
	_root([Vector2(1098, 388), Vector2(1103, 424), Vector2(1152, 440), Vector2(1174, 460)], 7)
	var lantern_at := Vector2(1375, 429)
	ForestArt.checkpoint(self, lantern_at, true, section.elapsed)
	var flex := sin(section.elapsed * 29.0) * reaction * 5.0 if contact == pole else 0.0
	_draw_pole(pole.position, pole.height, flex)


func _wood(anchor: Vector2, height: float, sway: float) -> void:
	var source := Rect2(1352, 20, 411, 450)
	var size := source.size * (height / source.size.y)
	draw_set_transform(anchor, sway)
	draw_texture_rect_region(Props, Rect2(-Vector2(size.x * 0.26, height), size), source)
	draw_set_transform(Vector2.ZERO)


func _distant_tree(base: Vector2, height: float, flipped: bool, tint: Color) -> void:
	draw_set_transform(base, 0.0, Vector2(-1.0 if flipped else 1.0, 1.0))
	var trunk := PackedVector2Array([Vector2(-65, 0), Vector2(-32, -height * 0.43),
		Vector2(12, -height * 0.72), Vector2(51, -height), Vector2(106, -height),
		Vector2(63, -height * 0.70), Vector2(19, -height * 0.39), Vector2(28, 0)])
	draw_colored_polygon(trunk, tint)
	var bough := PackedVector2Array([Vector2(-12, -height * 0.54), Vector2(85, -height * 0.66),
		Vector2(202, -height * 0.73), Vector2(260, -height * 0.81), Vector2(231, -height * 0.71),
		Vector2(93, -height * 0.62), Vector2(-15, -height * 0.48)])
	draw_colored_polygon(bough, tint)
	var bark := PackedVector2Array([Vector2(-42, 0), Vector2(-15, -height * 0.43),
		Vector2(31, -height * 0.74), Vector2(71, -height)])
	draw_polyline(bark, tint.lightened(0.12), 6.0)
	var leaf_tint := Color(0.43, 0.69, 0.64, tint.a)
	for at in [Vector2(49, -height * 0.96), Vector2(128, -height * 0.83), Vector2(209, -height * 0.87)]:
		_leaf_cluster(Rect2(at, Vector2(155, 116)), leaf_tint)
	draw_set_transform(Vector2.ZERO)


func _leaf_cluster(area: Rect2, tint: Color) -> void:
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for pixel in LEAF_OUTLINE:
		points.append(area.position + (pixel - LEAVES.position) * area.size / LEAVES.size)
		uv.append(pixel / Props.get_size())
	draw_colored_polygon(points, tint, uv, Props)


func _bamboo(base: Vector2, height: float, tint: Color) -> void:
	for index in range(4):
		var foot := base + Vector2(index * 13, 0)
		var top := foot + Vector2((index - 1.6) * 48, -height * (0.68 + index * 0.14))
		draw_line(foot, top, tint.darkened(0.31), 8.0)
		draw_line(foot - Vector2(1, 0), top - Vector2(1, 0), tint, 4.0)
		for knot in range(1, 8):
			var at := foot.lerp(top, knot / 8.0).round()
			draw_line(at - Vector2(4, 0), at + Vector2(4, 1), tint.lightened(0.16), 2.0)
			if (knot + index) % 2 == 0:
				var direction := -1.0 if knot % 3 == 0 else 1.0
				var branch := at + Vector2((29 + index * 7 + knot % 3 * 5) * direction, -9 - knot % 4 * 3)
				draw_line(at, branch, tint, 2.0)
				for leaf_index in range(3):
					var joint := at.lerp(branch, 0.42 + leaf_index * 0.28)
					_leaf(joint, joint + Vector2((13 + leaf_index * 3) * direction, -10 - knot % 4), 3.8,
						tint.lightened(0.14))
					_leaf(joint, joint + Vector2((19 - leaf_index * 2) * direction, 11 + leaf_index * 3), 3.3, tint)


func _fern(base: Vector2, height: float, tint: Color) -> void:
	for index in range(5):
		var fan := (index - 2.0) / 2.0
		var tip := base + Vector2(fan * height * 1.18, -height * (1.0 - absf(fan) * 0.47))
		var bend := base.lerp(tip, 0.50) + Vector2(fan * 2.0, -height * 0.18)
		var stem := PackedVector2Array([base, bend.round(), tip.round()])
		draw_polyline(stem, tint.darkened(0.16), 2.0)
		for leaf_index in range(1, 4):
			var phase := leaf_index / 4.0
			var at := bend.lerp(tip, phase)
			var scale_factor := height * (0.40 - phase * 0.23)
			_leaf(at, at + Vector2(scale_factor, -scale_factor * 0.79), 2.6, tint)
			_leaf(at, at + Vector2(-scale_factor, -scale_factor * 0.58), 2.6, tint.darkened(0.20))


func _vines(top: Vector2, height: float) -> void:
	for strand in range(3):
		var start := top + Vector2(strand * 13, 0)
		var tip := start + Vector2((strand - 1) * 14, height * (0.62 + strand * 0.21))
		var bend := start.lerp(tip, 0.53) + Vector2(6 - strand * 4, 4)
		draw_polyline(PackedVector2Array([start, bend, tip]), Color("#516849"), 3.0)
		for step in range(1, 5):
			var at := start.lerp(tip, step / 5.0)
			var side := -1.0 if step % 2 == 0 else 1.0
			_leaf(at, at + Vector2(13.0 * side, 10), 4.0, Color("#6e8b58"))


func _leaf(from: Vector2, tip: Vector2, width: float, tint: Color) -> void:
	var normal := (tip - from).normalized().orthogonal() * width
	var mid := from.lerp(tip, 0.46)
	var blade := PackedVector2Array([from.round(), (mid + normal).round(), tip.round(), (mid - normal).round()])
	draw_colored_polygon(blade, tint)


func _root(path: PackedVector2Array, width: float) -> void:
	for index in range(path.size() - 1):
		var w := width * (1.0 - index * 0.23)
		var a := path[index]
		var b := path[index + 1]
		draw_line(a, b, Color("#29342e"), w + 3.0)
		draw_line(a - Vector2(0, 1), b - Vector2(0, 1), Color("#746647"), w)
		draw_line(a - Vector2(0, 3), b - Vector2(0, 3), Color("#8a8658"), 2.0)
		_leaf(a.lerp(b, 0.64), a.lerp(b, 0.64) + Vector2(8, -6), 3.0, Color("#84935a"))


func _draw_pole(base: Vector2, height: float, flex: float) -> void:
	var top := base - Vector2(-flex, height)
	draw_colored_polygon(PackedVector2Array([base + Vector2(-10, 0), top + Vector2(-8, 0),
		top + Vector2(9, 0), base + Vector2(11, 0)]), Color("#493334"))
	draw_line(base + Vector2(-4, -2), top + Vector2(-3, 2), Color("#a36e4b"), 8)
	draw_line(base + Vector2(1, -4), top + Vector2(1, 4), Color("#6c4638"), 3)
	draw_rect(Rect2(top + Vector2(-9, -4), Vector2(20, 6)), Color("#d4aa73"))
	for y in [15.0, 42.0, 69.0, 96.0, 117.0]:
		var at := base + Vector2(flex * y / height, -y)
		for strand in range(3):
			draw_line(at + Vector2(-10, strand * 3), at + Vector2(10, strand * 3 - 2), Color("#dbbc75"), 2)
	ForestArt.boulders(self, base + Vector2(8, 2), 29, Color("#899374"))


func _draw_motes(drift: float) -> void:
	for index in range(32):
		var across := fposmod(index * 137.3 + section.elapsed * (13.0 + index % 7), section.room_size.x + 78.0)
		var down := 78.0 + fposmod(index * 82.1, 339.0) + sin(index + section.elapsed * 1.4) * 11.0
		var at := Vector2(across + drift * 0.14, down).round()
		var alpha := 0.1 + 0.45 * pow(absf(sin(index * 2.2 + section.elapsed * 1.1)), 4.0)
		draw_rect(Rect2(at, Vector2(3, 2)), Color(0.94, 0.94, 0.62, alpha))
