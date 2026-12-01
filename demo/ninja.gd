class_name Ninja
extends CharacterBody2D
## Player character: move, jump, crouch, block, attack and cast up to four skills.
## Stats come from CharacterStats (base values plus worn equipment).

## A hit landed hard enough to shake the camera, in pixels.
signal impact(shake: float)
## A basic attack or skill hit an enemy. `point` is the contact point in world space.
signal struck(point: Vector2, dir: float, enemy: Enemy, damage: int, finisher: bool, skill: bool)
## The ninja lost health.
signal hurt(point: Vector2, dir: float, damage: int)

enum Action { NONE, ATTACK, CAST, DASH, HURT }

## Crouch walking speed as a fraction of the current move speed.
const CROUCH_FACTOR := 0.37
const CAST_SPEED_FACTOR := 0.4
const ACCEL := 1800.0
const JUMP_SPEED := 420.0
const DOUBLE_JUMP_SPEED := 380.0
const DOUBLE_JUMP_ID := &"double_jump"
const RiverTraversal := preload("res://player/river_traversal.gd")
const JUMP_CUT := 0.5
const GRAVITY := 1180.0
const MAX_FALL := 900.0
const COYOTE_TIME := 0.10
const JUMP_BUFFER := 0.12
## An attack pressed this soon before the character is free still fires.
const ATTACK_BUFFER := 0.12

const STAND_SIZE := Vector2(24, 38)
const CROUCH_SIZE := Vector2(24, 22)

## Swing used when the weapon slot is empty or the weapon has no profile.
const UNARMED := preload("res://items/data/profiles/unarmed.tres")

const HURT_STUN := 0.22
const HURT_INVULN := 1.0
## Pressing block this soon before a hit counts as a parry.
const PARRY_WINDOW := 0.18
const PARRY_MANA := 10.0
const BLOCK_PUSH := 160.0
const PARRY_PUSH := 60.0

## Kills freeze this many times longer than the weapon's normal hitstop.
const KILL_HITSTOP := 1.75
const KILL_SHAKE := 2.0
const SKILL_HITSTOP := 0.03

enum Strike { BASIC, SKILL, PROJECTILE }

const SKILLS: Array[SkillData] = [
	preload("res://skills/data/wind_dash.tres"),
	preload("res://skills/data/whirl_slash.tres"),
	preload("res://skills/data/shuriken.tres"),
	preload("res://skills/data/spirit_heal.tres"),
]
const SKILL_ACTIONS: Array[StringName] = [&"skill_1", &"skill_2", &"skill_3", &"skill_4"]
const STARTING_WEAPON := preload("res://items/data/wooden_sword.tres")
## Projectile spread between stars, in radians.
const STAR_SPREAD := 0.12

const ActorArt := preload("res://art/actor_art.gd")
const SlashFx := preload("res://art/slash_fx.gd")

var health: Health
var caster: SkillCaster
var stats: CharacterStats
var inventory: Inventory
var equipment: Equipment
var progression: Progression
var body_shape: RectangleShape2D
var body_collider: CollisionShape2D
var hurtbox: Hurtbox
var attack_box: Hitbox
var skill_box: Hitbox
## Profile of the weapon being worn.
var weapon_profile: WeaponProfile = UNARMED
## Step and profile captured when the current basic attack started, so a swap never changes a swing midway.
var swing: ComboStep = UNARMED.step(0)
var swing_profile: WeaponProfile = UNARMED
var swing_item: ItemData
## Index of the current (or last) step in the combo chain.
var combo_index := 0
## Step that the next press continues with while combo_timer > 0.
var combo_next := 0
var combo_timer := 0.0
## Attack pressed during the live part of a swing; fires the next step when it ends.
var combo_queued := false

