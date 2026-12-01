extends SceneTree
## Headless smoke test. Run from the project root:
##   godot --headless --path . --script res://tests/smoke.gd

const FOREST := preload("res://demo/forest.tscn")
const HAT := preload("res://items/data/cloth_hat.tres")
const BOOTS := preload("res://items/data/grass_boots.tres")
const POTION := preload("res://items/data/small_potion.tres")
const SHARD := preload("res://items/data/bark_shard.tres")
const BAMBOO := preload("res://items/data/bamboo_sword.tres")
const WOODEN := preload("res://items/data/wooden_sword.tres")
const STAFF := preload("res://items/data/bamboo_staff.tres")
const IRONWOOD := preload("res://items/data/ironwood_staff.tres")
const GOLD_SWORD := preload("res://items/data/gold_bamboo_sword.tres")
const THUNDER := preload("res://items/data/thunder_staff.tres")
const ActorArt := preload("res://art/actor_art.gd")

var world: Node2D
var ninja: Ninja
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	SaveGame.path = "user://smoke_save.json"
	GameFeel.settings_path = "user://smoke_game_feel.cfg"
	SaveGame.erase()
	if FileAccess.file_exists(GameFeel.settings_path):
		DirAccess.remove_absolute(GameFeel.settings_path)
	change_scene_to_packed(FOREST)
	await create_timer(0.2).timeout
	world = current_scene
	ninja = world.ninja
	world.rng.seed = 7

	await test_starting_weapons()
	await test_new_weapon_chains()
	await test_basics()
	await test_weapon_profile()
	await test_combo()
	await test_staff()
	await test_weapon_quality()
	test_periodic_effects()
	await test_enemy_effects()
	await test_game_feel()
	await test_impact_fx()
	await test_mushroom_interrupt()
	await test_items_and_stats()
	await test_beetle_combat()
	await test_block()
	await test_skill_levels()
	await test_menu()
	await test_combat_settings()
	await test_bag_full()
	await test_speed_cap_and_gap()
	await test_traversal()
	await test_save_load()
	await test_broken_save()
	await test_exit()
	await test_fresh_game_swim()
	await test_practice_mode()
	SaveGame.erase()

	if failures == 0:
		print("PASS: all checks")
		quit(0)
	else:
		printerr("FAILED: %d" % failures)
		quit(1)


# --- Sections ---------------------------------------------------------------------

func test_starting_weapons() -> void:
	var starters := {
		"grass_sickle": 340.0,
		"stream_sabers": 590.0,
		"bamboo_spear": 780.0,
		"wood_glaive": 1150.0,
	}
	check(world.pickups().size() == starters.size(), "new game places four starter weapons")
	for id in starters:
		var item := ItemDB.find(id)
		var pickup := find_pickup(item)
		check(pickup != null and pickup.position == Vector2(starters[id], world.GROUND_Y - 16.0),
			"%s lies at its planned position" % id)
		check_balance(item.weapon, id, item.attack)
	await reload()
	check(world.pickups().size() == starters.size(), "loading starter weapons does not duplicate the pickups")

	var new_game := SaveGame.read()
	var old_game := new_game.duplicate(true)
	old_game["pickups"] = []
	check(SaveGame.write(old_game), "older progress fixture saves without starter weapons")
	await reload()
	check(world.pickups().is_empty(), "existing progress does not seed starter weapons")
	check(SaveGame.write(new_game), "restore the new-game fixture")
	await reload()

	var glaive := ItemDB.find("wood_glaive")
	var worn := ninja.equipment.get_item(ItemData.Slot.WEAPON)
	ninja.equipment.set_item(ItemData.Slot.WEAPON, glaive)
	ninja._start_attack()
	var x_before := ninja.position.x
	Input.action_press("move_left")
	await frames(4)
	Input.action_release("move_left")
	check(is_equal_approx(ninja.position.x, x_before) and ninja.facing > 0.0 and ninja.attack_box.breaks_armor,
		"glaive keeps position and facing while winding up and passes the armor flag")
	ninja._end_action()
	ninja.equipment.set_item(ItemData.Slot.WEAPON, worn)


func test_basics() -> void:
	freeze_others(null)
	check(ninja.is_on_floor(), "spawn on ground")
	check(ninja.health.current == 100 and ninja.health.max_health == 100, "100 health at start")
	check(ninja.caster.mana == 50.0, "full mana")
	check(ninja.stats.attack == 10, "wooden sword gives 10 attack")
	await tap("skill_1")
	check(not ninja.is_dashing() and ninja.caster.mana == 50.0, "dash locked at spawn, no mana spent")

	await settle(Vector2(200, world.GROUND_Y - 2))
	var low := await jump_peak(2)
	await settle(Vector2(200, world.GROUND_Y - 2))
	var high := await jump_peak(30)
	check(high < low - 20.0, "holding jump goes higher")

	for key in [KEY_W, KEY_UP]:
		await settle(Vector2(200, world.GROUND_Y - 2))
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.pressed = true
		Input.parse_input_event(event)
		await frames(5)
		check(not ninja.is_on_floor() and ninja.velocity.y < 0.0,
			"physical %s key jumps from land" % OS.get_keycode_string(key))
		event = event.duplicate()
		event.pressed = false
		Input.parse_input_event(event)
		await frames(2)
		check(not ninja.jump_cut_armed, "releasing the alternate jump key cuts the jump")

	await settle(Vector2(200, world.GROUND_Y - 2))
	Input.action_press("crouch")
	Input.action_press("move_right")
	await frames(30)
	check(ninja.crouching and ninja.body_shape.size.y == 22.0, "crouch shrinks body")
	check(absf(ninja.velocity.x) <= ninja.stats.move_speed * Ninja.CROUCH_FACTOR + 0.1, "crouch walks slowly")
	Input.action_release("move_right")
	Input.action_release("crouch")
	await frames(2)
	check(not ninja.crouching, "stand up after release")

	var ceiling := StaticBody2D.new()
	var lid := CollisionShape2D.new()
	var lid_shape := RectangleShape2D.new()
	lid_shape.size = Vector2(80, 10)
	lid.shape = lid_shape
	ceiling.add_child(lid)
	ceiling.position = Vector2(270, world.GROUND_Y - 35)
	world.add_child(ceiling)
	await settle(Vector2(200, world.GROUND_Y - 2))
	Input.action_press("crouch")
	Input.action_press("move_right")
	await frames(45)
	Input.action_release("move_right")
	Input.action_release("crouch")
	await frames(3)
	check(ninja.crouching, "stays crouched under low ceiling")
	await tap("jump", 4)
	check(ninja.crouching and ninja.is_on_floor(), "cannot jump into low ceiling")
	ceiling.queue_free()
	await frames(3)
	check(not ninja.crouching, "stands once ceiling is gone")


func test_weapon_profile() -> void:
	var sword := WOODEN.weapon
	check(sword != null and BAMBOO.weapon == sword, "both swords share the sword profile")
	check(ninja.weapon_profile == sword, "worn wooden sword drives the swing")
	check(sword.steps.size() == 3, "sword chain has 3 steps")
	var first := sword.step(0)
	check(first.attack_time == 0.28 and first.active_from == 0.05 and first.active_to == 0.18, "first sword step keeps original timing")
	check(first.pose_at(0.0) == &"wind" and first.pose_at(0.1) == &"slash" and first.pose_at(0.2) == &"recover", "swing poses follow step timing")
	var chain_damage := 0.0
	var chain_time := 0.0
	for step in sword.steps:
		chain_damage += 10.0 * step.damage_mult
		chain_time += step.attack_time
	check(absf(chain_damage / chain_time - 10.0 / 0.28) < 1.5, "sword chain DPS stays near single swing (%.1f)" % (chain_damage / chain_time))
	check_balance(sword, "sword", WOODEN.attack)
	ninja.equipment.set_item(ItemData.Slot.WEAPON, null)
	check(ninja.weapon_profile == Ninja.UNARMED, "empty weapon slot falls back to unarmed")
	ninja.equipment.set_item(ItemData.Slot.WEAPON, WOODEN)
	ninja.facing = 1.0
	ninja._start_attack()
	check(ninja.attack_box.shape.size == first.hitbox_size and is_equal_approx(ninja.attack_box.collider.position.x, first.reach), "attack box uses step size and reach")
	check(ninja.attack_box.knockback == first.knockback, "attack knockback comes from step")
	ninja._end_action()
	ninja._break_combo()


