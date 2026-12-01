class_name ImpactFx
extends Node2D
## Hit feedback drawn in the world: sparks at the contact point, bits flying off
## (coloured by material, or red) and damage numbers. Pure drawing, no physics.

enum Kind { NORMAL, FINISHER, SKILL, PLAYER, BLEED, POISON }

const MAX_BITS := 96
const SPARK_LIFE := 0.10
const RING_RADIUS := 18.0
const BIT_GRAVITY := 900.0
## Landed bits fade out over this long.
const BIT_FADE := 0.3
const NUMBER_LIFE := 0.5
const NUMBER_FADE := 0.15
const NUMBER_RISE := 18.0
const NUMBER_POP := 0.08
const NUMBER_SIZE := 13
const FINISHER_SIZE := 15
const SPARK_COLOR := Color("#fff4ca")
## A new number sits this far above a live one at the same spot instead of overlapping it.
const NUMBER_STACK_GAP := 13.0
const PLAYER_BLOOD := Color("#a83a32")
const RED_BLOOD: Array[Color] = [Color("#a83a32"), Color("#7c2622"), Color("#c9564a")]

var sparks: Array = []
var bits: Array = []
var numbers: Array = []
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	z_index = 5


## Feedback for a hit on an enemy at `point`, travelling in `dir` (+1 right, -1 left).
## `floor_y` is where bits land.
func enemy_hit(point: Vector2, dir: float, floor_y: float, colors: PackedColorArray, damage: int, kind: Kind, kill: bool) -> void:
	sparks.append({"at": point, "dir": dir, "age": 0.0, "ring": kind == Kind.FINISHER or kill, "angle": rng.randf_range(-0.3, 0.3)})
	var palette := PackedColorArray(RED_BLOOD) if GameFeel.blood_style == GameFeel.BloodStyle.RED else colors
	var count := rng.randi_range(16, 20) if kill else rng.randi_range(6, 10)
	spray(point, dir, floor_y, palette, count)
	number(point + Vector2(0, -24), damage, kind)


func periodic_hit(point: Vector2, floor_y: float, colors: PackedColorArray, damage: int, kind: WeaponEffect.Kind) -> void:
	if kind == WeaponEffect.Kind.BLEED:
		var palette := PackedColorArray(RED_BLOOD) if GameFeel.blood_style == GameFeel.BloodStyle.RED else colors
		spray(point, 1.0, floor_y, palette, 2)
		number(point + Vector2(0, -25), damage, Kind.BLEED)
	elif kind == WeaponEffect.Kind.POISON:
		spray(point, 1.0, floor_y, PackedColorArray([Color("#d6e08a")]), 1)
		number(point + Vector2(0, -25), damage, Kind.POISON)


func status_hit(point: Vector2, floor_y: float, kind: WeaponEffect.Kind, landed: bool) -> void:
	var tint: Color
	match kind:
		WeaponEffect.Kind.STUN:
			tint = Palette.MANA
			if GameFeel.particles != GameFeel.Particles.OFF:
				sparks.append({"at": point, "dir": -1.0, "age": 0.0, "ring": false, "angle": -0.25, "tint": tint})
		WeaponEffect.Kind.SLOW, WeaponEffect.Kind.ROOT: tint = Palette.GOOD
		WeaponEffect.Kind.LAUNCH: tint = Color("#b99c76") if landed else Palette.XP
		WeaponEffect.Kind.POISON: tint = Color("#d6e08a")
		_: return
	spray(point, -1.0, floor_y, PackedColorArray([tint, tint.lightened(0.22)]), 3)


## Feedback when the player loses health.
func player_hit(point: Vector2, dir: float, floor_y: float, damage: int) -> void:
	spray(point, dir, floor_y, PackedColorArray([PLAYER_BLOOD]), rng.randi_range(3, 5))
	number(point + Vector2(0, -44), damage, Kind.PLAYER)


func spray(point: Vector2, dir: float, floor_y: float, palette: PackedColorArray, count: int) -> void:
	if GameFeel.particles == GameFeel.Particles.OFF or palette.is_empty():
		return
	if GameFeel.particles == GameFeel.Particles.REDUCED:
		count = maxi(1, count / 2)
	for index in range(count):
		var speed := rng.randf_range(120.0, 260.0)
		var angle := rng.randf_range(-0.6, 0.6) - 0.35
		bits.append({
			"at": point,
			"vel": Vector2(cos(angle) * speed * dir, sin(angle) * speed),
			"color": palette[rng.randi() % palette.size()],
			"size": float(rng.randi_range(3, 4)),
			"life": rng.randf_range(0.35, 0.5),
			"age": 0.0,
			"floor": floor_y,
			"landed": -1.0,
		})
	if bits.size() > MAX_BITS:
		bits = bits.slice(bits.size() - MAX_BITS)


