extends RefCounted
## River-specific locomotion. The level supplies the surface, bed and climbable bank tops.

enum Mode { DRY, WATER_RUN, SWIM, WALL_RUN }

const WATER_RUN_SPEED := 365.0
const WATER_RUN_TIME := 1.0
const SWIM_SPEED := 145.0
const SURFACE_DEPTH := 29.0
const SWIM_EXIT_DEPTH := 37.0
const BANK_REACH := 16.0
const WALL_SPEED := 220.0
const WALL_TIME := 0.85

## Unlocks water running and wall running. Ordinary swimming is always available in a river.
var enabled := false
var water := Rect2()
var bank_top := 0.0
var mode := Mode.DRY
var time_left := 0.0
var launch_lock := 0.0
var direction := 1.0
var wall_available := true
var auto_climb := false


func reset() -> void:
	mode = Mode.DRY
	time_left = 0.0
	launch_lock = 0.0
	direction = 1.0
	wall_available = true
	auto_climb = false


## Returns true while swimming, surface running, climbing or launching out of those modes.
func step(body: CharacterBody2D, across: float, vertical: float, jump: bool, walk_speed: float, delta: float) -> bool:
	launch_lock = maxf(0.0, launch_lock - delta)
	if water.size == Vector2.ZERO:
		return false
	time_left = maxf(0.0, time_left - delta)
	var side := _bank_side(body.position)
	if side == 0.0:
		wall_available = true

	if mode != Mode.WALL_RUN and wall_available and side != 0.0 and launch_lock <= 0.0:
		var can_exit_water := mode == Mode.SWIM and body.position.y <= water.position.y + SWIM_EXIT_DEPTH
		var jump_to_climb := jump and (enabled or can_exit_water)
		var run_up_wall := enabled and body.is_on_wall() and vertical < 0.0 and across * side > 0.1
		if jump_to_climb or run_up_wall:
			mode = Mode.WALL_RUN
			time_left = WALL_TIME
			direction = side
			wall_available = false
			auto_climb = jump_to_climb
			jump = false

	match mode:
		Mode.WATER_RUN:
			if time_left <= 0.0 or across * direction <= 0.1 or vertical > 0.0:
				mode = Mode.SWIM
				body.velocity.y = 55.0
			elif _at_bank(body, direction):
				_launch(body, Vector2(direction * walk_speed, -455.0), 0.24)
			else:
				body.velocity = Vector2(direction * WATER_RUN_SPEED, 0.0)
		Mode.SWIM:
			_swim(body, across, vertical, jump, delta)
		Mode.WALL_RUN:
			if jump:
				_launch(body, Vector2(-direction * 285.0, -390.0), 0.18)
			elif body.position.y <= bank_top - 3.0:
				_launch(body, Vector2(direction * walk_speed, -245.0), 0.14)
			elif time_left <= 0.0 or (not auto_climb and (across * direction <= 0.1 or vertical >= 0.0)):
				mode = Mode.SWIM if body.position.y >= water.position.y else Mode.DRY
				body.velocity = Vector2.ZERO
			else:
				body.velocity = Vector2(direction * 35.0, -WALL_SPEED)
		_:
			return false
	return true


func after_move(body: CharacterBody2D, across: float, vertical: float, was_dashing: bool) -> void:
	if water.size == Vector2.ZERO or mode != Mode.DRY or was_dashing or launch_lock > 0.0:
		return
	if body.position.y < water.position.y or not _inside_channel(body.position.x):
		return
	if enabled and absf(across) > 0.1 and vertical <= 0.0:
		direction = signf(across)
		body.position.y = water.position.y
		body.velocity = Vector2(direction * WATER_RUN_SPEED, 0.0)
		mode = Mode.WATER_RUN
		time_left = WATER_RUN_TIME
	else:
		mode = Mode.SWIM


func _swim(body: CharacterBody2D, across: float, vertical: float, jump: bool, delta: float) -> void:
	var depth := water.position.y + SURFACE_DEPTH
	var target_y := vertical * 105.0
	if vertical == 0.0:
		target_y = clampf((depth - body.position.y) * 4.0, -65.0, 80.0)
	if jump:
		target_y = -145.0
	body.velocity.x = move_toward(body.velocity.x, across * SWIM_SPEED, 1050.0 * delta)
	body.velocity.y = move_toward(body.velocity.y, target_y, 1200.0 * delta)
	if body.velocity.y < 0.0:
		body.velocity.y = minf(0.0, maxf(body.velocity.y, (depth - body.position.y) / delta))


func _launch(body: CharacterBody2D, impulse: Vector2, lock_time: float) -> void:
	mode = Mode.DRY
	body.velocity = impulse
	launch_lock = lock_time


func _inside_channel(x: float) -> bool:
	return x > water.position.x and x < water.end.x


func _at_bank(body: CharacterBody2D, side: float) -> bool:
	var edge := water.end.x if side > 0.0 else water.position.x
	return absf(body.position.x - edge) <= BANK_REACH


func _bank_side(position: Vector2) -> float:
	if position.y < bank_top or position.y > water.end.y or not _inside_channel(position.x):
		return 0.0
	if position.x - water.position.x <= BANK_REACH:
		return -1.0
	if water.end.x - position.x <= BANK_REACH:
		return 1.0
	return 0.0
