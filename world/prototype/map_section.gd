@tool
extends Node2D

const ForestArt := preload("res://art/forest_art.gd")
const Bamboo := preload("res://art/bamboo_backdrop.png")
const BACKDROP_BOUNDS := Rect2(-64, -48, 1088, 628)

@export var title := ""
@export var biome: StringName
@export var terrain: Array[Rect2] = []:
	set(value):
		terrain = value
		queue_redraw()
@export var ice: Array[Rect2] = []
@export var wall_jump_zone := Rect2()
@export var weather_zone := Rect2()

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

	draw_rect(BACKDROP_BOUNDS, sky)
	if biome == &"forest":
		draw_texture_rect(Bamboo, BACKDROP_BOUNDS, false, Color(0.82, 0.88, 0.94))
	else:
		_draw_landmarks(distance)
	for slab in terrain:
		var surface := slab
		if surface.position.x <= 0:
			surface = surface.expand(Vector2(BACKDROP_BOUNDS.position.x, surface.position.y))
		if surface.end.x >= 960:
			surface = surface.expand(Vector2(BACKDROP_BOUNDS.end.x, surface.end.y))
		if surface.end.y >= 540:
			surface = surface.expand(Vector2(surface.end.x, BACKDROP_BOUNDS.end.y))
		if biome == &"forest":
			ForestArt.shelf(self, surface)
		else:
			_draw_slab(surface, stone, rim)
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
			var water_y := 439.0 if water_is_high() else 486.0
			draw_rect(Rect2(444, water_y, 240, BACKDROP_BOUNDS.end.y - water_y), Color(0.22, 0.48, 0.57, 0.78))
			for index in range(24):
				var drop := Vector2(fposmod(index * 101.0 - elapsed * 100.0, 960.0),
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
