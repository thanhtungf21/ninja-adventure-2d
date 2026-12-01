class_name Enemy
extends CharacterBody2D
## Shared enemy brain: patrol, chase, telegraphed attack, poise and interrupts.

signal defeated(enemy: Enemy)
signal interrupted(enemy: Enemy)
signal status_tick(enemy: Enemy, damage: int, kind: WeaponEffect.Kind)
signal status_impact(enemy: Enemy, kind: WeaponEffect.Kind, landed: bool)

enum Phase { PATROL, CHASE, WINDUP, ATTACK, RECOVER, HITSTUN, STUNNED, DEFEATED }

const GRAVITY := 1180.0
## Gives up the chase once the target is this many detect ranges away.
const CHASE_LEASH := 1.6
const PULL_DISTANCE := 28.0
const PULL_TIME := 0.12
const INK := Color("#142738")
const GOLD := Color("#ffd79b")

var data: EnemyData
var target: Node2D
var health: Health
var hurtbox: Hurtbox
var hitbox: Hitbox
var collider: CollisionShape2D
var phase := Phase.PATROL
var direction := 1.0
var timer := 0.0
var flash := 0.0
var grace := 0.0
var poise_left := 0
var attack_wait := 0.0
var patrol_min := 0.0
var patrol_max := 0.0
var home := Vector2.ZERO
## Guaranteed drops given the first time this enemy falls.
var bonus_drops: Array[ItemData] = []
var bonus_given := false
var drops_quest := false
var elapsed := 0.0
## Seconds left frozen after being struck (hitstop). Set by the attacker.
var hitstop := 0.0
var statuses := StatusEffects.new()
var launched := false
var poison_flash := 0.0
var pull_time_left := 0.0
var pull_target_x := 0.0


func _init(enemy_data: EnemyData, spawn: Vector2, left: float, right: float) -> void:
	data = enemy_data
	home = spawn
	position = spawn
	patrol_min = left
	patrol_max = right
	poise_left = data.poise
	collision_layer = Layers.ENEMY_BODY
	collision_mask = Layers.WORLD
	health = Health.new(data.max_health)
	add_child(health)
	statuses.ticked.connect(_on_status_tick)
	add_child(statuses)

	collider = CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = data.body_size
	collider.shape = shape
	collider.position.y = -data.body_size.y / 2.0
	add_child(collider)

	hurtbox = Hurtbox.new(Layers.ENEMY_HURTBOX, data.body_size + Vector2(4, 6), Vector2(0, -(data.body_size.y + 6.0) / 2.0))
	hurtbox.hit_received.connect(_on_hit)
	add_child(hurtbox)

	hitbox = Hitbox.new(Layers.PLAYER_HURTBOX, data.hitbox_size)
	hitbox.damage = data.damage
	hitbox.knockback = data.knockback
	hitbox.source = self
	add_child(hitbox)
	_place_hitbox()


func _physics_process(delta: float) -> void:
	elapsed += delta
	if phase == Phase.DEFEATED:
		return
	if not GameFeel.hitstop:
		hitstop = 0.0
	if hitstop > 0.0:
		hitstop = maxf(0.0, hitstop - delta)
		queue_redraw()
		return
	statuses.advance(delta)
	if is_defeated():
		return
	timer -= delta
	flash = maxf(0.0, flash - delta)
	poison_flash = maxf(0.0, poison_flash - delta)
	grace = maxf(0.0, grace - delta)
	attack_wait = maxf(0.0, attack_wait - delta)
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	match phase:
		Phase.PATROL:
			if _sees_target(1.0):
				_enter(Phase.CHASE, 0.0)
			else:
				velocity.x = direction * data.move_speed * statuses.speed_scale()
				if (position.x <= patrol_min and direction < 0.0) or (position.x >= patrol_max and direction > 0.0):
					direction *= -1.0
		Phase.CHASE:
			_chase()
		Phase.WINDUP:
			velocity.x = 0.0
			if timer <= 0.0:
				_enter(Phase.ATTACK, data.active_time)
				hitbox.active = true
		Phase.ATTACK:
			velocity.x = direction * data.attack_speed * statuses.speed_scale()
			if timer <= 0.0:
				attack_wait = data.attack_cooldown
				_enter(Phase.RECOVER, data.recover_time)
		Phase.RECOVER, Phase.HITSTUN, Phase.STUNNED:
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
			if timer <= 0.0:
				if phase != Phase.RECOVER:
					poise_left = data.poise
				_enter(Phase.CHASE, 0.0)

	var pulling := phase == Phase.HITSTUN and pull_time_left > 0.0
	if pulling:
		velocity.x = (pull_target_x - global_position.x) / maxf(pull_time_left, delta)
		pull_time_left = maxf(0.0, pull_time_left - delta)
	if statuses.stacks(WeaponEffect.Kind.ROOT) > 0:
		velocity.x = 0.0
	move_and_slide()
	if pulling and pull_time_left <= 0.0:
		velocity.x = 0.0
	if launched and is_on_floor() and velocity.y >= 0.0:
		launched = false
		status_impact.emit(self, WeaponEffect.Kind.LAUNCH, true)
	var low := patrol_min - data.leash_margin
	var high := patrol_max + data.leash_margin
	if position.x < low or position.x > high:
		position.x = clampf(position.x, low, high)
		velocity.x = 0.0
	_place_hitbox()
	queue_redraw()


