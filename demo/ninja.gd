extends CharacterBody2D

const SPEED := 245.0
const JUMP_SPEED := 420.0
const GRAVITY := 1180.0
const DASH_SPEED := 650.0
const MAX_HEALTH := 3
const INK := Color("#162136")
const CLOTH := Color("#78dfd6")
const SCARF := Color("#f2ac79")

var health := MAX_HEALTH
var facing := 1.0
var attack_direction := 1.0
var swing := 0.0
var swing_hit := false
var dash_unlocked := false
var dash_cooldown := 0.0
var dash_left := 0.0
var hurt_time := 0.0
var finished := false
var stride := 0.0


func _ready() -> void:
	process_physics_priority = -5
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(24, 38)
	collision.shape = shape
	collision.position.y = -19
	add_child(collision)


func _physics_process(delta: float) -> void:
	if finished:
		return

	swing = maxf(0.0, swing - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	dash_left = maxf(0.0, dash_left - delta)
	hurt_time = maxf(0.0, hurt_time - delta)
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0 and dash_left == 0.0:
		facing = signf(direction)
	if Input.is_action_just_pressed("attack") and swing == 0.0 and dash_left == 0.0:
		attack_direction = facing
		swing = 0.28
		swing_hit = false

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -JUMP_SPEED
	elif not is_on_floor():
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("dash") and dash_unlocked and dash_cooldown == 0.0:
		dash_left = 0.24
		dash_cooldown = 0.80
		velocity.y = 0.0
		swing = 0.0

	if dash_left > 0.0:
		velocity = Vector2(facing * DASH_SPEED, 0.0)
	else:
		velocity.x = move_toward(velocity.x, direction * SPEED, 1800.0 * delta)

	move_and_slide()
	if is_on_wall() and dash_left > 0.0:
		dash_left = 0.0

	stride += absf(velocity.x) * delta * 0.06
	queue_redraw()


func take_damage() -> void:
	if hurt_time == 0.0 and dash_left == 0.0 and not finished:
		health -= 1
		hurt_time = 1.0


func can_hit(target: Vector2) -> bool:
	if swing_hit or swing < 0.10 or swing > 0.23:
		return false
	var offset := target - position
	return absf(offset.y) < 38.0 and absf(offset.x) < 68.0 and offset.x * attack_direction >= -8.0


func _draw() -> void:
	if hurt_time > 0.0 and int(hurt_time * 16) % 2 == 0:
		return

	if dash_left > 0.0:
		for index in range(1, 5):
			var trail_width := float(index) * 14.0
			var trail_position := Vector2(-facing * trail_width, -25 + index * 3)
			draw_line(trail_position, trail_position + Vector2(-facing * 18, 0), Color(0.47, 0.88, 0.84, 0.5 / index), 3)

	var step := sin(stride) * 7.0 if is_on_floor() and absf(velocity.x) > 10.0 else 0.0
	draw_line(Vector2(-5, -13), Vector2(-5 + step, -1), INK, 7)
	draw_line(Vector2(5, -13), Vector2(5 - step, -1), INK, 7)
	draw_rect(Rect2(-11, -28, 22, 16), INK)
	draw_rect(Rect2(-8, -24, 16, 4), CLOTH)
	draw_circle(Vector2(0, -34), 11, INK)
	draw_rect(Rect2(-7, -37, 14, 5), CLOTH)
	draw_rect(Rect2(facing * 4 - 1, -36, 3, 3), INK)
	draw_line(Vector2(-facing * 8, -29), Vector2(-facing * (18 + absf(step)), -26), SCARF, 4)
	draw_line(Vector2(facing * 8, -20), Vector2(facing * 18, -14), INK, 5)

	if swing > 0.0:
		draw_set_transform(Vector2(0, -21), 0.0, Vector2(attack_direction, 1))
		draw_arc(Vector2.ZERO, 49.0, -0.82, 0.73, 20, Color("#fff4ca"), 6.0, true)
		draw_arc(Vector2.ZERO, 56.0, -0.60, 0.48, 18, SCARF, 2.0, true)
		draw_set_transform(Vector2.ZERO)
