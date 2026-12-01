@tool
extends Node2D

const TerrainKit := preload("res://art/terrain_kit.gd")
const Bamboo := preload("res://art/bamboo_backdrop.png")
const SCREEN := Vector2(960, 540)
const BACKDROP_MARGIN := Vector2(64, 48)

## Room name. A region with one room uses it as the region name too.
@export var title := ""
@export var biome: StringName
## Region this room belongs to. Empty means the room is its own region, named by its scene ID.
@export var region: StringName
@export var region_title := ""
## Room position inside its region, counted in 960 × 540 screens.
@export var cell := Vector2i.ZERO
@export var room_size := SCREEN
@export var terrain: Array[Rect2] = []:
	set(value):
		terrain = value
		queue_redraw()
@export var ice: Array[Rect2] = []
@export var wall_jump_zone := Rect2()
@export var weather_zone := Rect2()
## Water at its low level: rises by `water_rise` px while `water_is_high()`.
@export var water_zone := Rect2()
@export var water_rise := 47.0
## Arriving from the room ID key sets the progress flag value (one-way doors open from inside).
@export var arrival_flags: Dictionary = {}
## Open drop into the room below: draws mist and water there so falling reads as safe, not a pit.
@export var drop_hint := Rect2()

var elapsed := 0.0

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	for slab in terrain:
		var body := StaticBody2D.new()
		body.position = slab.get_center()
		body.collision_mask = 0
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = slab.size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)


func _process(delta: float) -> void:
	if not Engine.is_editor_hint():
		elapsed += delta
		queue_redraw()


func water_is_high() -> bool:
	return fposmod(elapsed, 5.0) >= 2.8


func backdrop_bounds() -> Rect2:
	return Rect2(-BACKDROP_MARGIN, room_size + Vector2(BACKDROP_MARGIN.x * 2, 88))


func water_surface() -> float:
	return water_zone.position.y - (water_rise if water_is_high() else 0.0)


func in_water(point: Vector2) -> bool:
	return water_zone.has_area() and point.x > water_zone.position.x and point.x < water_zone.end.x \
		and point.y > water_surface() + 2.0


## Ground stays safe for respawn while high water cannot reach it.
func is_safe_ground(point: Vector2) -> bool:
	if not water_zone.has_area() or point.x <= water_zone.position.x or point.x >= water_zone.end.x:
		return true
	return point.y < water_zone.position.y - water_rise


func _draw() -> void:
	var sky := Color("#445e64")
	var distance := Color("#354e58")
	var stone := Color("#293840")
	var rim := Color("#a3af74")
	match biome:
		&"village":
			sky = Color("#9ba98a")
			distance = Color("#637f71")
		&"cave":
			sky = Color("#24373e")
			distance = Color("#31464d")
			rim = Color("#9eaa9e")
		&"temple":
			sky = Color("#262a49")
			distance = Color("#333754")
			stone = Color("#343047")
			rim = Color("#9b8fae")
		&"snow":
			sky = Color("#869eaf")
			distance = Color("#5c798c")
			stone = Color("#3c5571")
			rim = Color("#e1eef4")
		&"desert":
			sky = Color("#bd8865")
			distance = Color("#926656")
			stone = Color("#674641")
			rim = Color("#dfac77")

	var backdrop := backdrop_bounds()
	draw_rect(backdrop, sky)
	if biome == &"forest":
		var panel := Vector2(SCREEN.x + BACKDROP_MARGIN.x * 2, backdrop.size.y)
		for index in range(ceili(backdrop.size.x / panel.x)):
			draw_texture_rect(Bamboo, Rect2(backdrop.position + Vector2(panel.x * index, 0), panel),
				false, Color(0.82, 0.88, 0.94))
	else:
		_draw_landmarks(distance)
	if biome == &"forest":
		_draw_forest_terrain(backdrop)
	else:
		for slab in terrain:
			_draw_slab(_to_backdrop(slab, backdrop), stone, rim)
	if biome == &"cave":
		for wall_x in [637, 748]:
			for mark_y in range(345, 462, 24):
				var wall_mark := Vector2(wall_x, mark_y)
				var inward := -7 if wall_x == 637 else 7
				draw_line(wall_mark, wall_mark + Vector2(inward, 6), Color("#adb8a6"), 2)
	for patch in ice:
		draw_rect(patch, Color("#86bbd1"))
		draw_line(patch.position, patch.position + Vector2(patch.size.x, 0), Color("#dcf3ff"), 2)
	_draw_weather()


