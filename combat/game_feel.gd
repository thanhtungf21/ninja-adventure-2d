class_name GameFeel
extends RefCounted
## Impact feedback switches. A settings menu can flip these; tests can turn them off.

enum Particles { OFF, REDUCED, FULL }
enum BloodStyle { MATERIAL, RED }

## Camera shake on heavy hits and kills. Off for players sensitive to motion.
static var screen_shake := true
## Short freeze of attacker and target when a hit lands.
static var hitstop := true
## Bits flying from hits. REDUCED halves the count.
static var particles := Particles.FULL
## Damage numbers rising from whoever was hit.
static var damage_numbers := true
## MATERIAL colours bits by what was hit (cap, bark); RED makes everything bleed.
static var blood_style := BloodStyle.MATERIAL