func test_combo() -> void:
	freeze_others(null)
	ninja.facing = 1.0
	var sword := WOODEN.weapon
	# Press once per swing, after it goes live: the chain walks 1 → 2 → 3 → 1.
	var seen: Array[int] = []
	for press in range(4):
		await tap("attack", 0)
		seen.append(ninja.combo_index)
		await wait_for(func() -> bool: return ninja.action == Ninja.Action.ATTACK and ninja.action_time >= ninja.swing.active_from, 30)
		if press < 3:
			Input.action_press("attack")
			await frames(1)
			Input.action_release("attack")
		await wait_for(func() -> bool: return ninja.action == Ninja.Action.ATTACK and ninja.combo_index != seen[-1] or ninja.action == Ninja.Action.NONE, 40)
	check(seen.slice(0, 3) == [0, 1, 2], "chain runs steps 1, 2, 3 (%s)" % str(seen))
	await frames(40)
	check(ninja.action == Ninja.Action.NONE, "chain stops after the finisher")

	await tap("attack", 0)
	check(ninja.combo_index == 0, "fresh press after the chain starts at step 1")
	await frames(40)
	await tap("attack", 0)
	check(ninja.combo_index == 0, "press after the combo window restarts the chain")
	await frames(30)

	await tap("attack", 0)
	Input.action_press("attack")
	await frames(1)
	Input.action_release("attack")
	check(not ninja.combo_queued, "press before the swing goes live does not queue")
	await frames(30)
	ninja._break_combo()

	ninja._start_attack()
	ninja._end_action()
	ninja.combo_timer = 0.2
	ninja.combo_next = 2
	ninja._start_attack()
	var finisher_damage := ninja.attack_box.damage
	check(ninja.is_finisher() and finisher_damage == roundi(ninja.stats.attack * 1.3), "finisher deals ×1.3 (%d)" % finisher_damage)
	ninja._begin(Ninja.Action.HURT, 0.01)
	check(ninja.combo_timer == 0.0 and ninja.combo_next == 0, "getting hit breaks the chain")
	await frames(3)


## Balance rules from docs/design/weapons.md 4.3, checked for every weapon profile.
## `weapon_attack` is the common-quality item's attack bonus for that type.
func check_balance(profile: WeaponProfile, label: String, weapon_attack: int) -> void:
	var sword := WOODEN.weapon
	var chain_dps := func(p: WeaponProfile, attack: float) -> float:
		var damage := 0.0
		var time := 0.0
		for step in p.steps:
			damage += roundi(attack * step.damage_mult)
			time += step.attack_time
		return damage / time
	var attack := 5.0 + weapon_attack
	var ratio: float = chain_dps.call(profile, attack) / chain_dps.call(sword, 10.0)
	check(ratio >= 0.8 and ratio <= 1.35, "%s chain DPS is 0.8–1.35× sword (%.2f)" % [label, ratio])
	var first := profile.step(0)
	check(first.active_from < 0.30, "%s can interrupt a beetle wind-up" % label)
	var edge := first.reach + first.hitbox_size.x / 2.0
	if edge > 90.0:
		check(first.attack_time - first.active_to >= 0.15, "%s long reach pays with ≥0.15s recovery" % label)
	var whirl := roundi(attack * profile.skill_scale * 1.5)
	check(whirl >= 13 and whirl <= 18, "%s keeps Chém Xoáy at 13–18 (%d)" % [label, whirl])


func test_staff() -> void:
	var profile := STAFF.weapon
	check(profile != null and IRONWOOD.weapon == profile, "both staffs share the staff profile")
	check(profile.type == WeaponProfile.Type.STAFF and profile.steps.size() == 2, "staff has a 2-step chain")
	check(ItemDB.find("bamboo_staff") == STAFF and ItemDB.find("ironwood_staff") == IRONWOOD, "staffs are in ItemDB for saves")
	check_balance(profile, "staff", STAFF.attack)
	check(ActorArt.uses_loose_sprite(STAFF) and not ActorArt.uses_loose_sprite(WOODEN), "staff draws a loose sprite, swords keep the atlas")

	ninja.equipment.set_item(ItemData.Slot.WEAPON, STAFF)
	check(ninja.weapon_profile == profile and ninja.stats.attack == 12, "Côn Tre gives 12 attack")
	ninja.facing = 1.0
	ninja._start_attack()
	var box := ninja.attack_box
	check(box.shape.size == Vector2(112, 36) and is_equal_approx(box.collider.position.x + box.shape.size.x / 2.0, 102.0), "staff sweep reaches 102 px")
	ninja._end_action()
	ninja.combo_timer = 0.2
	ninja.combo_next = 1
	ninja._start_attack()
	var back := box.collider.position.x - box.shape.size.x / 2.0
	check(back <= -29.0 and ninja.is_finisher() and box.damage == roundi(12 * 1.2), "overhead sweep covers behind and deals ×1.2")
	ninja._end_action()
	ninja._break_combo()
	var level := SkillLevel.new()
	level.multiplier = 1.5
	check(ninja.skill_damage(level) == roundi(12 * 0.95 * 1.5), "staff skill scale 0.95")

	var saved := ninja.equipment.to_save()
	ninja.equipment.load_save(saved)
	check(ninja.equipment.get_item(ItemData.Slot.WEAPON) == STAFF, "equipped staff survives save and load")
	ninja.equipment.set_item(ItemData.Slot.WEAPON, WOODEN)
	await frames(2)