var facing := 1.0
var action := Action.NONE
var action_time := 0.0
var action_length := 0.0
var action_dir := 1.0
var current_skill: SkillData
var current_level: SkillLevel
var crouching := false
var blocking := false
## Seconds since block was pressed; compared with PARRY_WINDOW.
var block_held := 0.0
var block_flash := 0.0
var parry_flash := 0.0
var invuln := 0.0
var coyote := 0.0
var jump_buffer := 0.0
var attack_buffer := 0.0
## Seconds left frozen after landing a hit.
var hitstop := 0.0
var finished := false
var stride := 0.0
var breath_time := 0.0
var run_phase := 0.0
var traversal := RiverTraversal.new()
var air_jump_used := false
var jump_cut_armed := false


func _ready() -> void:
	process_physics_priority = -5
	collision_layer = Layers.PLAYER_BODY
	collision_mask = Layers.WORLD

	body_shape = RectangleShape2D.new()
	body_shape.size = STAND_SIZE
	body_collider = CollisionShape2D.new()
	body_collider.shape = body_shape
	body_collider.position.y = -STAND_SIZE.y / 2.0
	add_child(body_collider)

	health = Health.new(CharacterStats.BASE_HEALTH)
	add_child(health)
	caster = SkillCaster.new(SKILLS)
	add_child(caster)
	stats = CharacterStats.new()
	add_child(stats)
	inventory = Inventory.new()
	add_child(inventory)
	equipment = Equipment.new()
	add_child(equipment)
	progression = Progression.new()
	add_child(progression)

	hurtbox = Hurtbox.new(Layers.PLAYER_HURTBOX, Vector2(20, 36), Vector2(0, -18))
	hurtbox.hit_received.connect(_on_hit)
	add_child(hurtbox)

	attack_box = Hitbox.new(Layers.ENEMY_HURTBOX, swing.hitbox_size)
	attack_box.knockback = swing.knockback
	attack_box.source = self
	attack_box.hit_landed.connect(_on_strike.bind(attack_box, Strike.BASIC))
	add_child(attack_box)

	skill_box = Hitbox.new(Layers.ENEMY_HURTBOX)
	skill_box.knockback = Vector2(220, -140)
	skill_box.source = self
	skill_box.hit_landed.connect(_on_strike.bind(skill_box, Strike.SKILL))
	add_child(skill_box)

	equipment.changed.connect(_on_equipment_changed)
	equipment.set_item(ItemData.Slot.WEAPON, STARTING_WEAPON)


func _physics_process(delta: float) -> void:
	step(delta)