func _chase() -> void:
	if not _sees_target(CHASE_LEASH):
		_enter(Phase.PATROL, 0.0)
		return
	direction = 1.0 if target.global_position.x >= global_position.x else -1.0
	var distance := absf(target.global_position.x - global_position.x)
	if distance <= data.attack_range and attack_wait == 0.0 and not launched:
		velocity.x = 0.0
		_enter(Phase.WINDUP, data.windup_time)
	elif attack_wait > 0.0 and distance < data.attack_range:
		# Still waiting to attack again: back off a little instead of crowding.
		velocity.x = -direction * data.move_speed * statuses.speed_scale() * 0.6
	elif distance > data.attack_range * 0.8:
		velocity.x = direction * data.move_speed * statuses.speed_scale()
	else:
		velocity.x = 0.0


func _enter(next: Phase, time: float) -> void:
	phase = next
	timer = time
	pull_time_left = 0.0
	if next != Phase.ATTACK:
		hitbox.active = false


func _place_hitbox() -> void:
	hitbox.position = Vector2(data.hitbox_offset.x * direction, data.hitbox_offset.y)


func _sees_target(scale: float) -> bool:
	if target == null:
		return false
	var offset := target.global_position - global_position
	return absf(offset.x) < data.detect_range.x * scale and absf(offset.y) < data.detect_range.y


func _on_hit(source: Hitbox) -> void:
	if phase == Phase.DEFEATED:
		return
	health.damage(source.damage)
	flash = 0.18
	if health.is_dead():
		_defeat()
		return
	var armored := phase == Phase.ATTACK and data.armored_attack
	var can_interrupt := false
	if not armored or source.breaks_armor:
		poise_left -= source.damage
		can_interrupt = (poise_left <= 0 and grace <= 0.0) or (armored and source.breaks_armor)
		if can_interrupt:
			var push := source.push_direction(self, -direction)
			velocity.x = push * source.knockback.x * data.knockback_taken
			grace = data.stagger_grace
			attack_wait = data.attack_cooldown
			if statuses.stacks(WeaponEffect.Kind.STUN) == 0:
				_enter(Phase.HITSTUN, data.hitstun_time)
				if source.pull:
					_start_pull(source)
			interrupted.emit(self)

	for effect in source.weapon_effects:
		if effect.trigger == WeaponEffect.Trigger.ON_FINISHER and not source.finisher:
			continue
		if effect.kind == WeaponEffect.Kind.STUN and armored:
			continue
		if effect.kind == WeaponEffect.Kind.LAUNCH and not can_interrupt:
			continue
		if not statuses.apply(effect):
			continue
		match effect.kind:
			WeaponEffect.Kind.STUN:
				var remaining := timer if phase == Phase.STUNNED else 0.0
				_enter(Phase.STUNNED, maxf(remaining, effect.duration))
				attack_wait = data.attack_cooldown
			WeaponEffect.Kind.LAUNCH:
				velocity.y = -effect.power
				launched = true
		status_impact.emit(self, effect.kind, false)


func _start_pull(source: Hitbox) -> void:
	var dx := global_position.x - source.global_position.x
	velocity.x = 0.0
	if absf(dx) <= PULL_DISTANCE:
		return
	pull_target_x = source.global_position.x + signf(dx) * PULL_DISTANCE
	pull_time_left = PULL_TIME
	velocity.y = source.knockback.y


func _on_status_tick(damage: int, kind: WeaponEffect.Kind) -> void:
	var dealt := health.damage(damage)
	if dealt == 0:
		return
	if kind == WeaponEffect.Kind.POISON:
		poison_flash = 0.16
	status_tick.emit(self, dealt, kind)
	if health.is_dead():
		_defeat()