func test_new_weapon_chains() -> void:
	world.save_progress()
	var saved := SaveGame.read()
	world.loading = true
	for pair in [["stream_sabers", "steel_sabers"], ["bamboo_spear", "iron_spear"],
			["grass_sickle", "steel_sickle"], ["wood_glaive", "steel_glaive"]]:
		var common := ItemDB.find(pair[0])
		var good := ItemDB.find(pair[1])
		check(good != null and good.rarity == ItemData.Rarity.GOOD and good.weapon == common.weapon,
			"%s shares its common weapon's profile and loads as Good" % pair[1])
		ninja.equipment.set_item(ItemData.Slot.WEAPON, good)
		ninja.equipment.load_save(ninja.equipment.to_save())
		check(ninja.equipment.get_item(ItemData.Slot.WEAPON) == good, "%s round-trips through equipment saves" % pair[1])

	var spot := Vector2(610, world.GROUND_Y)
	for enemy in world.enemies:
		enemy.retire()
	await settle(spot)
	ninja.facing = 1.0
	var beetle := Beetle.new(world.BEETLE, spot + Vector2(48, 0), 545.0, 740.0)
	world.add_child(beetle)
	beetle.set_physics_process(false)
	var mushroom := Mushroom.new(world.MUSHROOM, spot + Vector2(110, 0), 545.0, 740.0)
	world.add_child(mushroom)
	mushroom.set_physics_process(false)

	ninja.equipment.set_item(ItemData.Slot.WEAPON, ItemDB.find("stream_sabers"))
	await tap("attack", 0)
	var indices: Array[int] = []
	for step in range(4):
		indices.append(ninja.combo_index)
		if step == 3:
			break
		await wait_for(func() -> bool: return ninja.attack_box.active, 20)
		await tap("attack", 0)
		await wait_for(func() -> bool: return ninja.combo_index == step + 1, 35)
	check(indices == [0, 1, 2, 3], "sabers chain four attacks from input (%s)" % str(indices))
	check(ninja.is_finisher() and ninja.swing.sweep_shape == ComboStep.SweepShape.CROSS
		and ninja.attack_box.damage == 12 and ninja.attack_box.knockback.x == 200.0,
		"sabers finish with a heavier cross slash")
	await frames(40)
	check(beetle.health.current == 1, "four common saber hits leave the 40 HP beetle at 1 HP")
	await tap("attack", 0)
	check(ninja.combo_index == 0, "sabers restart from swing one")
	await frames(28)
	check(beetle.is_defeated(), "the fifth saber hit defeats the beetle")
	await tap("attack", 35)
	await tap("attack", 0)
	check(ninja.combo_index == 0, "a late saber press restarts the chain")
	await frames(30)

	ninja.equipment.set_item(ItemData.Slot.WEAPON, ItemDB.find("bamboo_spear"))
	var high_target := Hurtbox.new(Layers.ENEMY_HURTBOX, Vector2(10, 10), Vector2.ZERO)
	high_target.position = spot + Vector2(110, -40)
	world.add_child(high_target)
	await tap("attack", 0)
	var shape := ninja.attack_box.shape.size
	var center := ninja.attack_box.collider.position
	check(shape == Vector2(120, 20) and center == Vector2(60, -20), "spear covers x 0–120 and y −30…−10")
	await wait_for(func() -> bool: return ninja.attack_box.active, 20)
	check(ninja.visual_pose() == &"thrust" and high_target not in ninja.attack_box.get_overlapping_areas(),
		"spear thrust pose is active and the raised hurtbox is outside the hit area")
	await frames(35)
	check(mushroom.health.current == 9, "spear strikes a grounded mushroom 110 px away")
	high_target.queue_free()

	ninja.equipment.set_item(ItemData.Slot.WEAPON, ItemDB.find("grass_sickle"))
	for distance in [60.0, 20.0, -60.0]:
		mushroom.health.refill()
		hold(mushroom, spot.x + distance)
		mushroom.set_physics_process(true)
		ninja.facing = signf(distance)
		ninja.combo_timer = 0.2
		ninja.combo_next = 1
		await tap("attack", 22)
		var expected := minf(absf(distance), 28.0) * signf(distance)
		var actual := mushroom.position.x - spot.x
		check(mushroom.health.current == 8 and absf(actual - expected) <= 4.0,
			"sickle pulls from %s px to %s px (actual %.1f)" % [distance, expected, actual])
		await frames(10)

	beetle.revive()
	charge_at(beetle, spot.x + 50.0, 1.0)
	ninja.facing = 1.0
	ninja.combo_timer = 0.2
	ninja.combo_next = 1
	await tap("attack", 25)
	check(beetle.health.current == 28 and beetle.phase == Enemy.Phase.ATTACK
		and is_equal_approx(beetle.position.x, spot.x + 50.0), "armored beetle takes sickle damage and resists the pull")

	ninja.equipment.set_item(ItemData.Slot.WEAPON, ItemDB.find("wood_glaive"))
	mushroom.health.refill()
	hold(mushroom, spot.x + 45.0)
	await frames(5)
	await tap("attack", 0)
	Input.action_press("move_left")
	var active := await wait_for(func() -> bool: return ninja.attack_box.active, 20)
	check(active and is_equal_approx(ninja.position.x, spot.x) and ninja.facing == 1.0,
		"glaive stays planted and facing forward when the hitbox goes live")
	Input.action_release("move_left")
	await frames(20)
	check(beetle.phase == Enemy.Phase.HITSTUN and not beetle.hitbox.active and beetle.health.current == 8,
		"glaive breaks a charging beetle's armor and disables its hitbox")
	check(mushroom.is_defeated(), "common glaive defeats a full-health mushroom in one attack")
	check(SaveGame.write(saved), "restore the save before the weapon trials")
	await reload()
	await frames(8)


func test_weapon_quality() -> void:
	check(BAMBOO.rarity == ItemData.Rarity.GOOD and IRONWOOD.rarity == ItemData.Rarity.GOOD,
		"serialized rarity 1 still loads as Good for old items")
	check(GOLD_SWORD.rarity == ItemData.Rarity.RARE and GOLD_SWORD.weapon == WOODEN.weapon and GOLD_SWORD.effects.is_empty(),
		"golden bamboo sword shares the combo and gains only damage")
	var worn := ninja.equipment.get_item(ItemData.Slot.WEAPON)
	var beetle: Beetle = world.guard_beetle
	var other: Beetle = world.quest_beetle
	ninja.equipment.set_item(ItemData.Slot.WEAPON, THUNDER)
	ninja._break_combo()
	ninja._start_attack()
	beetle._enter(Enemy.Phase.WINDUP, 10.0)
	beetle.hurtbox.receive(ninja.attack_box)
	check(beetle.statuses.stacks(WeaponEffect.Kind.STUN) == 0, "Thunder Staff opens without an effect")
	ninja._end_action()
	ninja._start_attack()
	var damage := ninja.attack_box.damage
	ninja.equipment.set_item(ItemData.Slot.WEAPON, GOLD_SWORD)
	check(ninja.swing_item == THUNDER and ninja.attack_box.damage == damage and ninja.attack_box.finisher,
		"swap during a finisher keeps damage, weapon and trigger")
	beetle.health.refill()
	beetle._enter(Enemy.Phase.ATTACK, 10.0)
	beetle.hurtbox.receive(ninja.attack_box)
	check(beetle.phase == Enemy.Phase.ATTACK and beetle.statuses.stacks(WeaponEffect.Kind.STUN) == 0,
		"the finisher respects charging armor")
	beetle.health.refill()
	beetle._enter(Enemy.Phase.WINDUP, 10.0)
	beetle.hurtbox.receive(ninja.attack_box)
	check(beetle.phase == Enemy.Phase.STUNNED and is_equal_approx(beetle.timer, 0.8) and not beetle.hitbox.active,
		"the finisher cancels windup and stuns for 0.8 seconds")
	other._enter(Enemy.Phase.WINDUP, 10.0)
	other.hurtbox.receive(ninja.attack_box)
	check(other.statuses.stacks(WeaponEffect.Kind.STUN) == 1, "stun cooldown belongs to each enemy")
	beetle.statuses.advance(0.8)
	beetle.health.refill()
	beetle._enter(Enemy.Phase.WINDUP, 10.0)
	beetle.hurtbox.receive(ninja.attack_box)
	check(beetle.statuses.stacks(WeaponEffect.Kind.STUN) == 0, "a second stun waits for the full cooldown")
	beetle.statuses.advance(2.2)
	beetle.health.refill()
	beetle.hurtbox.receive(ninja.attack_box)
	check(beetle.statuses.stacks(WeaponEffect.Kind.STUN) == 1, "stun can apply after 3 seconds")
	ninja._end_action()
	ninja.equipment.set_item(ItemData.Slot.WEAPON, worn)
	beetle.revive()
	other.revive()
	freeze_others(null)
	await frames(3)


func test_periodic_effects() -> void:
	var effects := StatusEffects.new()
	var ticks: Array[int] = []
	effects.ticked.connect(func(damage: int, _kind: WeaponEffect.Kind) -> void: ticks.append(damage))
	var bleed := WeaponEffect.new()
	bleed.power = 1.0
	bleed.duration = 2.5
	bleed.interval = 1.0
	bleed.max_stacks = 5
	for index in range(7):
		effects.apply(bleed)
	effects.advance(0.75)
	effects.apply(bleed)
	effects.advance(0.25)
	check(ticks == [5], "bleed caps at five and refreshing keeps the next tick")
	effects.advance(2.25)
	check(ticks == [5, 5, 5] and effects.stacks(WeaponEffect.Kind.BLEED) == 0, "bleed expires after refreshed duration")

	var poison := WeaponEffect.new()
	poison.kind = WeaponEffect.Kind.POISON
	poison.power = 2.0
	poison.duration = 3.0
	poison.interval = 0.5
	ticks.clear()
	effects.apply(poison)
	effects.apply(poison)
	effects.advance(3.0)
	check(ticks == [2, 2, 2, 2, 2, 2], "poison does 12 total including the last tick, with no stacking")

	var slow := WeaponEffect.new()
	slow.kind = WeaponEffect.Kind.SLOW
	slow.duration = 1.5
	slow.power = 0.5
	var bind := WeaponEffect.new()
	bind.kind = WeaponEffect.Kind.ROOT
	bind.duration = 0.6
	bind.cooldown = 3.0
	effects.apply(slow)
	effects.apply(bind)
	check(effects.speed_scale() == 0.0, "root overrides slow")
	effects.advance(0.6)
	check(effects.speed_scale() == 0.5 and not effects.apply(bind), "slow remains after root, which has a cooldown")
	effects.advance(0.9)
	check(effects.speed_scale() == 1.0, "slow expires independently")
	effects.free()