func step(delta: float, on_ice := false, in_sand := false, wind := 0.0) -> void:
	if finished:
		breath_time = fposmod(breath_time + delta, 2.5)
		queue_redraw()
		return
	if not GameFeel.hitstop:
		hitstop = 0.0
	if hitstop > 0.0:
		hitstop = maxf(0.0, hitstop - delta)
		_buffer_inputs()
		return

	invuln = maxf(0.0, invuln - delta)
	block_flash = maxf(0.0, block_flash - delta)
	parry_flash = maxf(0.0, parry_flash - delta)
	caster.tick(delta)

	var direction := Input.get_axis("move_left", "move_right")
	var on_floor := is_on_floor() and traversal.mode == RiverTraversal.Mode.DRY
	coyote = COYOTE_TIME if on_floor else maxf(0.0, coyote - delta)
	if on_floor:
		air_jump_used = false
	jump_buffer = maxf(0.0, jump_buffer - delta)
	attack_buffer = maxf(0.0, attack_buffer - delta)
	combo_timer = maxf(0.0, combo_timer - delta)
	_buffer_inputs()

	if action != Action.NONE:
		action_time += delta
		if action_time >= action_length:
			_end_action()

	_update_stance(on_floor)

	if action == Action.NONE and not blocking and direction != 0.0 and traversal.launch_lock <= 0.0:
		facing = signf(direction)

	if _can_act():
		if attack_buffer > 0.0 and action == Action.NONE:
			attack_buffer = 0.0
			_start_attack()
		for slot in range(SkillCaster.SLOT_COUNT):
			if Input.is_action_just_pressed(SKILL_ACTIONS[slot]):
				cast_slot(slot)
				break

	var vertical := Input.get_axis("menu_up", "crouch")
	var rooted_swing := action == Action.ATTACK and swing.lock_move
	var was_dashing := action == Action.DASH
	var traversing := false
	if action == Action.NONE and not blocking:
		traversing = traversal.step(self, direction, vertical, jump_buffer > 0.0, stats.move_speed, delta)
	if traversing:
		jump_buffer = 0.0
		coyote = 0.0
		air_jump_used = true
		jump_cut_armed = false
		if traversal.mode == RiverTraversal.Mode.WALL_RUN:
			facing = traversal.direction
		elif traversal.launch_lock > 0.0:
			facing = signf(velocity.x)
	else:
		if not rooted_swing:
			_update_jump()
		if not on_floor:
			velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)

		match action:
			Action.DASH:
				velocity = Vector2(action_dir * current_level.power, 0.0)
			Action.HURT:
				velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
			_:
				if traversal.launch_lock <= 0.0:
					var traction := 520.0 if on_ice and on_floor else ACCEL
					var target_speed := _move_speed() * (0.55 if in_sand and on_floor else 1.0)
					velocity.x = 0.0 if rooted_swing else move_toward(velocity.x, direction * target_speed + wind, traction * delta)

	move_and_slide()
	if action == Action.NONE:
		traversal.after_move(self, direction, vertical, was_dashing)
	if action == Action.DASH and is_on_wall():
		_end_action()

	_update_hitboxes()
	var pose := visual_pose()
	if pose == &"run":
		var wall_run := traversal.mode == RiverTraversal.Mode.WALL_RUN
		var movement := get_position_delta()
		var distance := absf(movement.y if wall_run else movement.x)
		run_phase = fposmod(run_phase + distance / ActorArt.RunCycle.RUN_CYCLE_DISTANCE, 1.0)
		stride = fposmod(stride + distance * 0.06, TAU)
	if pose == &"idle":
		breath_time = fposmod(breath_time + delta, 2.5)
	queue_redraw()


# --- Stance -----------------------------------------------------------------

func _update_stance(on_floor: bool) -> void:
	var free := traversal.mode == RiverTraversal.Mode.DRY and (action == Action.NONE or action == Action.ATTACK)
	var want_crouch := Input.is_action_pressed("crouch") and on_floor and free
	_set_crouching(want_crouch or (crouching and not _can_stand()))

	var want_block := Input.is_action_pressed("block") and on_floor and action == Action.NONE
	if want_block and not blocking:
		block_held = 0.0
	blocking = want_block
	if blocking:
		block_held += get_physics_process_delta_time()
		_break_combo()


func _set_crouching(value: bool) -> void:
	if value == crouching:
		return
	crouching = value
	var size := CROUCH_SIZE if crouching else STAND_SIZE
	body_shape.size = size
	body_collider.position.y = -size.y / 2.0
	hurtbox.set_box(Vector2(20, size.y - 2.0), Vector2(0, -size.y / 2.0))


func _can_stand() -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	var probe := RectangleShape2D.new()
	probe.size = Vector2(STAND_SIZE.x - 4.0, STAND_SIZE.y - CROUCH_SIZE.y)
	query.shape = probe
	query.transform = Transform2D(0.0, global_position + Vector2(0, -CROUCH_SIZE.y - probe.size.y / 2.0 - 1.0))
	query.collision_mask = Layers.WORLD
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


func _move_speed() -> float:
	if blocking:
		return 0.0
	if crouching:
		return stats.move_speed * CROUCH_FACTOR
	if action == Action.CAST:
		return stats.move_speed * CAST_SPEED_FACTOR
	return stats.move_speed


func _can_act() -> bool:
	return traversal.mode == RiverTraversal.Mode.DRY and traversal.launch_lock <= 0.0 and not blocking \
		and (action == Action.NONE or action == Action.ATTACK)