## Slabs touching a room edge run on under the backdrop margin so the edge never shows.
func _to_backdrop(slab: Rect2, backdrop: Rect2) -> Rect2:
	var surface := slab
	if surface.position.x <= 0:
		surface = surface.expand(Vector2(backdrop.position.x, surface.position.y))
	if surface.end.x >= room_size.x:
		surface = surface.expand(Vector2(backdrop.end.x, surface.end.y))
	if surface.end.y >= room_size.y:
		surface = surface.expand(Vector2(surface.end.x, backdrop.end.y))
	if surface.position.y <= 0:
		surface = surface.expand(Vector2(surface.position.x, backdrop.position.y))
	return surface


func _is_wall(slab: Rect2) -> bool:
	return slab.size.y >= 200.0 and slab.size.y > slab.size.x * 2.0


## A side gets a rounded end when it lies inside the room and no slab at least as high meets it.
func _open_side(slab: Rect2, left: bool) -> bool:
	var edge := slab.position.x if left else slab.end.x
	if edge <= 0.0 or edge >= room_size.x:
		return false
	for other in terrain:
		if other == slab:
			continue
		var touches := absf((other.end.x if left else other.position.x) - edge) <= 2.0 \
			or (other.position.x < edge and other.end.x > edge)
		if touches and other.position.y <= slab.position.y + 1.0 and other.end.y > slab.position.y:
			return false
	return true


## Forest terrain from TerrainKit: fixed-scale tiles, never stretched (docs/reviews/terrain-kit).
## Lower slabs draw first so the end of a higher step sits in front of them.
func _draw_forest_terrain(backdrop: Rect2) -> void:
	var ordered := terrain.duplicate()
	ordered.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.position.y > b.position.y)
	for slab: Rect2 in ordered:
		var surface := _to_backdrop(slab, backdrop)
		if _is_wall(slab):
			TerrainKit.wall(self, surface, slab.position.y > 0.0)
		elif slab.position.y <= 0.0:
			TerrainKit.ceiling(self, surface, _open_side(slab, true), _open_side(slab, false))
		elif slab.size.y <= 30.0:
			TerrainKit.thin(self, surface, _open_side(slab, true), _open_side(slab, false))
		else:
			TerrainKit.ground(self, surface, _open_side(slab, true), _open_side(slab, false))


func _draw_drop_hint() -> void:
	var area := drop_hint
	for band in range(6):
		var step := area.size.y / 6.0
		draw_rect(Rect2(area.position.x, area.position.y + band * step, area.size.x, step),
			Color(0.62, 0.76, 0.8, 0.04 + band * 0.04))
	var water_y := area.end.y - 40.0
	draw_rect(Rect2(area.position.x, water_y, area.size.x, backdrop_bounds().end.y - water_y), Color(0.22, 0.48, 0.57, 0.72))
	for index in range(7):
		var length := 10.0 + (index % 3) * 6.0
		var x := area.position.x + fposmod(index * 37.0 + elapsed * 14.0, area.size.x - length)
		draw_line(Vector2(x, water_y + 6 + (index % 3) * 6), Vector2(x + length, water_y + 6 + (index % 3) * 6),
			Color(0.77, 0.87, 0.79, 0.5), 1)
	# Lá ngọc trôi ngang trên vực gợi hướng lướt.
	for index in range(4):
		var leaf := Vector2(area.position.x - 30 + fposmod(index * 83.0 + elapsed * 60.0, area.size.x + 60),
			area.position.y - 70 + index * 9 + sin(elapsed * 2.0 + index) * 4)
		draw_colored_polygon(PackedVector2Array([leaf, leaf + Vector2(9, -4), leaf + Vector2(17, 0), leaf + Vector2(8, 4)]),
			Color("#7dd8b9"))


