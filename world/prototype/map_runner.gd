extends CharacterBody2D

const ActorArt := preload("res://art/actor_art.gd")
const ForestMotion := preload("res://art/forest_ninja_motion.gd")

const WALK := 215.0
const DASH := 650.0
const JUMP := 425.0
const GRAVITY := 1180.0

var facing := 1.0
var dash_time := 0.0
var dash_cooldown := 0.0
var wall_lock := 0.0
var stride := 0.0
var climbing := false
var equipment := Equipment.new()
var forest_motion: ForestMotion

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(equipment)
	forest_motion = ForestMotion.new()
	forest_motion.runner = self
	forest_motion.hide()
	add_child(forest_motion)
	collision_layer = Layers.PLAYER_BODY
	collision_mask = Layers.WORLD
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(22, 40)
	collider.shape = shape
	collider.position.y = -20
	add_child(collider)


func place(at: Vector2) -> void:
	position = at
	velocity = Vector2.ZERO
	climbing = false
	dash_time = 0.0
	dash_cooldown = 0.0
	wall_lock = 0.0
	reset_physics_interpolation()
	forest_motion.reset()


func set_forest_motion(enabled: bool) -> void:
	forest_motion.visible = enabled
	self_modulate.a = 0.0 if enabled else 1.0


func step(delta: float, can_dash: bool, can_wall_jump: bool, near_climb: bool,
		on_ice: bool, in_sand: bool, wind: float) -> void:
	var horizontal := Input.get_axis("move_left", "move_right")
	var climb_axis := Input.get_axis("menu_up", "crouch")
	var jump := Input.is_action_just_pressed("jump")
	var was_on_floor := is_on_floor()
	if not near_climb:
		climbing = false
	elif climb_axis != 0.0:
		climbing = true
	if horizontal != 0.0 and dash_time <= 0.0:
		facing = signf(horizontal)
	dash_cooldown = maxf(0, dash_cooldown - delta)
	wall_lock = maxf(0, wall_lock - delta)
	if can_dash and dash_cooldown <= 0.0 and Input.is_action_just_pressed("skill_1"):
		climbing = false
		dash_time = 0.24
		dash_cooldown = 0.65
	if dash_time > 0.0:
		velocity = Vector2(facing * DASH, 0)
		dash_time -= delta
	elif climbing and not jump:
		velocity = Vector2(horizontal * 95.0, climb_axis * 145.0)
	else:
		var traction := 520.0 if on_ice and was_on_floor else 2600.0
		var speed := WALK * (0.55 if in_sand and was_on_floor else 1.0)
		if wall_lock <= 0.0:
			velocity.x = move_toward(velocity.x, speed * horizontal + wind, traction * delta)
		velocity.y = minf(velocity.y + GRAVITY * delta, 620.0)
		if jump and (was_on_floor or climbing):
			velocity.y = -JUMP
		elif jump and can_wall_jump and is_on_wall():
			velocity = Vector2(get_wall_normal().x * 320.0, -510.0)
			facing = signf(velocity.x)
			wall_lock = 0.16
		climbing = false
	move_and_slide()
	if is_on_wall():
		dash_time = 0.0
	stride += absf(velocity.x) * delta / 14.0
	queue_redraw()


func _draw() -> void:
	var pose := &"idle"
	if dash_time > 0:
		pose = &"dash"
		draw_line(Vector2(-facing * 58, -23), Vector2(-facing * 18, -23), Color("#a3ecd0"), 3)
	elif climbing or not is_on_floor():
		pose = &"jump" if velocity.y < 0.0 or climbing else &"fall"
	elif absf(velocity.x) > 20.0:
		pose = &"run"
	ActorArt.ninja(self, null, facing, pose, stride, equipment)