func _update_jump() -> void:
	var can_jump := action == Action.NONE or action == Action.ATTACK
	if jump_buffer > 0.0 and can_jump and not blocking and traversal.launch_lock <= 0.0:
		var from_ground := coyote > 0.0
		if from_ground or (has_skill(DOUBLE_JUMP_ID) and not air_jump_used):
			if crouching and not _can_stand():
				return
			_set_crouching(false)
			velocity.y = -JUMP_SPEED if from_ground else -DOUBLE_JUMP_SPEED
			if not from_ground:
				air_jump_used = true
			jump_buffer = 0.0
			coyote = 0.0
			jump_cut_armed = true
	var jump_held := Input.is_action_pressed("jump") or Input.is_action_pressed("menu_up")
	if jump_cut_armed and not jump_held and velocity.y < 0.0:
		velocity.y *= JUMP_CUT
		jump_cut_armed = false
	if velocity.y >= 0.0:
		jump_cut_armed = false


# --- Actions ----------------------------------------------------------------

func _begin(next: Action, length: float) -> void:
	if next != Action.ATTACK:
		_break_combo()
	action = next
	action_time = 0.0
	action_length = length
	action_dir = facing
	attack_box.active = false
	skill_box.active = false


func _end_action() -> void:
	if action == Action.ATTACK:
		_finish_swing()
	action = Action.NONE
	action_time = 0.0
	current_skill = null
	current_level = null
	attack_box.active = false
	skill_box.active = false


## Remembers jump and attack presses, including those made during hitstop.
func _buffer_inputs() -> void:
	var jump_with_up := traversal.mode == RiverTraversal.Mode.DRY and Input.is_action_just_pressed("menu_up")
	if Input.is_action_just_pressed("jump") or jump_with_up:
		jump_buffer = JUMP_BUFFER
	if Input.is_action_just_pressed("attack"):
		if action != Action.ATTACK:
			attack_buffer = ATTACK_BUFFER
		elif action_time >= swing.active_from:
			# Presses before the swing goes live are ignored, so mashing does not chain by itself.
			combo_queued = true


# --- Combo chain --------------------------------------------------------------

## Opens the window for the next step; a queued press fires it right away.
func _finish_swing() -> void:
	if equipment.get_item(ItemData.Slot.WEAPON) != swing_item:
		_break_combo()
		return
	combo_next = combo_index + 1
	if combo_next >= swing_profile.steps.size():
		combo_next = 0
	combo_timer = swing_profile.combo_window if combo_next > 0 else 0.0
	if combo_queued and combo_next > 0:
		attack_buffer = ATTACK_BUFFER
	combo_queued = false


func _break_combo() -> void:
	combo_timer = 0.0
	combo_next = 0
	combo_queued = false


func is_finisher() -> bool:
	return swing_profile.steps.size() > 1 and combo_index == swing_profile.steps.size() - 1


## Freezes this character and the enemy struck (longer on a kill), then reports the hit for effects.
func _on_strike(hurtbox: Hurtbox, source: Hitbox, kind: Strike) -> void:
	var enemy := hurtbox.get_parent() as Enemy
	if enemy == null:
		return
	var stop := swing.hitstop if kind == Strike.BASIC else SKILL_HITSTOP
	var shake := swing.shake if kind == Strike.BASIC else 0.0
	if enemy.health.is_dead():
		stop *= KILL_HITSTOP
		shake = maxf(shake, KILL_SHAKE)
	if GameFeel.hitstop:
		# A star landing far away should not freeze the thrower.
		if kind != Strike.PROJECTILE:
			hitstop = maxf(hitstop, stop)
		enemy.hitstop = maxf(enemy.hitstop, stop)
	if shake > 0.0:
		impact.emit(shake)
	var dir := action_dir
	if source is Shuriken:
		dir = signf((source as Shuriken).velocity.x)
	struck.emit(contact_point(source, hurtbox), dir, enemy, source.damage, kind == Strike.BASIC and is_finisher(), kind != Strike.BASIC)