func number(point: Vector2, damage: int, kind: Kind) -> void:
	if not GameFeel.damage_numbers or damage <= 0:
		return
	var at := point + Vector2(rng.randf_range(-6.0, 6.0), 0.0)
	for entry in numbers:
		if absf(entry.at.x - at.x) < 24.0 and absf(entry.at.y - at.y) < NUMBER_STACK_GAP:
			at.y = entry.at.y - NUMBER_STACK_GAP
	numbers.append({"at": at, "text": str(damage), "kind": kind, "age": 0.0})


func _process(delta: float) -> void:
	if GameFeel.particles == GameFeel.Particles.OFF and not bits.is_empty():
		bits.clear()
		queue_redraw()
	if not GameFeel.damage_numbers and not numbers.is_empty():
		numbers.clear()
		queue_redraw()
	if sparks.is_empty() and bits.is_empty() and numbers.is_empty():
		return
	for spark in sparks:
		spark.age += delta
	sparks = sparks.filter(func(spark: Dictionary) -> bool: return spark.age < SPARK_LIFE)

	for bit in bits:
		bit.age += delta
		if bit.landed >= 0.0:
			bit.landed += delta
			continue
		bit.vel.y += BIT_GRAVITY * delta
		bit.at += bit.vel * delta
		if bit.at.y >= bit.floor:
			bit.at.y = bit.floor
			bit.landed = 0.0
	bits = bits.filter(func(bit: Dictionary) -> bool:
		return bit.landed < BIT_FADE if bit.landed >= 0.0 else bit.age < bit.life + BIT_FADE)

	for entry in numbers:
		entry.age += delta
	numbers = numbers.filter(func(entry: Dictionary) -> bool: return entry.age < NUMBER_LIFE)
	queue_redraw()


func _draw() -> void:
	for spark in sparks:
		draw_spark(spark)
	for bit in bits:
		var alpha := 1.0
		if bit.landed >= 0.0:
			alpha = 1.0 - bit.landed / BIT_FADE
		elif bit.age > bit.life:
			alpha = 1.0 - (bit.age - bit.life) / BIT_FADE
		var size: float = bit.size
		draw_rect(Rect2((bit.at - Vector2(size, size) * 0.5).round(), Vector2(size, size)), Color(bit.color, clampf(alpha, 0.0, 1.0)))
	for entry in numbers:
		draw_number(entry)


func draw_spark(spark: Dictionary) -> void:
	var progress: float = spark.age / SPARK_LIFE
	var color := Color(spark.get("tint", SPARK_COLOR), 1.0 - progress)
	var base := 0.0 if spark.dir > 0.0 else PI
	for index in range(5):
		var angle: float = base + spark.angle + (index - 2) * 0.55
		var length := lerpf(12.0, 20.0, float(index % 2)) * (0.6 + progress * 0.4)
		var start: Vector2 = spark.at + Vector2.from_angle(angle) * (3.0 + progress * 6.0)
		draw_line(start, start + Vector2.from_angle(angle) * length, color, 2.5)
	if spark.ring:
		draw_arc(spark.at, RING_RADIUS * progress, 0.0, TAU, 20, color, 2.0)


func draw_number(entry: Dictionary) -> void:
	var font := ThemeDB.fallback_font
	var progress: float = entry.age / NUMBER_LIFE
	var eased := 1.0 - pow(1.0 - progress, 3.0)
	var at: Vector2 = entry.at + Vector2(0, -NUMBER_RISE * eased)
	var alpha := clampf((NUMBER_LIFE - entry.age) / NUMBER_FADE, 0.0, 1.0)
	var size := NUMBER_SIZE
	var color := Palette.WHITE
	var scale := 1.0
	match entry.kind:
		Kind.FINISHER:
			size = FINISHER_SIZE
			color = Palette.XP
			if entry.age < NUMBER_POP:
				scale = lerpf(1.2, 1.0, entry.age / NUMBER_POP)
		Kind.SKILL:
			color = Palette.MANA
		Kind.PLAYER:
			color = Palette.HEALTH
		Kind.BLEED:
			color = Palette.HEALTH
			size = 11
		Kind.POISON:
			color = Palette.POISON
			size = 11
	draw_set_transform(at, 0.0, Vector2(scale, scale))
	var text: String = entry.text
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var origin := Vector2(-width / 2.0, 0.0)
	draw_string_outline(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, Color(Palette.INK, alpha))
	draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(color, alpha))
	draw_set_transform(Vector2.ZERO)