func test_enemy_effects() -> void:
	var spawn := Vector2(1250.0, world.GROUND_Y)
	var victim := Beetle.new(world.guard_beetle.data, spawn, 1190.0, 1300.0)
	world.add_child(victim)
	victim._enter(Enemy.Phase.WINDUP, 10.0)
	var box := Hitbox.new(Layers.ENEMY_HURTBOX)
	var launch := WeaponEffect.new()
	launch.kind = WeaponEffect.Kind.LAUNCH
	launch.power = 260.0
	box.knockback = Vector2.ZERO
	box.weapon_effects = [launch]
	box.damage = 1
	victim.poise_left = 10
	victim.hurtbox.receive(box)
	check(not victim.launched, "launch requires an interrupt")
	victim._enter(Enemy.Phase.ATTACK, 10.0)
	victim.hurtbox.receive(box)
	check(not victim.launched and victim.phase == Enemy.Phase.ATTACK, "an ordinary hit cannot launch through armor")
	box.breaks_armor = true
	victim.hurtbox.receive(box)
	check(victim.launched and victim.velocity.y == -260.0 and victim.phase == Enemy.Phase.HITSTUN,
		"armor-breaking hit can launch a charging beetle")
	await frames(5)
	check(victim.position.y < spawn.y and victim.launched, "launch lifts the enemy off the ground")
	await wait_for(func() -> bool: return not victim.launched, 60)
	check(victim.is_on_floor() and not victim.launched, "landing clears launch")
	var defeats: Array[Enemy] = []
	victim.defeated.connect(func(enemy: Enemy) -> void: defeats.append(enemy))
	var poison := WeaponEffect.new()
	poison.kind = WeaponEffect.Kind.POISON
	poison.power = 2.0
	poison.duration = 3.0
	poison.interval = 0.5
	victim._enter(Enemy.Phase.ATTACK, 10.0)
	victim.statuses.apply(poison)
	var hp := victim.health.current
	victim.statuses.advance(0.5)
	check(victim.health.current == hp - 2 and victim.phase == Enemy.Phase.ATTACK and victim.hitstop == 0.0,
		"poison damages through armor without changing the active attack or adding hitstop")
	victim.health.damage(victim.health.current - 1)
	victim.statuses.advance(0.5)
	check(victim.is_defeated() and defeats.size() == 1, "a lethal tick follows the normal defeat path once")
	victim.revive()
	check(victim.statuses.stacks(WeaponEffect.Kind.POISON) == 0 and not victim.launched, "revive clears combat effects")
	victim.queue_free()
	box.free()
	await frames(2)


func test_game_feel() -> void:
	var beetle: Beetle = world.guard_beetle
	var shakes: Array[float] = []
	var record := func(strength: float) -> void: shakes.append(strength)
	ninja.impact.connect(record)
	var hits: Array = []
	var log_hit := func(point: Vector2, dir: float, enemy: Enemy, damage: int, finisher: bool, skill: bool) -> void:
		hits.append([point, enemy, damage, finisher, skill])
	ninja.struck.connect(log_hit)
	ninja.swing = WOODEN.weapon.step(0)
	ninja.swing_profile = WOODEN.weapon
	ninja.combo_index = 0

	ninja._on_strike(beetle.hurtbox, ninja.attack_box, Ninja.Strike.BASIC)
	check(is_equal_approx(ninja.hitstop, 0.04) and is_equal_approx(beetle.hitstop, 0.04), "sword hit freezes both for 0.04s")
	check(shakes.is_empty(), "plain sword hit does not shake the camera")
	check(hits.size() == 1 and hits[0][1] == beetle and not hits[0][3], "hit is reported for effects")
	var held := beetle.position
	await frames(1)
	check(beetle.position == held and beetle.hitstop < 0.04, "frozen enemy does not move")
	await frames(4)
	check(ninja.hitstop == 0.0 and beetle.hitstop == 0.0, "hitstop wears off")

	beetle.health.current = 0
	ninja._on_strike(beetle.hurtbox, ninja.attack_box, Ninja.Strike.BASIC)
	check(is_equal_approx(beetle.hitstop, 0.04 * Ninja.KILL_HITSTOP), "kill freezes longer")
	check(shakes == [Ninja.KILL_SHAKE], "kill shakes the camera")
	beetle.health.refill()
	ninja.hitstop = 0.0
	beetle.hitstop = 0.0

	var star := Shuriken.new(Layers.ENEMY_HURTBOX, 520.0, -1.0, 10)
	ninja._on_strike(beetle.hurtbox, star, Ninja.Strike.PROJECTILE)
	check(ninja.hitstop == 0.0 and beetle.hitstop > 0.0, "shuriken freezes the target, not the thrower")
	check(hits[-1][4], "shuriken hit counts as skill")
	star.free()
	beetle.hitstop = 0.0

	GameFeel.hitstop = false
	ninja._on_strike(beetle.hurtbox, ninja.attack_box, Ninja.Strike.BASIC)
	check(ninja.hitstop == 0.0 and beetle.hitstop == 0.0, "hitstop can be switched off")
	GameFeel.hitstop = true
	ninja.impact.disconnect(record)
	ninja.struck.disconnect(log_hit)

	var level := SkillLevel.new()
	level.multiplier = 1.5
	check(ninja.skill_damage(level) == 15, "sword skill scale 1.0 keeps skill damage")
	var light := WeaponProfile.new()
	light.skill_scale = 1.4
	ninja.weapon_profile = light
	check(ninja.skill_damage(level) == 21, "skill scale multiplies skill damage")
	ninja.weapon_profile = WOODEN.weapon

	ninja.attack_buffer = Ninja.ATTACK_BUFFER
	await frames(1)
	check(ninja.action == Ninja.Action.ATTACK, "buffered attack fires when free")
	await frames(20)
	ninja._break_combo()


func test_impact_fx() -> void:
	var fx: ImpactFx = world.impact_fx
	var colors := PackedColorArray([Color.RED, Color.BLUE])
	fx.bits.clear()
	fx.numbers.clear()
	fx.sparks.clear()
	fx.enemy_hit(Vector2(300, 380), 1.0, 416.0, colors, 12, ImpactFx.Kind.NORMAL, false)
	check(fx.sparks.size() == 1 and fx.bits.size() >= 6 and fx.bits.size() <= 10, "hit makes a spark and 6–10 bits (%d)" % fx.bits.size())
	check(fx.bits.all(func(bit: Dictionary) -> bool: return bit.color in colors), "bits use the enemy's material colours")
	check(fx.numbers.size() == 1 and fx.numbers[0].text == "12", "damage number shows the damage")
	fx.number(Vector2(300, 356), 7, ImpactFx.Kind.FINISHER)
	check(fx.numbers[1].at.y <= fx.numbers[0].at.y - ImpactFx.NUMBER_STACK_GAP + 0.01, "second number stacks above the first")
	for index in range(20):
		fx.enemy_hit(Vector2(300, 380), 1.0, 416.0, colors, 5, ImpactFx.Kind.NORMAL, true)
	check(fx.bits.size() == ImpactFx.MAX_BITS, "bits are capped at %d" % ImpactFx.MAX_BITS)
	await frames(75)
	check(fx.sparks.is_empty() and fx.numbers.is_empty() and fx.bits.is_empty(), "effects clear themselves")

	GameFeel.blood_style = GameFeel.BloodStyle.RED
	fx.enemy_hit(Vector2(300, 380), 1.0, 416.0, colors, 5, ImpactFx.Kind.NORMAL, false)
	check(fx.bits.all(func(bit: Dictionary) -> bool: return bit.color in ImpactFx.RED_BLOOD), "red blood style overrides material")
	GameFeel.blood_style = GameFeel.BloodStyle.MATERIAL
	fx.bits.clear()
	GameFeel.particles = GameFeel.Particles.OFF
	GameFeel.damage_numbers = false
	fx.numbers.clear()
	fx.enemy_hit(Vector2(300, 380), 1.0, 416.0, colors, 5, ImpactFx.Kind.NORMAL, false)
	check(fx.bits.is_empty() and fx.numbers.is_empty(), "bits and numbers can be switched off")
	GameFeel.particles = GameFeel.Particles.FULL
	GameFeel.damage_numbers = true
	await frames(10)