func _draw_landmarks(distance: Color) -> void:
	if biome == &"temple":
		draw_circle(Vector2(765, 124), 42, Color("#dcd0b8"))
	var ridge := PackedVector2Array([Vector2(-64, 400), Vector2(0, 380), Vector2(110, 240),
		Vector2(200, 310), Vector2(372, 178), Vector2(490, 295), Vector2(615, 210),
		Vector2(750, 285), Vector2(906, 197), Vector2(1024, 250), Vector2(1024, 580), Vector2(-64, 580)])
	if biome == &"cave":
		ridge = PackedVector2Array([Vector2(-64, -48), Vector2(1024, -48), Vector2(1024, 148),
			Vector2(842, 105), Vector2(686, 171), Vector2(536, 124), Vector2(390, 202),
			Vector2(279, 125), Vector2(120, 188), Vector2(-64, 113)])
	draw_colored_polygon(ridge, distance)
	if biome == &"village" or biome == &"temple":
		for x in [170, 445, 711]:
			draw_rect(Rect2(x, 287, 145, 143), distance.darkened(0.18))
			draw_colored_polygon(PackedVector2Array([Vector2(x - 20, 290), Vector2(x + 14, 257),
				Vector2(x + 129, 257), Vector2(x + 167, 290)]), distance.darkened(0.32))
			for window in [x + 24, x + 87]:
				draw_rect(Rect2(window, 312, 26, 36), distance.lightened(0.13))


func _draw_slab(slab: Rect2, stone: Color, rim: Color) -> void:
	draw_rect(slab, stone)
	draw_rect(Rect2(slab.position, Vector2(slab.size.x, 5)), rim)
	for row in range(14, int(slab.size.y), 17):
		var line_start := slab.position + Vector2(1, row)
		draw_line(line_start, line_start + Vector2(slab.size.x - 2, 0), stone.darkened(0.2))
		for column in range(14 + (row % 3) * 8, int(slab.size.x), 32):
			var joint := slab.position + Vector2(column, row)
			draw_line(joint, joint - Vector2(0, 9), stone.darkened(0.16))


func _draw_weather() -> void:
	match biome:
		&"forest":
			if drop_hint.has_area():
				_draw_drop_hint()
			if water_zone.has_area():
				var water_y := water_surface()
				draw_rect(Rect2(water_zone.position.x, water_y, water_zone.size.x, backdrop_bounds().end.y - water_y),
					Color(0.22, 0.48, 0.57, 0.78))
			for index in range(ceili(24 * room_size.x / SCREEN.x)):
				var drop := Vector2(fposmod(index * 101.0 - elapsed * 100.0, room_size.x),
					fposmod(index * 67.0 + elapsed * 410.0, 520.0))
				draw_line(drop, drop + Vector2(-5, 12), Color(0.72, 0.87, 0.95, 0.3))
		&"snow":
			for index in range(26):
				var flake := Vector2(fposmod(index * 113.0 + elapsed * 50.0, 960.0),
					fposmod(index * 61.0 + elapsed * 38.0, 540.0))
				draw_circle(flake, 1.6, Color(0.95, 0.98, 1.0, 0.55))
		&"desert":
			draw_rect(weather_zone, Color(0.9, 0.68, 0.35, 0.11))
			var direction := 1.0 if fposmod(elapsed, 6.0) < 3.0 else -1.0
			for index in range(22):
				var grain := Vector2(fposmod(index * 83.0 + direction * elapsed * 125.0, 960.0), 110 + index * 16)
				draw_line(grain, grain + Vector2(-17 * direction, 1), Color(0.96, 0.78, 0.55, 0.35))
