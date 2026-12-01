extends "res://world/prototype/map_runner.gd"
## Lets the atlas read its usual coordinates while the demo Ninja owns collision and combat.

var player: Ninja


func _ready() -> void:
	super._ready()
	collision_layer = 0
	collision_mask = 0
	self_modulate.a = 0.0
	equipment = player.equipment


func set_forest_motion(_enabled: bool) -> void:
	forest_motion.hide()


func place(at: Vector2) -> void:
	super.place(at)
	player.position = at
	player.velocity = Vector2.ZERO
	player._end_action()
	player._break_combo()
	player._set_crouching(false)
	player.blocking = false
	player.coyote = 0.0
	player.jump_buffer = 0.0
	player.attack_buffer = 0.0
	player.jump_cut_armed = false
	player.traversal.reset()
	player.reset_physics_interpolation()
	player.show()


func step(delta: float, _can_dash: bool, can_wall_jump: bool, near_climb: bool,
		on_ice: bool, in_sand: bool, wind: float) -> void:
	player.position = position
	var vertical := Input.get_axis("menu_up", "crouch")
	var jump := Input.is_action_just_pressed("jump")
	var was_climbing := climbing
	climbing = near_climb and (climbing or vertical != 0.0) and not jump \
		and player.action == Ninja.Action.NONE and not Input.is_action_pressed("block")
	if climbing:
		player._set_crouching(false)
		player.blocking = false
		player.invuln = maxf(0.0, player.invuln - delta)
		player.caster.tick(delta)
		player.velocity = Vector2(Input.get_axis("move_left", "move_right") * 95.0, vertical * 145.0)
		player.move_and_slide()
		if not is_zero_approx(player.velocity.x):
			player.facing = signf(player.velocity.x)
	else:
		if jump and was_climbing:
			player.coyote = Ninja.COYOTE_TIME
		elif jump and can_wall_jump and player.is_on_wall() and not player.is_on_floor() \
				and player.action == Ninja.Action.NONE and not player.blocking:
			player.velocity = Vector2(player.get_wall_normal().x * 320.0, -510.0)
			player.facing = signf(player.velocity.x)
			player.traversal.launch_lock = 0.16
		player.step(delta, on_ice, in_sand, wind)
	position = player.position
	velocity = player.velocity
	facing = player.facing