## Centre of the overlap between two boxes, or the target's centre when they barely touch.
static func contact_point(source: Hitbox, target: Hurtbox) -> Vector2:
	var a := Rect2(source.global_position + source.collider.position - source.shape.size / 2.0, source.shape.size)
	var b := Rect2(target.global_position + target.collider.position - target.shape.size / 2.0, target.shape.size)
	var overlap := a.intersection(b)
	return overlap.get_center() if overlap.has_area() else b.get_center()


func _start_attack() -> void:
	swing_profile = weapon_profile
	swing_item = equipment.get_item(ItemData.Slot.WEAPON)
	combo_index = combo_next if combo_timer > 0.0 else 0
	combo_timer = 0.0
	combo_queued = false
	swing = swing_profile.step(combo_index)
	_begin(Action.ATTACK, swing.attack_time)
	var size := swing.hitbox_size_low if crouching else swing.hitbox_size
	attack_box.set_box(size, Vector2(facing * swing.reach, -size.y / 2.0 - swing.lift))
	attack_box.knockback = swing.knockback
	attack_box.damage = roundi(stats.attack * swing.damage_mult)
	attack_box.weapon_effects = swing_item.effects if swing_item != null else []
	attack_box.finisher = is_finisher()
	attack_box.breaks_armor = swing.breaks_armor
	attack_box.pull = swing.pull


## Tries to use the skill in `slot`. Returns true when it fired.
func cast_slot(slot: int) -> bool:
	if not _can_act():
		return false
	var skill := caster.get_skill(slot)
	if skill != null and skill.kind == SkillData.Kind.HEAL and health.current >= health.max_health:
		caster.fail_flash[slot] = 0.25
		return false
	skill = caster.try_cast(slot)
	if skill == null:
		return false
	_perform_skill(skill, caster.current(slot))
	return true


func skill_damage(data: SkillLevel) -> int:
	return roundi(stats.attack * weapon_profile.skill_scale * data.multiplier) + data.flat


func _perform_skill(skill: SkillData, data: SkillLevel) -> void:
	match skill.kind:
		SkillData.Kind.DASH:
			_begin(Action.DASH, skill.duration)
			_set_crouching(false)
			velocity.y = 0.0
		SkillData.Kind.SLASH:
			_begin(Action.CAST, skill.duration)
			skill_box.damage = skill_damage(data)
			skill_box.set_box(skill.hitbox_size * data.area_scale, Vector2(skill.hitbox_offset.x * facing, skill.hitbox_offset.y))
		SkillData.Kind.PROJECTILE:
			_begin(Action.CAST, skill.duration)
			for index in range(data.count):
				var angle := (index - (data.count - 1) / 2.0) * STAR_SPREAD
				var star := Shuriken.new(Layers.ENEMY_HURTBOX, data.power, facing, skill_damage(data), angle, data.pierce)
				star.source = self
				star.hit_landed.connect(_on_strike.bind(star, Strike.PROJECTILE))
				star.position = position + Vector2(facing * 16.0, -24.0 if not crouching else -12.0)
				get_parent().add_child(star)
		SkillData.Kind.HEAL:
			_begin(Action.CAST, skill.duration)
			health.heal(maxi(1, roundi(health.max_health * data.power)))
	current_skill = skill
	current_level = data


func _update_hitboxes() -> void:
	attack_box.active = action == Action.ATTACK and swing.is_active(action_time)
	var slashing := action == Action.CAST and current_skill != null and current_skill.kind == SkillData.Kind.SLASH
	skill_box.active = slashing and action_time >= 0.05 and action_time < action_length - 0.05


func is_dashing() -> bool:
	return action == Action.DASH


func has_skill(id: StringName) -> bool:
	if id == DOUBLE_JUMP_ID:
		return traversal.enabled
	return caster.is_unlocked(id)


# --- Items --------------------------------------------------------------------

func _on_equipment_changed() -> void:
	stats.recalc(equipment)
	health.set_max(stats.max_health)
	if action != Action.ATTACK:
		attack_box.damage = stats.attack
	var weapon := equipment.get_item(ItemData.Slot.WEAPON)
	weapon_profile = weapon.weapon if weapon != null and weapon.weapon != null else UNARMED
	if action != Action.ATTACK and combo_next > 0 and weapon != swing_item:
		_break_combo()
	queue_redraw()


