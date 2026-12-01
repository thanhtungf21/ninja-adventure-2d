extends CharacterBody2D

signal mode_changed

enum Mode { LAND, WATER_RUN, SWIM, WALL_RUN }

const ActorArt := preload("res://art/actor_art.gd")
const WALK_SPEED := 215.0
const WATER_SPEED := 365.0
const WATER_TIME := 1.0
const WALL_SPEED := 220.0
const WALL_TIME := 0.85
const HALF_WIDTH := 11.0

var river: Rect2
var climb_wall: Rect2
var mode := Mode.LAND
var facing := 1.0
var stride := 0.0
var mode_left := 0.0
var wall_side := 0.0
var air_control_lock := 0.0
var wall_available := true
var equipment := Equipment.new()
var visual := Node2D.new()


func _ready() -> void:
	collision_layer = Layers.PLAYER_BODY
	collision_mask = Layers.WORLD
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(HALF_WIDTH * 2.0, 40)
	collider.shape = shape
	collider.position.y = -20.0
	add_child(collider)
	add_child(equipment)
	add_child(visual)
	visual.draw.connect(_draw_runner)


func place(at: Vector2) -> void:
	position = at
	velocity = Vector2.ZERO
	facing = 1.0
	air_control_lock = 0.0
	wall_available = true
	_set_mode(Mode.LAND)
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	var across := Input.get_axis("move_left", "move_right")
	var vertical := Input.get_axis("menu_up", "crouch")
	var jump := Input.is_action_just_pressed("jump")
	mode_left = maxf(0.0, mode_left - delta)
	air_control_lock = maxf(0.0, air_control_lock - delta)

	match mode:
		Mode.LAND:
			_move_on_land(across, vertical, jump, delta)
		Mode.WATER_RUN:
			_run_on_water(across, vertical)
		Mode.SWIM:
			_swim(across, vertical, jump, delta)
		Mode.WALL_RUN:
			_run_up_wall(across, vertical, jump)

	var old_velocity := velocity
	move_and_slide()
	if mode == Mode.LAND and old_velocity.y >= 0.0 and position.y >= river.position.y and _in_river():
		var fast_entry := absf(old_velocity.x) >= WALK_SPEED * 0.8 and absf(across) > 0.1
		if fast_entry and vertical <= 0.0:
			position.y = river.position.y
			_set_mode(Mode.WATER_RUN, WATER_TIME)
		else:
			_set_mode(Mode.SWIM)

	stride += (absf(velocity.x) + absf(velocity.y)) * delta * 0.06
	visual.rotation = -wall_side * PI / 2.0 if mode == Mode.WALL_RUN else 0.0
	visual.queue_redraw()


func _move_on_land(across: float, vertical: float, jump: bool, delta: float) -> void:
	if is_on_floor():
		wall_available = true
	var side := _climb_side()
	if wall_available and side != 0.0 and across * side > 0.1 and vertical < 0.0:
		wall_available = false
		wall_side = side
		_set_mode(Mode.WALL_RUN, WALL_TIME)
		_run_up_wall(across, vertical, jump)
		return

	if air_control_lock <= 0.0:
		_face_input(across)
		velocity.x = move_toward(velocity.x, across * WALK_SPEED, 1800.0 * delta)
	velocity.y = minf(velocity.y + 1180.0 * delta, 620.0)
	if jump and is_on_floor():
		velocity.y = -425.0


func _run_on_water(across: float, vertical: float) -> void:
	if mode_left <= 0.0 or across * facing <= 0.1 or vertical > 0.0:
		_set_mode(Mode.SWIM)
		velocity.y = 55.0
		return
	if _at_bank(facing):
		_leave_water(facing)
		return
	velocity = Vector2(facing * WATER_SPEED, 0.0)


func _swim(across: float, vertical: float, jump: bool, delta: float) -> void:
	_face_input(across)
	if jump and across != 0.0 and _at_bank(signf(across)) and position.y <= river.position.y + 37.0:
		_leave_water(signf(across))
		return
	var surface_depth := river.position.y + 29.0
	var target_y := vertical * 105.0
	if vertical == 0.0:
		target_y = clampf((surface_depth - position.y) * 4.0, -65.0, 80.0)
	if jump:
		target_y = -145.0
	velocity.x = move_toward(velocity.x, across * 145.0, 1050.0 * delta)
	velocity.y = move_toward(velocity.y, target_y, 1200.0 * delta)
	if velocity.y < 0.0:
		velocity.y = maxf(velocity.y, (surface_depth - position.y) / delta)


func _leave_water(direction: float) -> void:
	_set_mode(Mode.LAND)
	velocity = Vector2(direction * WALK_SPEED, -360.0)
	air_control_lock = 0.15


func _run_up_wall(across: float, vertical: float, jump: bool) -> void:
	if jump:
		_set_mode(Mode.LAND)
		facing = -wall_side
		velocity = Vector2(facing * 285.0, -390.0)
		air_control_lock = 0.18
	elif position.y <= climb_wall.position.y - 3.0:
		_set_mode(Mode.LAND)
		velocity = Vector2(wall_side * WALK_SPEED, -245.0)
		air_control_lock = 0.14
	elif mode_left <= 0.0 or across * wall_side <= 0.1 or vertical >= 0.0:
		_set_mode(Mode.LAND)
		velocity = Vector2.ZERO
	else:
		velocity = Vector2(wall_side * 35.0, -WALL_SPEED)


func _in_river() -> bool:
	return position.x > river.position.x and position.x < river.end.x


func _at_bank(side: float) -> bool:
	var edge := river.end.x if side > 0.0 else river.position.x
	return absf(position.x - edge) <= HALF_WIDTH + 3.0


func _climb_side() -> float:
	if not is_on_wall() or position.y < climb_wall.position.y:
		return 0.0
	var side := -get_wall_normal().x
	var edge := climb_wall.position.x if side > 0.0 else climb_wall.end.x
	return side if absf(position.x - edge) <= HALF_WIDTH + 3.0 else 0.0


func _face_input(across: float) -> void:
	if across != 0.0:
		facing = signf(across)


func _set_mode(value: Mode, seconds := 0.0) -> void:
	mode_left = seconds
	if mode != value:
		mode = value
		mode_changed.emit()


func _draw_runner() -> void:
	var pose := &"idle"
	if mode == Mode.SWIM:
		pose = &"dash"
	elif mode == Mode.WALL_RUN:
		pose = &"run"
	elif mode == Mode.WATER_RUN or is_on_floor() and absf(velocity.x) > 10.0:
		pose = &"run"
	elif not is_on_floor():
		pose = &"jump" if velocity.y < 0.0 else &"fall"
	ActorArt.ninja(visual, null, facing, pose, stride, equipment, false, 1.72)
