extends Node2D

const Runner := preload("res://art/concepts/mobility/runner.gd")
const ForestArt := preload("res://art/forest_art.gd")
const BACKDROP := preload("res://art/bamboo_backdrop.png")

const START := Vector2(125, 384)
const RIVER := Rect2(330, 412, 280, 118)
const WALL := Rect2(778, 244, 92, 140)
const TERRAIN: Array[Rect2] = [
	Rect2(0, 384, 330, 156), Rect2(610, 384, 350, 156), WALL,
	Rect2(-36, 0, 36, 540), Rect2(960, 0, 36, 540),
]
const INK := Color("#142732")
const MOSS := Color("#a4b572")
const FOAM := Color("#c7e5ca")

var baseline := false
var player: CharacterBody2D
var foreground := Node2D.new()
var elapsed := 0.0
var resets := 0


func _ready() -> void:
	for area in TERRAIN:
		_add_solid(area)
	if baseline:
		player = Ninja.new()
	else:
		_add_solid(Rect2(RIVER.position.x, RIVER.end.y, RIVER.size.x, 30))
		var runner := Runner.new()
		runner.river = RIVER
		runner.climb_wall = WALL
		player = runner
	player.position = START
	add_child(player)
	foreground.draw.connect(_draw_foreground.bind(foreground))
	add_child(foreground)


func reset_player(at := START) -> void:
	resets += 1
	if baseline:
		player.respawn(at)
	else:
		player.place(at)


func _physics_process(delta: float) -> void:
	elapsed += delta
	if Input.is_action_just_pressed("restart") or player.position.y > 550.0:
		reset_player()


func _process(_delta: float) -> void:
	queue_redraw()
	foreground.queue_redraw()


func _add_solid(area: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = area.get_center()
	body.collision_layer = Layers.WORLD
	body.collision_mask = 0
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = area.size
	collider.shape = shape
	body.add_child(collider)
	add_child(body)


func _draw() -> void:
	draw_texture_rect(BACKDROP, Rect2(-125, -20, 1210, 595), false)
	ForestArt.tree(self, Vector2(-76, 413), 370)
	ForestArt.boulders(self, Vector2(238, 389), 116, Color("#849c91"))
	ForestArt.boulders(self, Vector2(687, 388), 78, Color("#8fa69a"))
	ForestArt.checkpoint(self, Vector2(115, 384), false, elapsed)

	_draw_tiles(Rect2(RIVER.position, Vector2(RIVER.size.x, 128)), ForestArt.RIVER_BED, 1.0)
	for area in TERRAIN.slice(0, 3):
		_draw_tiles(area, Rect2(640, 1146, 360, 56), 0.83)
		var lip := Rect2(area.position, Vector2(area.size.x, 15))
		_draw_tiles(lip, Rect2(32, 579, 460, 27), 0.64)
		draw_line(area.position, area.position + Vector2(area.size.x, 0), MOSS, 2.0)

	if not baseline:
		for side in [WALL.position.x, WALL.end.x]:
			for y in range(270, 365, 24):
				var at := Vector2(side, y)
				draw_polyline(PackedVector2Array([at + Vector2(-4, 3), at + Vector2(0, -2), at + Vector2(4, 3)]), FOAM, 2.0)


func _draw_tiles(area: Rect2, source: Rect2, scale: float) -> void:
	var tile := source.size * scale
	var y := area.position.y
	while y < area.end.y:
		var height := minf(tile.y, area.end.y - y)
		var x := area.position.x
		while x < area.end.x:
			var size := Vector2(minf(tile.x, area.end.x - x), height)
			draw_texture_rect_region(ForestArt.REFERENCE, Rect2(Vector2(x, y), size), Rect2(source.position, size / scale))
			x += size.x
		y += height


func _draw_foreground(canvas: Node2D) -> void:
	canvas.draw_rect(RIVER, Color(0.13, 0.42, 0.50, 0.23))
	canvas.draw_line(RIVER.position, RIVER.position + Vector2(RIVER.size.x, 0), Color("#9ac9b9"), 2.0)
	for i in range(15):
		var length := 10.0 + (i % 4) * 7.0
		var x := RIVER.position.x + fposmod(i * 41.0 + elapsed * 13.0, RIVER.size.x - length)
		var y := RIVER.position.y + 6.0 + i * 13 % 100
		canvas.draw_rect(Rect2(roundf(x), y, length, 1.0), Color(FOAM, 0.42))

	var label := "Di chuyển hiện tại"
	if not baseline:
		var runner := player as Runner
		match runner.mode:
			Runner.Mode.WATER_RUN:
				label = "Chạy trên nước"
				ForestArt.wake(canvas, runner.position, RIVER.position.y, runner.facing, false, elapsed)
			Runner.Mode.SWIM:
				label = "Lặn" if runner.position.y >= RIVER.position.y + 49.0 else "Bơi"
				ForestArt.wake(canvas, runner.position, RIVER.position.y, runner.facing, true, elapsed)
			Runner.Mode.WALL_RUN:
				label = "Chạy lên vách"
			_:
				label = "Di chuyển"
	_label(canvas, Vector2(25, 23), label, 19)
	if not baseline:
		_label(canvas, Vector2(25, 59), "A / D   Di chuyển     W / S   Nổi / lặn     Giữ W + hướng vào vách   Chạy vách     Space   Nhảy     R   Về đèn", 15)


func _label(canvas: Node2D, at: Vector2, text: String, size: int) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	canvas.draw_rect(Rect2(at, Vector2(width + 22.0, size + 14.0)), Color(INK, 0.92))
	canvas.draw_string(font, at + Vector2(11.0, size + 3.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, Color("#e2ead4"))