func test_mushroom_interrupt() -> void:
	var shroom: Mushroom = world.enemies[0]
	freeze_others(shroom)
	shroom.revive()
	ninja.health.refill()
	await settle(Vector2(shroom.position.x - 70.0, world.GROUND_Y - 2))
	ninja.facing = 1.0
	var reached := await wait_for(func() -> bool: return shroom.phase == Enemy.Phase.WINDUP, 240)
	check(reached, "mushroom approaches and telegraphs")
	await tap("attack", 14)
	check(shroom.phase == Enemy.Phase.HITSTUN and not shroom.hitbox.active, "hit during wind-up cancels the attack")
	check(shroom.health.current == 10, "mushroom takes 10 (hp %d)" % shroom.health.current)
	var attacked := false
	for index in range(90):
		await physics_frame
		if shroom.phase == Enemy.Phase.WINDUP or shroom.phase == Enemy.Phase.ATTACK:
			attacked = true
	check(not attacked, "interrupted mushroom forgets attacking for a while")
	check(ninja.health.current == 100, "player untouched during interrupt test")

	# Let it land a hit to check damage taken.
	var hit := await wait_for(func() -> bool: return ninja.health.current < 100, 400)
	check(hit and ninja.health.current == 92, "mushroom deals 8 (hp %d)" % ninja.health.current)
	ninja.invuln = 0.0
	var xp_before := ninja.progression.xp
	kill(shroom)
	await frames(2)
	check(ninja.progression.xp == xp_before + 10, "mushroom gives 10 xp")
	check(find_pickup(HAT) != null, "first mushroom drops Nón Vải")


func test_items_and_stats() -> void:
	var hat_drop := find_pickup(HAT)
	await settle(hat_drop.position + Vector2(0, 16))
	await frames(2)
	check(ninja.inventory.count_of(HAT) == 1, "walking over drop puts it in the bag")
	var index := bag_index(HAT)
	var before := ninja.health.current
	ninja.use_item(index)
	check(ninja.equipment.get_item(ItemData.Slot.HAT) == HAT, "hat equipped from bag")
	check(ninja.stats.max_health == 110 and ninja.stats.armor == 5, "hat adds 10 health and 5 armor")
	check(ninja.health.current == before + 10, "equipping raises current health by the gain")
	check(ninja.inventory.count_of(HAT) == 0, "equipped hat leaves the bag")

	check(CharacterStats.mitigate(100, 100) == 50, "100 armor halves damage")
	check(CharacterStats.mitigate(10, 0) == 10, "no armor, full damage")
	check(CharacterStats.mitigate(1, 500) == 1, "damage never below 1")

	var second: Mushroom = world.enemies[1]
	second.revive()
	kill(second)
	await frames(2)
	var boots_drop := find_pickup(BOOTS)
	check(boots_drop != null, "second mushroom drops Giày Cỏ")
	check(find_pickup(STAFF) != null or ninja.inventory.count_of(STAFF) > 0, "second mushroom drops Côn Tre")
	await settle(boots_drop.position + Vector2(0, 16))
	await frames(2)
	ninja.use_item(bag_index(BOOTS))
	check(is_equal_approx(ninja.stats.move_speed, CharacterStats.BASE_SPEED * 1.08), "boots add 8% speed")

	check(ninja.equipment.unequip(ItemData.Slot.HAT, ninja.inventory), "unequip hat to bag")
	check(ninja.stats.max_health == 100 and ninja.health.current <= 100, "unequip lowers max health and clamps")
	ninja.use_item(bag_index(HAT))
	ninja.inventory.add(POTION, 2)
	ninja.health.damage(40)
	var hp := ninja.health.current
	ninja.use_item(bag_index(POTION))
	check(ninja.health.current == hp + 30 and ninja.inventory.count_of(POTION) == 1, "potion heals 30 and is consumed")
	ninja.health.refill()


func test_beetle_combat() -> void:
	var beetle: Beetle = world.quest_beetle
	freeze_others(beetle)
	hold(beetle, 650.0)
	await settle(Vector2(610, world.GROUND_Y - 2))
	await tap("attack", 22)
	check(beetle.health.current == 30, "attack deals 10 (hp %d)" % beetle.health.current)
	await tap("attack", 22)
	check(beetle.health.current == 20, "second swing deals 10 more")

	hold(beetle, 650.0)
	await settle(Vector2(610, world.GROUND_Y - 2))
	ninja.facing = -1.0
	await tap("attack", 22)
	check(beetle.health.current == 20, "attack facing away misses")

	hold(beetle, 600.0)
	await settle(Vector2(640, world.GROUND_Y - 2))
	ninja.facing = 1.0
	var mana_before := ninja.caster.mana
	await tap("skill_2", 25)
	check(beetle.health.current == 5, "whirl slash hits behind for 15 (hp %d)" % beetle.health.current)
	check(absf(ninja.caster.mana - (mana_before - 15.0)) < 2.0, "slash spends 15 mana")
	await tap("skill_2", 2)
	check(ninja.caster.cooldowns[1] > 2.0, "slash on cooldown after cast")

	# Charging beetle has super armor: damage lands, the charge goes on.
	beetle.health.refill()
	charge_at(beetle, 700.0, 1.0)
	beetle._on_hit(ninja.attack_box)
	check(beetle.phase == Enemy.Phase.ATTACK, "charging beetle is not interrupted")
	kill(beetle)
	await frames(2)
	check(find_pickup(SHARD) != null and find_pickup(BAMBOO) != null, "quest beetle drops shard and Kiếm Tre")
	await settle(find_pickup(SHARD).position + Vector2(0, 16))
	await frames(2)
	check(ninja.has_skill(&"wind_dash"), "shard unlocks wind dash")
	check(ninja.inventory.count_of(SHARD) == 1, "shard kept in bag")
	if find_pickup(BAMBOO) != null:
		await settle(find_pickup(BAMBOO).position + Vector2(0, 16))
		await frames(2)
	ninja.use_item(bag_index(BAMBOO))
	check(ninja.stats.attack == 15, "Kiếm Tre raises attack to 15")

	var guard: Beetle = world.guard_beetle
	freeze_others(guard)
	hold(guard, 1290.0)
	await settle(Vector2(1150, world.GROUND_Y - 2))
	ninja.facing = 1.0
	await tap("skill_3", 30)
	check(guard.health.current == 25, "shuriken deals attack ×1.0 = 15 (hp %d)" % guard.health.current)
	check(count_stars() == 0, "shuriken removed after hit")
	ninja.caster.mana = 5.0
	ninja.caster.cooldowns[2] = 0.0
	await tap("skill_3", 2)
	check(ninja.caster.cooldowns[2] == 0.0 and count_stars() == 0, "not enough mana blocks cast without cooldown")
	ninja.caster.mana = 50.0


func test_block() -> void:
	var guard: Beetle = world.guard_beetle
	var start_hp := ninja.health.current
	await settle(Vector2(1200, world.GROUND_Y - 2))
	ninja.facing = 1.0
	Input.action_press("block")
	await frames(25)
	charge_at(guard, ninja.position.x + 56.0, -1.0)
	await frames(12)
	check(ninja.health.current == start_hp, "front block takes no damage")
	check(guard.phase == Enemy.Phase.RECOVER, "blocked beetle recoils")
	Input.action_release("block")

	await settle(Vector2(1200, world.GROUND_Y - 2))
	ninja.facing = 1.0
	ninja.caster.mana = 20.0
	charge_at(guard, ninja.position.x + 56.0, -1.0)
	Input.action_press("block")
	await frames(12)
	Input.action_release("block")
	check(ninja.health.current == start_hp and guard.phase == Enemy.Phase.STUNNED, "parry stuns without damage")
	check(ninja.caster.mana >= 29.0, "parry restores mana")

	await settle(Vector2(1200, world.GROUND_Y - 2))
	ninja.facing = -1.0
	Input.action_press("block")
	await frames(20)
	charge_at(guard, ninja.position.x + 56.0, -1.0)
	await frames(12)
	Input.action_release("block")
	var expected := start_hp - CharacterStats.mitigate(10, ninja.stats.armor)
	check(ninja.health.current == expected, "hit from behind goes through block, armor applied (%d)" % ninja.health.current)

	hold(guard, 1300.0)
	await frames(70)
	ninja.caster.cooldowns[3] = 0.0
	ninja.caster.mana = 50.0
	var hp := ninja.health.current
	await tap("skill_4", 30)
	var heal := roundi(ninja.health.max_health * 0.2)
	check(ninja.health.current == mini(hp + heal, ninja.health.max_health), "Hồi Khí heals 20% of max health")


