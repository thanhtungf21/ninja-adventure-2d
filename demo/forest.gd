extends Node2D

const Ninja := preload("res://demo/ninja.gd")
const Hud := preload("res://demo/hud.gd")
const GROUND_Y := 416.0
const START_X := 110.0
const GAP_START := 850.0
const GAP_END := 1062.0
const EXIT_X := 1375.0
const WORLD_WIDTH := 1540
const VIEW_WIDTH := 960
const INK := Color("#142738")
const MINT := Color("#89e8ca")
const GOLD := Color("#ffd79b")

const TERRAIN: Array[Rect2] = [
	Rect2(0, GROUND_Y, GAP_START, 144),
	Rect2(GAP_END, GROUND_Y, WORLD_WIDTH - GAP_END, 144),
	Rect2(289, 376, 110, 21),
	Rect2(445, 349, 92, 21),
]

enum BeetlePhase { PATROL, WINDUP, CHARGE, RECOVER, DEFEATED }

var ninja: Ninja
var hud: Hud
var camera: Camera2D
var beetle_phase := BeetlePhase.PATROL
var beetle_x := 650.0
var beetle_direction := 1.0
var beetle_health := 2
var beetle_timer := 0.0
var beetle_flash := 0.0
var shard := Vector2.ZERO
var elapsed := 0.0


func _ready() -> void:
	for piece in TERRAIN:
		var body := StaticBody2D.new()
		var collider := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = piece.size
		collider.shape = shape
		body.position = piece.get_center()
		body.add_child(collider)
		add_child(body)

	ninja = Ninja.new()
	ninja.position = Vector2(START_X, GROUND_Y)
	add_child(ninja)
	camera = Camera2D.new()
	camera.position = Vector2(VIEW_WIDTH / 2.0, 270)
	add_child(camera)
	var overlay := CanvasLayer.new()
	add_child(overlay)
	hud = Hud.new()
	overlay.add_child(hud)
	update_hud()


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
		return
	elapsed += delta
	if not ninja.finished:
		update_beetle(delta)
		if beetle_phase == BeetlePhase.DEFEATED and not ninja.dash_unlocked:
			if ninja.position.distance_to(shard) < 40.0:
				ninja.dash_unlocked = true
		if ninja.position.y > 590.0 or ninja.health <= 0:
			reset_ninja()
		ninja.position.x = clampf(ninja.position.x, 15.0, WORLD_WIDTH - 16.0)
		if ninja.dash_unlocked and ninja.position.x >= EXIT_X and ninja.is_on_floor():
			ninja.finished = true
			ninja.velocity = Vector2.ZERO

	camera.position.x = clampf(ninja.position.x, VIEW_WIDTH / 2.0, WORLD_WIDTH - VIEW_WIDTH / 2.0)
	update_hud()
	queue_redraw()


func reset_ninja() -> void:
	var checkpoint_x := 764.0 if ninja.dash_unlocked else START_X
	ninja.position = Vector2(checkpoint_x, GROUND_Y - 3.0)
	ninja.velocity = Vector2.ZERO
	ninja.facing = 1.0
	ninja.health = Ninja.MAX_HEALTH
	ninja.hurt_time = 0.0
	ninja.dash_left = 0.0
	ninja.dash_cooldown = 0.0
	ninja.swing = 0.0
	ninja.reset_physics_interpolation()
	if not ninja.dash_unlocked:
		beetle_phase = BeetlePhase.PATROL
		beetle_health = 2
		beetle_x = 650.0
		beetle_direction = 1.0
		beetle_flash = 0.0


