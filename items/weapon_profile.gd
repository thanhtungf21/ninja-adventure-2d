class_name WeaponProfile
extends Resource
## How a weapon swings: timing, reach and the slash drawn on screen.
## Several weapon items can share one profile. Defaults match the original sword.

enum Type { UNARMED, SWORD }
## Trail drawn while the hitbox is live. See art/slash_fx.gd.
enum SweepShape { ARC, LONG_ARC, STAB, CHOP }

@export var type := Type.SWORD
## Whole basic attack, from wind-up to the end of recovery.
@export var attack_time := 0.28
## The hitbox is live while active_from <= time < active_to.
@export var active_from := 0.05
@export var active_to := 0.18
@export var hitbox_size := Vector2(76, 40)
## Hitbox while crouching.
@export var hitbox_size_low := Vector2(76, 22)
## Hitbox centre distance in front of the feet.
@export var reach := 30.0
## x is pushed away from the attacker, y is applied as is (negative = up).
@export var knockback := Vector2(170, -90)
## Multiplies attack for skill damage, so skills stay even across fast and slow weapons.
@export var skill_scale := 1.0
## Freeze on hit, seconds, for both the player and the enemy struck. Kills freeze longer.
@export var hitstop := 0.04
## Camera shake in pixels when a hit lands. 0 = only kills shake.
@export var shake := 0.0
@export var sweep_shape := SweepShape.ARC
@export var sweep_radius := 49.0
@export var sweep_radius_low := 34.0
@export var sweep_color := Color("#fbebc2")
@export var sweep_edge_color := Color("#dabd8f")


func is_active(time: float) -> bool:
	return time >= active_from and time < active_to


## Phase of the swing at `time`: wind, slash or recover.
func pose_at(time: float) -> StringName:
	if time < active_from:
		return &"wind"
	return &"slash" if time < active_to else &"recover"
