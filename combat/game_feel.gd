class_name GameFeel
extends RefCounted
## Combat feedback preferences, stored separately from game progress.

enum Particles { OFF, REDUCED, FULL }
enum BloodStyle { MATERIAL, RED }
enum Option { SHAKE, HITSTOP, PARTICLES, NUMBERS, BLOOD }

const SECTION := "combat_feedback"
const KEYS := ["screen_shake", "hitstop", "particles", "damage_numbers", "blood_style"]
const DEFAULTS := [1, 1, Particles.FULL, 1, BloodStyle.MATERIAL]
const CHOICE_COUNTS := [2, 2, 3, 2, 2]
static var settings_path := "user://game_feel.cfg"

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


static func get_option(option: int) -> int:
	match option:
		Option.SHAKE: return int(screen_shake)
		Option.HITSTOP: return int(hitstop)
		Option.PARTICLES: return particles
		Option.NUMBERS: return int(damage_numbers)
		Option.BLOOD: return blood_style
		_: return 0


static func set_option(option: int, value: int) -> void:
	match option:
		Option.SHAKE: screen_shake = bool(value)
		Option.HITSTOP: hitstop = bool(value)
		Option.PARTICLES: particles = value as Particles
		Option.NUMBERS: damage_numbers = bool(value)
		Option.BLOOD: blood_style = value as BloodStyle


static func load_preferences() -> void:
	var config := ConfigFile.new()
	var loaded := config.load(settings_path) == OK
	for option in range(KEYS.size()):
		var fallback: int = DEFAULTS[option]
		var saved: Variant = config.get_value(SECTION, KEYS[option], fallback) if loaded else fallback
		var value: int = saved if saved is int and saved >= 0 and saved < CHOICE_COUNTS[option] else fallback
		set_option(option, value)


static func save_preferences() -> Error:
	var config := ConfigFile.new()
	for option in range(KEYS.size()):
		config.set_value(SECTION, KEYS[option], get_option(option))
	var temporary := settings_path + ".tmp"
	var result := config.save(temporary)
	if result == OK:
		result = DirAccess.rename_absolute(temporary, settings_path)
	return result