func update_beetle(delta: float) -> void:
	if beetle_phase == BeetlePhase.DEFEATED:
		return

	beetle_timer -= delta
	beetle_flash = maxf(0.0, beetle_flash - delta)
	var offset := ninja.position - Vector2(beetle_x, GROUND_Y)
	if ninja.can_hit(Vector2(beetle_x, GROUND_Y)):
		ninja.swing_hit = true
		beetle_health -= 1
		if beetle_health == 0:
			beetle_phase = BeetlePhase.DEFEATED
			shard = Vector2(beetle_x, GROUND_Y - 14)
			return
		beetle_flash = 0.18
		beetle_phase = BeetlePhase.RECOVER
		beetle_timer = 0.38

	match beetle_phase:
		BeetlePhase.PATROL:
			if absf(offset.x) < 113.0 and absf(offset.y) < 74.0:
				beetle_direction = 1.0 if offset.x >= 0.0 else -1.0
				beetle_phase = BeetlePhase.WINDUP
				beetle_timer = 0.52
			else:
				beetle_x += beetle_direction * 57.0 * delta
				if beetle_x < 610.0 or beetle_x > 751.0:
					beetle_direction *= -1.0
		BeetlePhase.WINDUP:
			if beetle_timer <= 0.0:
				beetle_phase = BeetlePhase.CHARGE
				beetle_timer = 0.36
		BeetlePhase.CHARGE:
			beetle_x = clampf(beetle_x + beetle_direction * 308.0 * delta, 558.0, 789.0)
			if absf(ninja.position.x - beetle_x) < 36.0 and absf(offset.y) < 31.0:
				ninja.take_damage()
			if beetle_timer <= 0.0:
				beetle_phase = BeetlePhase.RECOVER
				beetle_timer = 0.45
		BeetlePhase.RECOVER:
			if beetle_timer <= 0.0:
				beetle_phase = BeetlePhase.PATROL


func update_hud() -> void:
	var objective := "Tiến về phía trước và đánh bại Bọ Vỏ Cây."
	var skill := "Lướt Gió: Đang khóa"
	if beetle_phase == BeetlePhase.DEFEATED:
		objective = "Tiến lại gần để nhặt Mảnh Vỏ Cây."
	if ninja.dash_unlocked:
		objective = "Chạy tới mép vực, nhảy rồi nhấn K giữa không trung."
		skill = "Lướt Gió: Sẵn sàng" if ninja.dash_cooldown == 0.0 else "Lướt Gió: Đang hồi"
		if ninja.position.x > GAP_END:
			objective = "Đi tới cổng rừng."
	hud.refresh(ninja.health, objective, skill, ninja.finished)


func _draw() -> void:
	if camera == null:
		return
	var left := camera.position.x - VIEW_WIDTH / 2.0
	draw_forest(left)
	for piece in TERRAIN:
		draw_terrain(piece)
	draw_sign(801.0)
	draw_gate()
	if beetle_phase != BeetlePhase.DEFEATED:
		draw_beetle()
	elif not ninja.dash_unlocked:
		draw_shard()


func draw_forest(left: float) -> void:
	var sky := Color("#20364d")
	var haze := Color("#82b6a5")
	for band in range(36):
		var y := band * 15.0
		draw_rect(Rect2(left - 2, y, VIEW_WIDTH + 4, 16), sky.lerp(haze, float(band) / 35.0))
	draw_circle(Vector2(left * 0.83 + 741, 153), 56, Color("#b9cdb0"))
	draw_circle(Vector2(left * 0.83 + 741, 153), 45, Color("#e8d7ab"))

	for index in range(8):
		var x := index * 257.0 + left * 0.73 - 170.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, 396), Vector2(x + 133, 238 + (index % 3) * 24),
			Vector2(x + 204, 293), Vector2(x + 280, 396)
		]), Color("#526e7c"))
	for layer in range(2):
		var parallax := 0.48 - layer * 0.22
		var pine := Color("#3b626b").lerp(Color("#274954"), float(layer))
		for index in range(16):
			var x := index * 126.0 + left * parallax - 110.0 + layer * 44.0
			var height := 95.0 + ((index * 71 + layer * 17) % 148)
			draw_pine(Vector2(x, 422 - (index % 3) * 9), height, pine)

	draw_rect(Rect2(GAP_START, 463, GAP_END - GAP_START, 77), Color("#233c50"))
	for index in range(12):
		var space := GAP_END - GAP_START - 54.0
		var x := GAP_START + fposmod(index * 43.0 + elapsed * 28.0, space)
		var y := 473.0 + (index * 11 % 71)
		draw_line(Vector2(x, y), Vector2(x + 27 + index % 4 * 5, y), Color("#59938e"), 2)

	for index in range(22):
		var x := fposmod(index * 123.0 + elapsed * (7 + index % 6), WORLD_WIDTH)
		var y := 119.0 + index * 39 % 263 + sin(elapsed + index) * 5.0
		draw_circle(Vector2(x, y), 1.0 + index % 3 * 0.4, Color(0.87, 0.97, 0.76, 0.36))


