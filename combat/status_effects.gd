class_name StatusEffects
extends Node
## Runtime clocks belong to the target, separately from the weapon resources.

signal ticked(damage: int, kind: WeaponEffect.Kind)

const EPSILON := 0.00001

class ActiveEffect:
	var config: WeaponEffect
	var remaining: float
	var until_tick: float
	var stacks := 1

	func _init(effect: WeaponEffect) -> void:
		config = effect
		remaining = effect.duration
		until_tick = effect.interval

var _active: Dictionary[WeaponEffect.Kind, ActiveEffect] = {}
var _cooldowns: Dictionary[WeaponEffect.Kind, float] = {}


func apply(effect: WeaponEffect) -> bool:
	if _cooldowns.has(effect.kind):
		return false
	if effect.cooldown > 0.0:
		_cooldowns[effect.kind] = effect.cooldown
	if effect.duration > 0.0:
		var current := _active.get(effect.kind) as ActiveEffect
		if current == null:
			_active[effect.kind] = ActiveEffect.new(effect)
		else:
			current.config = effect
			current.remaining = effect.duration
			current.stacks = mini(current.stacks + 1, effect.max_stacks)
	return true


## Driven by Enemy so clocks honor that enemy's hitstop and the scene's pause.
func advance(delta: float) -> void:
	for kind in _cooldowns.keys():
		_cooldowns[kind] -= delta
		if _cooldowns[kind] <= EPSILON:
			_cooldowns.erase(kind)
	for kind in _active.keys():
		var current := _active[kind]
		var effect := current.config
		if effect.interval > 0.0:
			current.until_tick -= minf(delta, current.remaining)
			while current.until_tick <= EPSILON:
				current.until_tick += effect.interval
				ticked.emit(roundi(effect.power * current.stacks), kind)
				# A lethal tick can clear all effects synchronously.
				if not _active.has(kind):
					return
		current.remaining -= delta
		if current.remaining <= EPSILON:
			_active.erase(kind)


func stacks(kind: WeaponEffect.Kind) -> int:
	return _active[kind].stacks if _active.has(kind) else 0


func speed_scale() -> float:
	if _active.has(WeaponEffect.Kind.ROOT):
		return 0.0
	var slow := _active.get(WeaponEffect.Kind.SLOW) as ActiveEffect
	return 1.0 - clampf(slow.config.power, 0.0, 1.0) if slow != null else 1.0


func clear() -> void:
	_active.clear()
	_cooldowns.clear()
