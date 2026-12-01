class_name ComboStep
extends Resource
## One swing in a weapon's combo chain: timing, hitbox, damage and how it looks.

enum SweepShape { ARC, LONG_ARC, STAB, CHOP, CROSS }

## Pose before the hitbox turns on.
@export var windup_pose := &"wind"
## Pose while the hitbox is live.
@export var pose := &"slash"
## Whole swing, from wind-up to the end of recovery.
@export var attack_time := 0.28
## The hitbox is live while active_from <= time < active_to.
@export var active_from := 0.05
@export var active_to := 0.18
@export var hitbox_size := Vector2(76, 40)
## Hitbox while crouching.
@export var hitbox_size_low := Vector2(76, 22)
## Hitbox centre distance in front of the feet.
@export var reach := 30.0
## Raises the hitbox and trail, for upward swings.
@export var lift := 0.0
## Multiplies attack for this swing's damage.
@export var damage_mult := 1.0
## x is pushed away from the attacker, y is applied as is (negative = up).
@export var knockback := Vector2(170, -90)
## Keeps the player's horizontal position and facing while this step plays.
@export var lock_move := false
## Marks a hit for the sickle's pull response.
@export var pull := false
## Lets this step interrupt an armored charge.
@export var breaks_armor := false
## Freeze on hit, seconds, for both the player and the enemy struck. Kills freeze longer.
@export var hitstop := 0.04
## Camera shake in pixels when this swing lands. 0 = only kills shake.
@export var shake := 0.0
@export var sweep_shape := SweepShape.ARC
@export var sweep_radius := 49.0
@export var sweep_radius_low := 34.0
## Trail rotation in degrees; negative tilts it upward.
@export var sweep_angle := 0.0
## Offset in facing-relative pixels, independent of the hitbox lift.
@export var sweep_offset := Vector2.ZERO
@export var sweep_reverse := false
## Forward step of the body while the hitbox is live, in pixels.
@export var lunge := 0.0


func is_active(time: float) -> bool:
	return time >= active_from and time < active_to


## Pose at `time`: wind-up pose, swing pose, then recover.
func pose_at(time: float) -> StringName:
	if time < active_from:
		return windup_pose
	return pose if time < active_to else &"recover"
