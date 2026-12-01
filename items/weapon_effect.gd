class_name WeaponEffect
extends Resource
## Immutable configuration shared by all copies of a weapon.

enum Kind { BLEED, STUN, SLOW, ROOT, LAUNCH, POISON }
enum Trigger { ON_HIT, ON_FINISHER }

@export var kind := Kind.BLEED
@export var trigger := Trigger.ON_HIT
## Damage per stack, movement reduction (0–1), or upward launch speed.
@export var power := 0.0
@export var interval := 0.0
@export var duration := 0.0
@export var max_stacks := 1
@export var cooldown := 0.0