func test_skill_levels() -> void:
	var caster := ninja.caster
	var progression := ninja.progression
	check(progression.level == 2, "45 xp reaches level 2 (level %d, xp %d)" % [progression.level, progression.xp])
	var points := progression.skill_points
	check(points == 2, "1 starting point + 1 from level up")
	check(caster.upgrade(2, progression) == SkillCaster.Result.OK, "upgrade Phi Tiêu to level 2")
	check(caster.level_of(&"shuriken") == 2 and progression.skill_points == points - 1, "level up spends a point")
	check(is_equal_approx(caster.current(2).cooldown, 1.1), "level 2 cooldown is 1.1s")
	check(caster.upgrade(2, progression) == SkillCaster.Result.LEVEL_TOO_LOW, "level 3 needs character level 3")
	progression.add_xp(progression.xp_to_next() - progression.xp)
	check(caster.upgrade(2, progression) == SkillCaster.Result.OK, "upgrade to level 3 after leveling")
	check(caster.upgrade(1, progression) == SkillCaster.Result.OK, "spend last point on Chém Xoáy")
	check(caster.upgrade(3, progression) == SkillCaster.Result.NO_POINTS, "no points left")

	var guard: Beetle = world.guard_beetle
	hold(guard, 1300.0)
	await settle(Vector2(1180, world.GROUND_Y - 2))
	ninja.facing = 1.0
	caster.cooldowns[2] = 0.0
	Input.action_press("skill_3")
	await frames(2)
	Input.action_release("skill_3")
	check(count_stars() == 2, "level 3 throws two stars")
	await frames(40)


func test_menu() -> void:
	var menu = world.menu
	await tap("menu", 2)
	check(menu.is_open and paused, "Tab opens menu and pauses")
	var x_before := ninja.position.x
	Input.action_press("move_right")
	await frames(10)
	Input.action_release("move_right")
	check(is_equal_approx(ninja.position.x, x_before), "world frozen while menu is open")
	await tap("tab_next", 2)
	check(menu.tab == menu.Tab.BAG, "E switches to bag tab")
	ninja.inventory.add(POTION, 1)
	ninja.health.damage(30)
	var hp := ninja.health.current
	menu.bag_focus = bag_index(POTION)
	await tap("attack", 2)
	check(ninja.health.current == hp + 30, "confirm in bag uses potion")
	await tap("tab_next", 2)
	check(menu.tab == menu.Tab.SKILLS, "next tab is skills")
	await tap("tab_next", 2)
	check(menu.tab == menu.Tab.MAP, "next tab is map")
	check(world.area_map.explored_ratio() > 0.5, "walking explores map cells")
	var kinds: Array = world.map_markers().map(func(marker: Dictionary) -> String: return marker.kind)
	check("gate" in kinds, "map shows the gate")
	await tap("menu", 2)
	check(not menu.is_open and not paused, "Tab closes menu and resumes")
	await tap("map", 2)
	check(menu.is_open and menu.tab == menu.Tab.MAP, "M opens the map tab")
	await tap("map", 2)
	check(not paused, "M closes the map")


func test_combat_settings() -> void:
	var menu = world.menu
	await tap("menu", 2)
	await tap("tab_prev", 2)
	check(menu.tab == menu.Tab.SETTINGS and paused, "Q wraps to settings from character")
	await tap("ui_accept", 2)
	check(not GameFeel.screen_shake, "Enter toggles camera shake")
	await tap("ui_down", 2)
	await tap("ui_left", 2)
	check(not GameFeel.hitstop, "arrow keys switch the focused hitstop option")

	var emulate := Input.emulate_mouse_from_touch
	Input.emulate_mouse_from_touch = false
	for selection in [[GameFeel.Option.PARTICLES, 1], [GameFeel.Option.NUMBERS, 0], [GameFeel.Option.BLOOD, 1]]:
		var event := InputEventScreenTouch.new()
		event.pressed = true
		event.position = menu.setting_option_rect(selection[0], selection[1]).get_center()
		root.push_input(event, true)
		event = InputEventScreenTouch.new()
		event.position = menu.setting_option_rect(selection[0], selection[1]).get_center()
		root.push_input(event, true)
		await frames(1)
	Input.emulate_mouse_from_touch = emulate
	check(GameFeel.particles == GameFeel.Particles.REDUCED and not GameFeel.damage_numbers and GameFeel.blood_style == GameFeel.BloodStyle.RED,
		"touch selects particle level, numbers and red blood directly")

	await tap("menu", 2)
	await reload()
	check(not GameFeel.screen_shake and not GameFeel.hitstop and GameFeel.particles == GameFeel.Particles.REDUCED
		and not GameFeel.damage_numbers and GameFeel.blood_style == GameFeel.BloodStyle.RED,
		"all feedback settings persist across a scene reload")
	DirAccess.remove_absolute(GameFeel.settings_path)
	GameFeel.load_preferences()
	check(GameFeel.screen_shake and GameFeel.hitstop and GameFeel.particles == GameFeel.Particles.FULL
		and GameFeel.damage_numbers and GameFeel.blood_style == GameFeel.BloodStyle.MATERIAL,
		"missing preferences restore the original defaults")


func test_bag_full() -> void:
	var saved := ninja.inventory.slots.duplicate(true)
	while ninja.inventory.add(HAT, 1) == 0:
		pass
	check(ninja.inventory.used_slots() == Inventory.SIZE, "bag fills to 24 slots")
	var drop: Pickup = world.spawn_pickup(BOOTS, Vector2(1180, world.GROUND_Y - 16))
	await settle(Vector2(1180, world.GROUND_Y - 2))
	await frames(3)
	check(is_instance_valid(drop) and not drop.is_queued_for_deletion(), "full bag leaves drop on the ground")
	check(not ninja.equipment.unequip(ItemData.Slot.WEAPON, ninja.inventory), "cannot unequip into a full bag")
	ninja.inventory.slots = saved
	await frames(3)
	check(not is_instance_valid(drop) or drop.is_queued_for_deletion(), "drop collected once there is room")


func test_speed_cap_and_gap() -> void:
	var fast := ItemData.new()
	fast.id = &"test_boots"
	fast.kind = ItemData.Kind.EQUIPMENT
	fast.slot = ItemData.Slot.BOOTS
	fast.speed_pct = 0.5
	ninja.equipment.set_item(ItemData.Slot.BOOTS, fast)
	check(is_equal_approx(ninja.stats.move_speed, CharacterStats.BASE_SPEED * 1.15), "speed bonus capped at +15%")
	# Existing saves may already have collected the previous guard reward.
	world.guard_beetle.bonus_given = true
	world.guard_beetle.health.damage(1000)
	world.guard_beetle._defeat()
	check(find_pickup(GOLD_SWORD) != null and find_pickup(THUNDER) != null, "older guard saves can earn both rare weapons")

	for delay in [0, 3, 5]:
		var crossed := await late_jump(delay)
		check(not crossed, "plain jump at speed cap falls short (coyote delay %d frames)" % delay)
	check(ninja.position.x < world.GAP_END and ninja.has_skill(&"wind_dash"), "falling keeps the skill")

	ninja.equipment.set_item(ItemData.Slot.BOOTS, null)
	check(not ninja.has_skill(Ninja.DOUBLE_JUMP_ID), "traversal is locked until the first dash crossing")
	await try_dash_gap()
	check(ninja.position.x > world.GAP_END and ninja.is_on_floor(), "jump and dash clears the wider gap at base speed")