## Uses the bag item at `index`. Returns a message for the menu.
func use_item(index: int) -> String:
	var item := inventory.item_at(index)
	if item == null:
		return ""
	if item.is_equipment():
		equipment.equip_from(inventory, index)
		return "Đã mặc %s" % item.display_name
	if item.kind == ItemData.Kind.CONSUMABLE:
		if item.heal > 0 and health.current >= health.max_health:
			return "Máu đang đầy"
		health.heal(item.heal)
		inventory.remove_at(index)
		return "Đã dùng %s" % item.display_name
	return "Không dùng được %s" % item.display_name


# --- Taking hits --------------------------------------------------------------

func _on_hit(source: Hitbox) -> void:
	if finished or invuln > 0.0 or action == Action.DASH or health.is_dead():
		return
	var push := source.push_direction(self, -facing)
	# The attacker sits on the side opposite to the push.
	var from_front := -push == facing
	if blocking and from_front:
		var perfect := block_held <= PARRY_WINDOW
		velocity.x = push * (PARRY_PUSH if perfect else BLOCK_PUSH)
		if perfect:
			parry_flash = 0.25
			caster.restore_mana(PARRY_MANA)
		else:
			block_flash = 0.15
		var attacker := source.source
		if attacker != null and attacker.has_method("on_blocked"):
			attacker.on_blocked(perfect)
		return

	var dealt := health.damage(CharacterStats.mitigate(source.damage, stats.armor))
	if dealt > 0:
		hurt.emit(global_position + Vector2(0, -20), push, dealt)
	invuln = HURT_INVULN
	blocking = false
	traversal.mode = RiverTraversal.Mode.DRY
	traversal.launch_lock = 0.0
	jump_cut_armed = false
	_begin(Action.HURT, HURT_STUN)
	velocity = Vector2(push * source.knockback.x, source.knockback.y)


## Puts the ninja back at `spot` with full health and mana.
func respawn(spot: Vector2) -> void:
	position = spot
	velocity = Vector2.ZERO
	facing = 1.0
	_end_action()
	_set_crouching(false)
	blocking = false
	invuln = 0.0
	coyote = 0.0
	jump_buffer = 0.0
	air_jump_used = false
	jump_cut_armed = false
	traversal.reset()
	attack_buffer = 0.0
	hitstop = 0.0
	run_phase = 0.0
	breath_time = 0.0
	_break_combo()
	health.refill()
	caster.reset()
	reset_physics_interpolation()


# --- Drawing ------------------------------------------------------------------