## Called by a defender who blocked this enemy's attack.
func on_blocked(perfect: bool) -> void:
	if phase == Phase.DEFEATED:
		return
	velocity.x = -direction * (240.0 if perfect else 150.0)
	attack_wait = data.attack_cooldown
	if perfect:
		_enter(Phase.STUNNED, data.parry_stun)
	else:
		_enter(Phase.RECOVER, data.blocked_time)


func _defeat() -> void:
	retire()
	defeated.emit(self)


## Puts the enemy down without rewards, e.g. when a save says it was already beaten.
func retire() -> void:
	statuses.clear()
	launched = false
	hitstop = 0.0
	_enter(Phase.DEFEATED, 0.0)
	velocity = Vector2.ZERO
	hurtbox.set_enabled(false)
	collider.set_deferred("disabled", true)
	visible = false


func revive() -> void:
	statuses.clear()
	launched = false
	hitstop = 0.0
	poison_flash = 0.0
	position = home
	velocity = Vector2.ZERO
	direction = 1.0
	flash = 0.0
	grace = 0.0
	attack_wait = 0.0
	poise_left = data.poise
	health.refill()
	_enter(Phase.PATROL, 0.0)
	hurtbox.set_enabled(true)
	collider.set_deferred("disabled", false)
	visible = true
	reset_physics_interpolation()


func is_defeated() -> bool:
	return phase == Phase.DEFEATED


## 0..1 progress through the current wind-up, for telegraph drawing.
func windup_progress() -> float:
	if phase != Phase.WINDUP or data.windup_time <= 0.0:
		return 0.0
	return clampf(1.0 - timer / data.windup_time, 0.0, 1.0)


func draw_health_bar(top: float) -> void:
	if health.current == health.max_health or phase == Phase.DEFEATED:
		return
	var width := 36.0
	var bar := Rect2(-width / 2.0, top, width, 4)
	draw_rect(bar, INK)
	var ratio := float(health.current) / float(health.max_health)
	draw_rect(Rect2(bar.position, Vector2(width * ratio, 4)), GOLD)


func draw_status(top: float) -> void:
	var stunned := statuses.stacks(WeaponEffect.Kind.STUN) > 0
	if phase == Phase.WINDUP:
		var sign_y := top + 16.0
		var tint := Color("#fff0c9")
		for side in [-1, 1]:
			draw_line(Vector2(side * 32, sign_y + 7), Vector2(side * 30, sign_y + 1), tint, 2)
			draw_line(Vector2(side * 36, sign_y + 4), Vector2(side * 34, sign_y - 2), tint, 1)
	elif phase == Phase.STUNNED or phase == Phase.HITSTUN:
		for index in range(3):
			var angle := elapsed * 6.0 + index * TAU / 3.0
			var point := Vector2(cos(angle) * 14.0, top + sin(angle) * 4.0)
			if stunned:
				Palette.icon(self, &"status_star", Rect2(point - Vector2(4, 20), Vector2(8, 8)), Palette.MANA)
			else:
				draw_circle(point, 2.5, GOLD)

	var bleed := statuses.stacks(WeaponEffect.Kind.BLEED)
	if bleed > 0:
		Palette.icon(self, &"status_bleed", Rect2(-36, top - 12, 12, 12), Palette.HEALTH)
		draw_string(ThemeDB.fallback_font, Vector2(-23, top - 1), str(bleed), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Palette.WHITE)
	if statuses.stacks(WeaponEffect.Kind.POISON) > 0 and not (stunned and bleed > 0):
		var rise := fposmod(elapsed * 10.0, 8.0)
		Palette.icon(self, &"status_poison", Rect2(25, top - 12 - rise, 12, 12), Palette.POISON)
	var rooted := statuses.stacks(WeaponEffect.Kind.ROOT) > 0
	if rooted or statuses.stacks(WeaponEffect.Kind.SLOW) > 0:
		var size := Vector2(25, 16 if rooted else 8)
		Palette.icon(self, &"status_vines", Rect2(Vector2(-size.x / 2.0, -size.y), size), Palette.GOOD)


func status_tint() -> Color:
	if poison_flash > 0.0:
		return Color(1.15, 0.84, 1.30)
	if statuses.stacks(WeaponEffect.Kind.STUN) > 0:
		return Color(0.90, 1.08, 1.18)
	return Color.WHITE