func test_traversal() -> void:
	var unlocked := ninja.has_skill(Ninja.DOUBLE_JUMP_ID)
	check(unlocked, "first dash crossing unlocks traversal and the passive double jump")
	if not unlocked:
		return
	freeze_others(null)
	await settle(Vector2(1175.0, world.GROUND_Y))
	await tap("jump", 12)
	check(not ninja.is_on_floor() and not ninja.air_jump_used, "first press jumps from the ground")
	Input.action_press("jump")
	await frames(2)
	check(ninja.air_jump_used and ninja.velocity.y < -300.0, "second press gives an upward boost in midair")
	Input.action_release("jump")
	await frames(4)
	await tap("jump", 0)
	check(ninja.air_jump_used and ninja.velocity.y > -280.0, "third press does not give another boost")
	await frames(50)
	check(ninja.is_on_floor() and not ninja.air_jump_used, "landing restores the air jump")

	Input.action_press("move_right")
	ninja.respawn(Vector2(world.WATER.get_center().x, world.WATER.position.y - 1.0))
	check(await wait_for(func() -> bool: return ninja.traversal.mode == Ninja.RiverTraversal.Mode.WATER_RUN, 10),
		"falling into water with right held starts running without a ground run-up")
	check(ninja.velocity.x > 0.0 and is_equal_approx(ninja.position.y, world.WATER.position.y),
		"the initial water run follows the held direction on the surface")
	Input.action_release("move_right")
	check(await wait_for(func() -> bool: return ninja.traversal.mode == Ninja.RiverTraversal.Mode.SWIM, 10),
		"releasing the direction still switches to swimming")

	ninja.respawn(Vector2(world.CHECKPOINT_X, world.GROUND_Y))
	await frames(8)
	Input.action_press("move_right")
	check(await wait_for(func() -> bool: return ninja.traversal.mode == Ninja.RiverTraversal.Mode.WATER_RUN, 75),
		"running off the left bank enters water run")
	check(await wait_for(func() -> bool: return ninja.is_on_floor() and ninja.position.x > world.GAP_END, 100),
		"running on water hops up onto the right bank")
	Input.action_release("move_right")
	await settle(Vector2(world.GAP_END + 53.0, world.GROUND_Y))
	Input.action_press("move_left")
	check(await wait_for(func() -> bool: return ninja.traversal.mode == Ninja.RiverTraversal.Mode.WATER_RUN and ninja.position.x < world.GAP_END - 64.0, 80),
		"water running also works leftward")
	Input.action_release("move_left")
	await wait_for(func() -> bool: return ninja.traversal.mode == Ninja.RiverTraversal.Mode.SWIM, 10)
	Input.action_press("crouch")
	check(await wait_for(func() -> bool: return ninja.is_on_floor() and absf(ninja.position.y - world.WATER.end.y) < 0.5, 85),
		"down dives to the bottom without respawning")
	Input.action_release("crouch")
	Input.action_press("menu_up")
	check(await wait_for(func() -> bool: return ninja.position.y < world.WATER.position.y + 35.0, 65), "up returns to the surface")
	Input.action_press("move_left")
	check(await wait_for(func() -> bool: return ninja.traversal.mode == Ninja.RiverTraversal.Mode.WALL_RUN, 110),
		"holding up into the marked bank starts a wall run from water")
	check(await wait_for(func() -> bool: return ninja.is_on_floor() and ninja.position.x < world.GAP_START, 85),
		"wall run crests the left bank")
	Input.action_release("menu_up")
	Input.action_release("move_left")

	await settle(Vector2(world.GAP_END + 46.0, world.GROUND_Y))
	Input.action_press("move_left")
	Input.action_press("crouch")
	check(await wait_for(func() -> bool: return ninja.traversal.mode == Ninja.RiverTraversal.Mode.SWIM, 110),
		"entering the stream slowly leads straight to swimming")
	Input.action_release("crouch")
	Input.action_release("move_left")
	Input.action_press("move_right")
	check(await wait_for(func() -> bool: return ninja.is_on_wall() and ninja.position.y < world.WATER.position.y + 37.0, 90),
		"swimmer reaches the right wall near the surface")
	Input.action_release("move_right")
	await tap("jump", 0)
	check(ninja.traversal.mode == Ninja.RiverTraversal.Mode.WALL_RUN,
		"space alone starts a climb beside the right bank")
	check(await wait_for(func() -> bool: return ninja.is_on_floor() and ninja.position.x > world.GAP_END, 85),
		"the climb reaches the bank after space is released")

	ninja.respawn(Vector2(world.GAP_START + 15.0, world.WATER.position.y + 35.0))
	check(await wait_for(func() -> bool: return ninja.traversal.mode == Ninja.RiverTraversal.Mode.SWIM, 10),
		"falling beside the left bank without direction starts swimming")
	await tap("jump", 0)
	check(ninja.traversal.mode == Ninja.RiverTraversal.Mode.WALL_RUN and ninja.traversal.direction < 0.0,
		"space alone starts a climb beside the left bank below the surface")
	check(await wait_for(func() -> bool: return ninja.is_on_floor() and ninja.position.x < world.GAP_START, 85),
		"the automatic climb can reach the left bank from underwater")

	await settle(Vector2(world.GAP_END + 44.0, world.GROUND_Y))
	Input.action_press("move_left")
	Input.action_press("crouch")
	await wait_for(func() -> bool: return ninja.traversal.mode == Ninja.RiverTraversal.Mode.SWIM, 105)
	Input.action_release("crouch")
	Input.action_release("move_left")
	Input.action_press("move_right")
	Input.action_press("menu_up")
	check(await wait_for(func() -> bool: return ninja.traversal.mode == Ninja.RiverTraversal.Mode.WALL_RUN, 90),
		"the right bank also supports wall running")
	await tap("jump", 0)
	check(ninja.traversal.mode == Ninja.RiverTraversal.Mode.DRY and ninja.velocity.x < 0.0 and ninja.velocity.y < 0.0,
		"space kicks away from the wall")
	Input.action_release("move_right")
	Input.action_release("menu_up")


func test_save_load() -> void:
	ninja.inventory.add(POTION, 2)
	ninja.equipment.set_item(ItemData.Slot.HAT, HAT)
	var bag := ninja.inventory.to_save()
	var worn := ninja.equipment.to_save()
	var level := ninja.progression.level
	var xp := ninja.progression.xp
	var points := ninja.progression.skill_points
	var skills := ninja.caster.to_save()
	var explored: float = world.area_map.explored_ratio()
	var drops: int = world.pickups().size()
	await frames(2)
	check(SaveGame.exists(), "progress is saved automatically")

	await reload()
	check(ninja.inventory.to_save() == bag, "bag survives reload")
	check(ninja.equipment.to_save() == worn and ninja.stats.max_health == CharacterStats.compute(ninja.equipment.worn()).max_health, "equipment and stats survive reload")
	check(ninja.progression.level == level and ninja.progression.xp == xp and ninja.progression.skill_points == points, "level, xp and points survive reload")
	check(ninja.caster.to_save() == skills and ninja.has_skill(&"wind_dash"), "skill levels and unlocks survive reload")
	check(ninja.traversal.enabled and ninja.has_skill(Ninja.DOUBLE_JUMP_ID), "traversal and the passive double jump survive reload")
	check(is_equal_approx(world.area_map.explored_ratio(), explored), "explored map survives reload")
	check(world.quest_beetle.is_defeated() and world.pickups().size() == drops, "beaten quest beetle and ground items survive reload")
	check(is_equal_approx(ninja.position.x, world.CHECKPOINT_X) and ninja.health.current == ninja.health.max_health, "reload starts at checkpoint with full health")

	# Unknown ids and wrong slots are skipped instead of breaking the load.
	ninja.inventory.load_save([{"id": "no_such_item", "count": 3}, {"id": "small_potion", "count": 99}])
	check(ninja.inventory.item_at(0) == null and ninja.inventory.count_at(1) == POTION.stack_max, "load skips unknown items and clamps stacks")
	ninja.equipment.load_save({str(ItemData.Slot.HAT): "grass_boots"})
	check(ninja.equipment.get_item(ItemData.Slot.HAT) == null and ninja.equipment.get_item(ItemData.Slot.WEAPON) == null, "load rejects items in the wrong slot")