func _draw() -> void:
	if not finished and invuln > 0.0 and int(invuln * 16) % 2 == 0:
		return

	if action == Action.DASH and not finished:
		for index in range(1, 5):
			var trail_width := float(index) * 14.0
			var trail_position := Vector2(-action_dir * trail_width, -25 + index * 3)
			var trail_color := Color("#a3ecd0")
			trail_color.a = 0.86 - index * 0.14
			draw_line(trail_position, trail_position + Vector2(-action_dir * (22 + index * 3), 0), trail_color, 3)
			if index <= 2:
				draw_line(trail_position + Vector2(0, 2), trail_position + Vector2(-action_dir * 17, 2), Color("#e1f7d3"), 1)

	var lunge := Vector2.ZERO
	if not finished and action == Action.ATTACK and swing.is_active(action_time):
		lunge.x = action_dir * swing.lunge
	if traversal.mode == RiverTraversal.Mode.WALL_RUN:
		lunge.x += traversal.direction * STAND_SIZE.x / 2.0
	elif traversal.mode == RiverTraversal.Mode.SWIM:
		lunge.y += 10.0
	var drawn_weapon := swing_item if action == Action.ATTACK and not finished else equipment.get_item(ItemData.Slot.WEAPON)
	var wall_angle := -traversal.direction * PI / 2.0 if traversal.mode == RiverTraversal.Mode.WALL_RUN else 0.0
	var breath := (1.0 - cos(breath_time / 2.5 * TAU)) * 0.5
	var grounded_run := traversal.mode == RiverTraversal.Mode.DRY and is_on_floor() and not crouching and action == Action.NONE
	ActorArt.ninja(self, drawn_weapon, action_dir if action == Action.ATTACK or action == Action.DASH else facing,
		visual_pose(), 0.0, equipment, crouching, 2.0, lunge, wall_angle, breath, run_phase, grounded_run)

	if not finished and (blocking or block_flash > 0.0 or parry_flash > 0.0):
		var height := CROUCH_SIZE.y if crouching else STAND_SIZE.y
		var guard := Color("#fff4ca") if parry_flash > 0.0 else Color(0.54, 0.91, 0.79, 0.85)
		var width := 4.0 if parry_flash > 0.0 or block_flash > 0.0 else 2.5
		var front := 0.0 if facing > 0.0 else PI
		draw_arc(Vector2(facing * 6, -height / 2.0), height * 0.62, front - 1.1, front + 1.1, 14, guard, width, true)

	if parry_flash > 0.0:
		draw_string(ThemeDB.fallback_font, Vector2(-50, -58), "PHẢN ĐÒN", HORIZONTAL_ALIGNMENT_CENTER, 100, 13, Color("#ffd79b"))

	if action == Action.ATTACK and swing.is_active(action_time):
		var center_y := -15.0 if crouching else -29.0
		var radius := swing.sweep_radius_low if crouching else swing.sweep_radius
		var origin := Vector2(swing.sweep_offset.x * action_dir, center_y - swing.lift + swing.sweep_offset.y)
		var sweep_direction := -action_dir if swing.sweep_reverse else action_dir
		draw_set_transform(origin, deg_to_rad(swing.sweep_angle) * action_dir, Vector2(sweep_direction, 1))
		var sweep_color := swing_profile.sweep_color
		var edge_color := swing_profile.sweep_edge_color
		if swing_item != null and swing_item.trail_color.a > 0.0:
			sweep_color = swing_item.trail_color
			edge_color = sweep_color.darkened(0.22)
		SlashFx.draw(self, swing.sweep_shape, radius, sweep_color, edge_color)
		draw_set_transform(Vector2.ZERO)
	elif action == Action.CAST and current_skill != null:
		var progress := action_time / maxf(action_length, 0.01)
		match current_skill.kind:
			SkillData.Kind.SLASH:
				var spin := progress * TAU
				draw_arc(Vector2(0, -21), 56.0, spin, spin + PI * 1.4, 28, current_skill.color, 5.0, true)
				draw_arc(Vector2(0, -21), 46.0, spin + PI, spin + PI * 2.2, 22, Color("#fff4ca"), 3.0, true)
			SkillData.Kind.HEAL:
				draw_arc(Vector2(0, -20), 18.0 + progress * 16.0, 0.0, TAU, 28, Color(current_skill.color, 1.0 - progress), 3.0, true)


func visual_pose() -> StringName:
	if finished:
		return &"idle"
	if traversal.mode == RiverTraversal.Mode.SWIM:
		return &"dash"
	if traversal.mode == RiverTraversal.Mode.WATER_RUN or traversal.mode == RiverTraversal.Mode.WALL_RUN:
		return &"run"
	if action == Action.DASH:
		return &"dash"
	if action == Action.HURT:
		return &"hurt"
	if blocking:
		return &"guard"
	if action == Action.ATTACK:
		return swing.pose_at(action_time)
	if crouching and absf(velocity.x) <= 10.0:
		return &"crouch"
	if action == Action.CAST and current_skill != null and current_skill.kind != SkillData.Kind.HEAL:
		return &"slash"
	if not is_on_floor():
		return &"jump" if velocity.y < 0 else &"fall"
	return &"run" if absf(velocity.x) > 10.0 else &"idle"