func draw_pine(base: Vector2, height: float, color: Color) -> void:
	draw_rect(Rect2(base.x - 3, base.y - height * 0.82, 6, height * 0.82), color)
	for branch in range(3):
		var point := base - Vector2(0, height * (1.0 - branch * 0.22))
		var width := height * (0.11 + branch * 0.06)
		draw_colored_polygon(PackedVector2Array([
			point, point + Vector2(-width, height * 0.48), point + Vector2(width, height * 0.48)
		]), color)


func draw_terrain(piece: Rect2) -> void:
	draw_rect(piece, Color("#1b303f"))
	draw_rect(Rect2(piece.position, Vector2(piece.size.x, 7)), Color("#5a9a79"))
	draw_line(piece.position, Vector2(piece.end.x, piece.position.y), Color("#a3cca0"), 2)
	for index in range(1, int(piece.size.x / 24.0) + 1):
		var x := piece.position.x + index * 22
		var y := piece.position.y
		draw_line(Vector2(x, y + 10), Vector2(x + index % 5, y + 13 + index % 4), Color("#304d53"), 2)
		if index % 3 != 0:
			draw_line(Vector2(x, y - 1), Vector2(x - 4, y - 5 - index % 5), Color("#81b58f"), 2)


func draw_sign(x: float) -> void:
	draw_rect(Rect2(x - 3, GROUND_Y - 39, 6, 39), Color("#3c363f"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(x - 22, 366), Vector2(x + 16, 366), Vector2(x + 25, 376),
		Vector2(x + 16, 386), Vector2(x - 22, 386)
	]), Color("#b88f6d"))
	draw_line(Vector2(x - 11, 376), Vector2(x + 16, 376), INK, 2)


func draw_gate() -> void:
	var center := Vector2(EXIT_X, GROUND_Y - 52)
	draw_rect(Rect2(center + Vector2(-30, -24), Vector2(9, 76)), INK)
	draw_rect(Rect2(center + Vector2(21, -24), Vector2(9, 76)), INK)
	draw_rect(Rect2(center + Vector2(-41, -31), Vector2(82, 10)), INK)
	draw_rect(Rect2(center + Vector2(-35, -28), Vector2(70, 3)), MINT)
	draw_rect(Rect2(center + Vector2(-20, -10), Vector2(40, 62)), Color(0.53, 0.91, 0.79, 0.23))
	draw_circle(center + Vector2(0, 10), 8 + sin(elapsed * 3.0) * 2.0, MINT)


func draw_beetle() -> void:
	var base := Vector2(beetle_x, GROUND_Y)
	var warning := beetle_phase == BeetlePhase.WINDUP
	var shell := Color("#d18086") if warning else Color("#a87586")
	if beetle_flash > 0.0:
		shell = Color.WHITE
	for leg in range(3):
		var x := (leg - 1) * 13.0
		var stride := sin(elapsed * 17.0 + leg) * 4.0
		draw_line(base + Vector2(x, -11), base + Vector2(x + stride, -1), INK, 5)
	draw_circle(base + Vector2(-4, -17), 19, INK)
	draw_circle(base + Vector2(-4, -19), 15, shell)
	draw_line(base + Vector2(-16, -22), base + Vector2(7, -22), Color("#f2b392"), 2)
	draw_circle(base + Vector2(beetle_direction * 16, -12), 10, INK)
	draw_circle(base + Vector2(beetle_direction * 19, -15), 2.8, GOLD)
	for index in range(2):
		var color := GOLD if index < beetle_health else INK
		draw_rect(Rect2(base + Vector2(-10 + index * 11, -44), Vector2(8, 4)), color)
	if warning:
		draw_line(base + Vector2(0, -69), base + Vector2(0, -59), GOLD, 3, true)
		draw_circle(base + Vector2(0, -54), 2, GOLD)


func draw_shard() -> void:
	var center := shard + Vector2(0, sin(elapsed * 5.0) * 5.0)
	draw_circle(center, 19, Color(1.0, 0.84, 0.61, 0.18))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0, -12), center + Vector2(8, -1),
		center + Vector2(0, 9), center + Vector2(-8, -1)
	]), GOLD)