func test_broken_save() -> void:
	# Let any queued autosave land first so it does not overwrite the broken file.
	await frames(1)
	var file := FileAccess.open(SaveGame.path, FileAccess.WRITE)
	file.store_string("{ not json")
	file.close()
	await reload()
	check(not ninja.has_skill(&"wind_dash") and ninja.progression.level == 1 and ninja.equipment.get_item(ItemData.Slot.WEAPON) != null, "broken save starts a fresh game")
	# Back to a finished-quest state so the exit test can run.
	ninja.caster.unlock(&"wind_dash")
	await frames(2)


func test_exit() -> void:
	ninja.position = Vector2(1300, world.GROUND_Y - 2)
	Input.action_press("move_right")
	await frames(60)
	Input.action_release("move_right")
	check(ninja.finished and world.hud.complete, "exit shows completion")
	await reload()
	check(ninja.finished and world.hud.complete, "reopening the game retains the completed level at the gate")
	await tap("restart", 6)
	await frames(4)
	check(current_scene != world and not current_scene.ninja.has_skill(&"wind_dash"), "restart after the ending starts a new game")


# --- Helpers ----------------------------------------------------------------------

func reload() -> void:
	reload_current_scene()
	await frames(4)
	world = current_scene
	ninja = world.ninja
	world.rng.seed = 7
	freeze_others(null)


func freeze_others(keep: Enemy) -> void:
	for enemy in world.enemies:
		if enemy != keep and not enemy.is_defeated():
			hold(enemy, enemy.home.x)


func hold(enemy: Enemy, x: float) -> void:
	if enemy.is_defeated():
		enemy.revive()
	enemy.position = Vector2(x, world.GROUND_Y)
	enemy.velocity = Vector2.ZERO
	enemy.grace = 0.0
	enemy._enter(Enemy.Phase.STUNNED, 60.0)


func charge_at(enemy: Enemy, x: float, dir: float) -> void:
	if enemy.is_defeated():
		enemy.revive()
	enemy.position = Vector2(x, world.GROUND_Y)
	enemy.direction = dir
	enemy._enter(Enemy.Phase.ATTACK, enemy.data.active_time)
	enemy.hitbox.active = true


func kill(enemy: Enemy) -> void:
	enemy.health.damage(enemy.health.current)
	enemy._defeat()


func find_pickup(item: ItemData) -> Pickup:
	for pickup in world.pickups():
		if pickup.item == item:
			return pickup
	return null


func bag_index(item: ItemData) -> int:
	for index in range(Inventory.SIZE):
		if ninja.inventory.item_at(index) == item:
			return index
	return -1


func count_stars() -> int:
	var stars := 0
	for child in world.get_children():
		if child is Shuriken and not child.is_queued_for_deletion():
			stars += 1
	return stars


func test_fresh_game_swim() -> void:
	world = current_scene
	ninja = world.ninja
	freeze_others(null)
	check(not ninja.has_skill(&"wind_dash") and not ninja.traversal.enabled,
		"fresh game has no unlocked river skills")
	await settle(Vector2(world.GAP_START - 40.0, world.GROUND_Y))
	Input.action_press("move_right")
	check(await wait_for(func() -> bool: return ninja.traversal.mode == Ninja.RiverTraversal.Mode.SWIM, 75),
		"running off the bank starts swimming before the river skills unlock")
	Input.action_release("move_right")
	await frames(100)
	check(ninja.traversal.mode == Ninja.RiverTraversal.Mode.SWIM and ninja.health.current == ninja.health.max_health,
		"remaining in the water does not hurt or reset a new player")

	Input.action_press("move_left")
	check(await wait_for(func() -> bool: return ninja.is_on_wall() and ninja.position.y <= world.WATER.position.y + 37.0, 110),
		"a new player can swim back to the shore")
	Input.action_release("move_left")
	await tap("jump", 0)
	check(await wait_for(func() -> bool: return ninja.is_on_floor() and ninja.position.x < world.GAP_START, 85),
		"space alone gets a new player out of the water")

	kill(world.quest_beetle)
	await settle(Vector2(world.shard_pickup().position.x, world.GROUND_Y))
	check(ninja.has_skill(&"wind_dash") and not ninja.traversal.enabled,
		"collecting the shard grants Wind Dash before crossing")
	await settle(Vector2(world.GAP_START - 30.0, world.GROUND_Y))
	Input.action_press("move_right")
	var reach_far_bank := func() -> bool:
		return ninja.traversal.mode == Ninja.RiverTraversal.Mode.SWIM and ninja.is_on_wall()
	check(await wait_for(reach_far_bank, 195), "the first crossing can also be made by swimming")
	await tap("jump", 0)
	check(await wait_for(func() -> bool: return ninja.traversal.enabled, 90),
		"landing on the far bank unlocks traversal after a swim crossing")
	check(await wait_for(func() -> bool: return ninja.finished and world.hud.complete, 120),
		"walking from the far bank to the gate completes the first map")
	Input.action_release("move_right")


func test_practice_mode() -> void:
	var practice := FOREST.instantiate()
	practice.practice_mode = true
	current_scene.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(practice)
	check(practice.ninja.has_skill(Ninja.DOUBLE_JUMP_ID) and practice.ninja.has_skill(&"wind_dash"),
		"practice starts with movement skills on the first map")
	check(practice.ninja.inventory.count_of(HAT) == 1 and practice.ninja.inventory.count_of(BOOTS) == 1,
		"practice provides wearable equipment to try")
	for id in ["head_wrap", "palm_hat", "guard_helmet"]:
		var hat := ItemDB.find(id)
		check(hat != null and practice.ninja.inventory.count_of(hat) == 1
			and hat.slot == ItemData.Slot.HAT, "practice offers %s in the hat slot" % id)
	var before := FileAccess.get_file_as_string(SaveGame.path)
	practice.queue_save()
	practice.save_progress()
	await frames(2)
	check(FileAccess.get_file_as_string(SaveGame.path) == before,
		"practice does not write the normal progress file")
	practice.queue_free()


func settle(spot: Vector2) -> void:
	ninja.position = spot
	ninja.velocity = Vector2.ZERO
	ninja.traversal.reset()
	ninja.invuln = 0.0
	ninja._end_action()
	ninja.reset_physics_interpolation()
	await frames(8)


func wait_for(condition: Callable, limit: int) -> bool:
	for index in range(limit):
		if condition.call():
			return true
		await physics_frame
	return condition.call()


func jump_peak(hold_frames: int) -> float:
	var top := ninja.position.y
	Input.action_press("jump")
	for index in range(60):
		if index == hold_frames:
			Input.action_release("jump")
		await physics_frame
		top = minf(top, ninja.position.y)
	Input.action_release("jump")
	await frames(30)
	return top


func tap(action: String, after := 6) -> void:
	Input.action_press(action)
	await frames(2)
	Input.action_release(action)
	await frames(after)


## Runs off the ledge and jumps `delay` frames after leaving the floor.
## Returns true if the ninja ever stands on the far side.
func late_jump(delay: int) -> bool:
	await settle(Vector2(760, world.GROUND_Y - 2.0))
	Input.action_press("move_right")
	var crossed := false
	var left_floor := -1
	for index in range(160):
		await physics_frame
		if left_floor < 0 and not ninja.is_on_floor() and ninja.position.x > world.GAP_START:
			left_floor = index
		if left_floor >= 0 and index == left_floor + delay:
			Input.action_press("jump")
		if ninja.is_on_floor() and ninja.position.x > world.GAP_END:
			crossed = true
	Input.action_release("jump")
	Input.action_release("move_right")
	await frames(10)
	return crossed


func try_dash_gap() -> void:
	await settle(Vector2(806, world.GROUND_Y - 2.0))
	Input.action_press("move_right")
	await frames(10)
	Input.action_press("jump")
	await frames(11)
	Input.action_press("skill_1")
	await frames(2)
	Input.action_release("skill_1")
	await frames(50)
	Input.action_release("jump")
	Input.action_release("move_right")
	await frames(10)


func frames(count: int) -> void:
	for index in range(count):
		await physics_frame


func check(passed: bool, label: String) -> void:
	if passed:
		print("  ok   ", label)
	else:
		failures += 1
		printerr("  FAIL ", label)
