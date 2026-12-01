class_name EnemyData
extends Resource
## Tuning numbers for one enemy type.

@export var display_name := ""
@export var max_health := 20
@export var damage := 8
@export var move_speed := 30.0
## Horizontal speed while the attack is active (lunge or charge).
@export var attack_speed := 0.0
## Sees the target when |dx| < x and |dy| < y.
@export var detect_range := Vector2(90, 60)
## Starts winding up when the target is this close horizontally.
@export var attack_range := 40.0
@export var windup_time := 0.9
@export var active_time := 0.25
@export var recover_time := 1.0
## Minimum wait before the next attack, also applied after being interrupted.
@export var attack_cooldown := 2.0
## Damage absorbed before an attack is interrupted. 0 = every hit interrupts.
@export var poise := 0
## When true the active attack cannot be interrupted (still takes damage).
@export var armored_attack := false
@export var hitstun_time := 0.5
## After an interrupt, further hits cannot interrupt for this long.
@export var stagger_grace := 0.3
@export var parry_stun := 1.5
@export var blocked_time := 0.6
@export var knockback := Vector2(180, -120)
## Multiplier on knockback this enemy receives.
@export var knockback_taken := 0.6
## How far past its patrol range it may chase or charge.
@export var leash_margin := 45.0
@export var body_size := Vector2(30, 24)
@export var hitbox_size := Vector2(34, 22)
## Hitbox centre relative to the feet; x is mirrored by facing.
@export var hitbox_offset := Vector2(16, -12)
## Colours of the bits that fly off when struck (cap pieces, bark chips, sap).
@export var hit_colors := PackedColorArray([Color("#f2dcb2")])
@export var xp := 10
@export var loot_items: Array[ItemData] = []
## Drop chance per entry of loot_items, 0..1.
@export var loot_chances := PackedFloat32Array()
