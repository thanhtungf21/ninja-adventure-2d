class_name WeaponProfile
extends Resource
## How a weapon fights: its combo chain and how skills scale with it.
## Several weapon items can share one profile.

enum Type { UNARMED, SWORD, STAFF, SABERS, SPEAR, SICKLE, GLAIVE }

@export var type := Type.SWORD
## Swings in order. Pressing attack again within combo_window moves to the next one.
@export var steps: Array[ComboStep] = []
## Seconds after a swing ends during which the next press continues the chain.
@export var combo_window := 0.25
## Multiplies attack for skill damage, so skills stay even across fast and slow weapons.
@export var skill_scale := 1.0
@export var sweep_color := Color("#fbebc2")
@export var sweep_edge_color := Color("#dabd8f")


## Step at `index`, wrapping past the end of the chain.
func step(index: int) -> ComboStep:
	return steps[index % steps.size()]
