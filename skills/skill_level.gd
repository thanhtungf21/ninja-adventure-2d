class_name SkillLevel
extends Resource
## Numbers for one level of a skill.

@export var mana_cost := 10.0
@export var cooldown := 1.0
## Damage = attack * multiplier + flat.
@export var multiplier := 1.0
@export var flat := 0
## DASH: speed in px/s · PROJECTILE: speed in px/s · HEAL: fraction of max health.
@export var power := 0.0
## PROJECTILE: stars per throw.
@export var count := 1
## PROJECTILE: extra targets each star passes through.
@export var pierce := 0
## SLASH: hitbox scale.
@export var area_scale := 1.0
@export var required_level := 1
## Skill points to reach this level.
@export var cost := 1
