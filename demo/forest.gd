extends Node2D
## Rừng Bờ Suối: terrain, enemies, drops, checkpoint, area map and the exit gate.

const Hud := preload("res://demo/hud.gd")
const GameMenu := preload("res://demo/game_menu.gd")
const ForestArt := preload("res://art/forest_art.gd")
const BACKDROP := preload("res://art/bamboo_backdrop.png")
const MUSHROOM := preload("res://enemies/data/mushroom.tres")
const BEETLE := preload("res://enemies/data/beetle.tres")
const SHARD := preload("res://items/data/bark_shard.tres")
const BAMBOO_SWORD := preload("res://items/data/bamboo_sword.tres")
const CLOTH_HAT := preload("res://items/data/cloth_hat.tres")
const HEAD_WRAP := preload("res://items/data/head_wrap.tres")
const PALM_HAT := preload("res://items/data/palm_hat.tres")
const GUARD_HELMET := preload("res://items/data/guard_helmet.tres")
const CLOTH_ARMOR := preload("res://items/data/cloth_armor.tres")
const GRASS_BOOTS := preload("res://items/data/grass_boots.tres")
const BAMBOO_STAFF := preload("res://items/data/bamboo_staff.tres")
const IRONWOOD_STAFF := preload("res://items/data/ironwood_staff.tres")
const RARE_GUARD_REWARDS: Array[ItemData] = [
	preload("res://items/data/gold_bamboo_sword.tres"),
	preload("res://items/data/thunder_staff.tres"),
]

const STARTING_WEAPONS := {
	340.0: preload("res://items/data/grass_sickle.tres"),
	590.0: preload("res://items/data/stream_sabers.tres"),
	780.0: preload("res://items/data/bamboo_spear.tres"),
	1150.0: preload("res://items/data/wood_glaive.tres"),
}

const GROUND_Y := 416.0
const START_X := 110.0
const GAP_START := 850.0
## Gap is 260px: a plain jump at the speed cap (+15%) with coyote time still falls short.
const GAP_END := 1110.0
const WATER := Rect2(GAP_START, GROUND_Y + ForestArt.WATER_OFFSET, GAP_END - GAP_START, 74.0)
const EXIT_X := 1375.0
const WORLD_WIDTH := 1540
const VIEW_SIZE := Vector2(960, 540)
const PICKUP_RADIUS := 34.0

const TERRAIN: Array[Rect2] = [
	Rect2(0, GROUND_Y, GAP_START, 144),
	Rect2(GAP_END, GROUND_Y, WORLD_WIDTH - GAP_END, 144),
	Rect2(289, 376, 110, 21),
	Rect2(445, 349, 92, 21),
]

const DASH_ID := &"wind_dash"
const CHECKPOINT_X := 764.0
const LANTERN_X := 801.0
## Camera shake fades out over this many seconds.
const SHAKE_TIME := 0.14

var ninja: Ninja
var hud: Hud
var menu: GameMenu
var camera: Camera2D
var impact_fx: ImpactFx
var river_surface := Node2D.new()
var shake := 0.0
var shake_time := 0.0
var shake_rng := RandomNumberGenerator.new()
var area_map: AreaMap
var enemies: Array[Enemy] = []
var outfit_rewards: Dictionary[Enemy, ItemData] = {}
var quest_beetle: Beetle
var guard_beetle: Beetle
var rng := RandomNumberGenerator.new()
var elapsed := 0.0
var crossing_river := false
var practice_mode := "--practice" in OS.get_cmdline_user_args()
## True while a save is being applied, so loading does not write the file back.
var loading := false
var save_queued := false
## Remembers a failed write so the warning toast shows once, not every frame.
var save_failed := false


func _ready() -> void:
	GameFeel.load_preferences()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var ground_art := Node2D.new()
	ground_art.draw.connect(draw_ground.bind(ground_art))
	add_child(ground_art)
	for piece in TERRAIN:
		add_solid(piece)
	add_solid(Rect2(WATER.position.x, WATER.end.y, WATER.size.x, 34.0))

	area_map = AreaMap.new("Rừng Bờ Suối", Vector2(WORLD_WIDTH, 540), TERRAIN)
	area_map.view = Rect2(0, 250, WORLD_WIDTH, 290)

	ninja = Ninja.new()
	ninja.position = Vector2(START_X, GROUND_Y)
	ninja.traversal.water = WATER
	ninja.traversal.bank_top = GROUND_Y
	add_child(ninja)
	river_surface.draw.connect(draw_river_surface.bind(river_surface))
	add_child(river_surface)
	ninja.progression.leveled_up.connect(func(level: int) -> void:
		hud.toast("Lên cấp %d! +1 điểm kỹ năng (Tab để nâng)" % level))

	# The low platform at x 289–399 leaves only 19px of headroom, so the first mushroom stays left of it.
	var first := spawn_enemy(Mushroom.new(MUSHROOM, Vector2(230, GROUND_Y), 185.0, 250.0))
	first.bonus_drops = [CLOTH_HAT]
	var second := spawn_enemy(Mushroom.new(MUSHROOM, Vector2(500, GROUND_Y), 460.0, 560.0))
	second.bonus_drops = [GRASS_BOOTS, BAMBOO_STAFF]
	quest_beetle = spawn_enemy(Beetle.new(BEETLE, Vector2(650, GROUND_Y), 610.0, 751.0))
	quest_beetle.drops_quest = true
	quest_beetle.bonus_drops = [BAMBOO_SWORD]
	guard_beetle = spawn_enemy(Beetle.new(BEETLE, Vector2(1245, GROUND_Y), 1190.0, 1300.0))
	guard_beetle.bonus_drops = [CLOTH_ARMOR, IRONWOOD_STAFF]
	outfit_rewards = {second: HEAD_WRAP, quest_beetle: PALM_HAT, guard_beetle: GUARD_HELMET}

	camera = Camera2D.new()
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	add_child(camera)
	ninja.impact.connect(_on_impact)
	impact_fx = ImpactFx.new()
	add_child(impact_fx)
	ninja.struck.connect(_on_ninja_struck)
	ninja.hurt.connect(_on_ninja_hurt)
	var overlay := CanvasLayer.new()
	add_child(overlay)
	hud = Hud.new()
	overlay.add_child(hud)
	menu = GameMenu.new()
	overlay.add_child(menu)
	menu.bind(ninja, self)
	hud.bind(ninja, menu)
	hud.restart_requested.connect(restart_level)
	if practice_mode:
		start_practice()
	else:
		load_progress()
	update_camera()
	for source in [ninja.inventory.changed, ninja.equipment.changed, ninja.progression.changed, ninja.caster.levels_changed]:
		source.connect(queue_save)
	update_hud()


func add_solid(area: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = Layers.WORLD
	body.collision_mask = 0
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = area.size
	collider.shape = shape
	body.position = area.get_center()
	body.add_child(collider)
	add_child(body)


func enable_traversal() -> void:
	ninja.traversal.enabled = true


func start_practice() -> void:
	place_starting_weapons()
	ninja.caster.unlock(DASH_ID)
	enable_traversal()
	for item in [CLOTH_HAT, HEAD_WRAP, PALM_HAT, GUARD_HELMET, CLOTH_ARMOR, GRASS_BOOTS]:
		ninja.inventory.add(item)
	ninja.respawn(Vector2(CHECKPOINT_X, GROUND_Y - 3.0))
	hud.toast("Chế độ thử · Không ghi tiến trình")


func spawn_enemy(enemy: Enemy) -> Enemy:
	enemy.target = ninja
	enemy.defeated.connect(_on_enemy_defeated)
	enemy.status_tick.connect(_on_enemy_status_tick)
	enemy.status_impact.connect(_on_enemy_status_impact)
	add_child(enemy)
	enemies.append(enemy)
	return enemy


func _on_enemy_defeated(enemy: Enemy) -> void:
	ninja.progression.add_xp(enemy.data.xp)
	var drops: Array[ItemData] = []
	if enemy.drops_quest and not ninja.has_skill(DASH_ID) and shard_pickup() == null:
		drops.append(SHARD)
	if not enemy.bonus_given:
		enemy.bonus_given = true
		drops.append_array(enemy.bonus_drops)
	# Also grant these rewards when an older save already recorded the old guard bonus.
	if enemy == guard_beetle:
		for item in RARE_GUARD_REWARDS:
			if not _has_reward(item):
				drops.append(item)
	for index in range(enemy.data.loot_items.size()):
		if rng.randf() < enemy.data.loot_chances[index]:
			drops.append(enemy.data.loot_items[index])
	for index in range(drops.size()):
		var offset := (index - (drops.size() - 1) / 2.0) * 26.0
		spawn_pickup(drops[index], Vector2(enemy.position.x + offset, GROUND_Y - 16.0))
	var hat: ItemData = outfit_rewards.get(enemy)
	if hat != null and not _has_reward(hat):
		spawn_pickup(hat, Vector2(enemy.home.x + 55.0, GROUND_Y - 16.0))


func _has_reward(item: ItemData) -> bool:
	if ninja.equipment.get_item(item.slot) == item or ninja.inventory.count_of(item) > 0:
		return true
	for pickup in pickups():
		if pickup.item == item:
			return true
	return false


func place_starting_weapons() -> void:
	for x in STARTING_WEAPONS:
		spawn_pickup(STARTING_WEAPONS[x], Vector2(x, GROUND_Y - 16.0))


func spawn_pickup(item: ItemData, spot: Vector2, count := 1) -> Pickup:
	var pickup := Pickup.new(item, count)
	pickup.position = spot
	add_child(pickup)
	queue_save()
	return pickup


func pickups() -> Array[Pickup]:
	var result: Array[Pickup] = []
	for child in get_children():
		if child is Pickup and not child.is_queued_for_deletion():
			result.append(child)
	return result


func shard_pickup() -> Pickup:
	for pickup in pickups():
		if pickup.item == SHARD:
			return pickup
	return null


func collect_pickups() -> void:
	for pickup in pickups():
		if ninja.position.distance_to(pickup.position + Vector2(0, 16)) > PICKUP_RADIUS:
			continue
		var left := ninja.inventory.add(pickup.item, pickup.count)
		if left == pickup.count:
			if pickup.full_notice == 0.0:
				pickup.full_notice = 2.0
				hud.toast("Túi đầy, không nhặt được %s" % pickup.item.display_name)
			continue
		hud.toast("Nhặt được %s" % pickup.item.display_name)
		if pickup.item == SHARD:
			ninja.caster.unlock(DASH_ID)
			hud.toast("Đã mở khóa Lướt Gió (K)")
		if left == 0:
			pickup.queue_free()
		else:
			pickup.count = left
		queue_save()


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		restart_level()
		return
	elapsed += delta
	shake_time = maxf(0.0, shake_time - delta)
	if not ninja.finished:
		collect_pickups()
		if ninja.position.y > 590.0 or ninja.health.is_dead():
			reset_ninja()
		ninja.position.x = clampf(ninja.position.x, 15.0, WORLD_WIDTH - 16.0)
		if area_map.discover_around(ninja.position):
			queue_save()
		if not ninja.traversal.enabled:
			update_traversal_unlock()
		if ninja.has_skill(DASH_ID) and ninja.position.x >= EXIT_X and ninja.is_on_floor():
			ninja.finished = true
			ninja.velocity = Vector2.ZERO
			queue_save()

	update_camera()
	update_hud()
	river_surface.queue_redraw()
	queue_redraw()


func update_traversal_unlock() -> void:
	if not ninja.has_skill(DASH_ID):
		return
	var x := ninja.position.x
	if x > GAP_START and x < GAP_END:
		crossing_river = true
		return
	if not crossing_river or not ninja.is_on_floor():
		return
	crossing_river = false
	if x < GAP_END:
		return
	enable_traversal()
	hud.toast("Đã học Nhảy Đúp · Bấm Nhảy lần nữa trên không")
	hud.toast("Đã học chạy trên nước, bơi và chạy lên vách")
	queue_save()


func restart_level() -> void:
	# After the ending R starts a new game; mid-run it reloads the last save.
	if ninja.finished and not practice_mode:
		SaveGame.erase()
	get_tree().reload_current_scene()


## Respawn at the checkpoint. Bag, equipment, levels and items on the ground are kept.
func reset_ninja() -> void:
	crossing_river = false
	var has_dash := ninja.has_skill(DASH_ID)
	var checkpoint_x := CHECKPOINT_X if has_dash else START_X
	ninja.respawn(Vector2(checkpoint_x, GROUND_Y - 3.0))
	for enemy in enemies:
		# Once the quest beetle falls it stays down, so its shard and the checkpoint stay safe.
		if enemy == quest_beetle and enemy.is_defeated():
			continue
		enemy.revive()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_progress()


# --- Saving -------------------------------------------------------------------

## Writes once at the end of the frame, however many changes happened in it. Runs while paused too.
func queue_save() -> void:
	if practice_mode or loading or save_queued:
		return
	save_queued = true
	save_progress.call_deferred()


func save_progress() -> void:
	save_queued = false
	if practice_mode or loading or ninja == null:
		return
	var drops := []
	for pickup in pickups():
		drops.append({"id": String(pickup.item.id), "count": pickup.count, "x": pickup.position.x, "y": pickup.position.y})
	var bonus := []
	for enemy in enemies:
		bonus.append(enemy.bonus_given)
	var saved := SaveGame.write({
		"bag": ninja.inventory.to_save(),
		"equipment": ninja.equipment.to_save(),
		"progression": ninja.progression.to_save(),
		"skills": ninja.caster.to_save(),
		"map": area_map.to_save(),
		"pickups": drops,
		"bonus_given": bonus,
		"quest_beetle_down": quest_beetle.is_defeated(),
		"traversal_unlocked": ninja.traversal.enabled,
		"completed": ninja.finished,
	})
	if not saved and not save_failed:
		hud.toast("Không lưu được tiến trình")
	save_failed = not saved


## Applies the save, if any. Health and mana start full; the player starts at the checkpoint they reached.
func load_progress() -> void:
	var data := SaveGame.read()
	if data.is_empty():
		place_starting_weapons()
		return
	loading = true
	ninja.inventory.load_save(_as_array(data.get("bag")))
	ninja.equipment.load_save(_as_dict(data.get("equipment")))
	ninja.progression.load_save(_as_dict(data.get("progression")))
	ninja.caster.load_save(_as_dict(data.get("skills")))
	if bool(data.get("traversal_unlocked", false)) and ninja.has_skill(DASH_ID):
		enable_traversal()
	area_map.load_save(str(data.get("map", "")))
	var bonus := _as_array(data.get("bonus_given"))
	for index in range(mini(bonus.size(), enemies.size())):
		enemies[index].bonus_given = bool(bonus[index])
	if bool(data.get("quest_beetle_down", false)):
		quest_beetle.retire()
	for entry in _as_array(data.get("pickups")):
		if not entry is Dictionary:
			continue
		var item := ItemDB.find(str(entry.get("id", "")))
		if item != null:
			spawn_pickup(item, Vector2(float(entry.get("x", 0.0)), float(entry.get("y", 0.0))), maxi(1, int(entry.get("count", 1))))
	var start_x := CHECKPOINT_X if ninja.has_skill(DASH_ID) else START_X
	if bool(data.get("completed", false)) and ninja.has_skill(DASH_ID):
		ninja.respawn(Vector2(EXIT_X - 8.0, GROUND_Y))
		ninja.finished = true
	else:
		ninja.respawn(Vector2(start_x, GROUND_Y - 3.0))
	loading = false
	hud.toast("Đã tải tiến trình đã lưu")


static func _as_array(value) -> Array:
	return value if value is Array else []


static func _as_dict(value) -> Dictionary:
	return value if value is Dictionary else {}


func update_hud() -> void:
	var objective := "Đánh bại Bọ Vỏ Cây"
	if shard_pickup() != null:
		objective = "Tiến lại gần Mảnh Vỏ Cây để nhặt"
	if not ninja.has_skill(DASH_ID) and ninja.position.x >= GAP_END:
		objective = "Cổng còn khóa · Quay lại bờ trái tìm Mảnh Vỏ Cây"
	if ninja.has_skill(DASH_ID):
		objective = "Qua suối · Nhảy + K để lướt, hoặc bơi tới bờ bên kia"
		if ninja.traversal.enabled:
			if ninja.position.x >= GAP_END:
				objective = "Đi tới cổng rừng"
			elif ninja.traversal.mode == Ninja.RiverTraversal.Mode.WATER_RUN:
				objective = "Chạy trên mặt nước · Giữ hướng để sang bờ"
			else:
				objective = "Giữ hướng để chạy qua suối · Bấm Nhảy hai lần để nhảy đúp"
	if ninja.traversal.mode == Ninja.RiverTraversal.Mode.SWIM:
		objective = "Bơi · Nhảy sát bờ để lên" if hud.touch_mode else "Bơi · W/S để nổi và lặn · Space sát bờ để lên"
	elif ninja.traversal.mode == Ninja.RiverTraversal.Mode.WALL_RUN:
		objective = "Đang leo vách · Nhảy để bật ra" if hud.touch_mode else "Đang leo vách · Space để bật ra"
	hud.refresh(objective, ninja.finished)


## Markers for the map tab: {pos, kind, label, always}.
func map_markers() -> Array[Dictionary]:
	var markers: Array[Dictionary] = [
		{"pos": Vector2(EXIT_X, GROUND_Y), "kind": "gate", "label": "Cổng rừng", "always": true},
		{"pos": Vector2(LANTERN_X, GROUND_Y), "kind": "sign", "label": "Điểm hồi sinh", "always": false},
	]
	var shard_drop := shard_pickup()
	if not ninja.has_skill(DASH_ID):
		var quest_pos := shard_drop.position if shard_drop != null else quest_beetle.position
		markers.append({"pos": quest_pos, "kind": "quest", "label": "Mảnh Vỏ Cây", "always": true})
	for pickup in pickups():
		if pickup != shard_drop:
			markers.append({"pos": pickup.position, "kind": "item", "label": pickup.item.display_name, "always": false})
	return markers


func update_camera() -> void:
	var x := ninja.position.x
	var river := smoothstep(575.0, 875.0, x)
	var zoom := lerpf(1.52, 1.0, river)
	var half_width := VIEW_SIZE.x / (2.0 * zoom)
	var follow := maxf(x + 130.0, half_width - 58.0)
	var bank_center := clampf(1050.0 + (x - 920.0) * 0.18, 995.0, 1080.0)
	var center_x := lerpf(follow, bank_center, smoothstep(650.0, 945.0, x))
	var ground_screen_y := lerpf(468.0, 359.0, river)
	camera.zoom = Vector2(zoom, zoom)
	camera.position = Vector2(center_x, GROUND_Y + (VIEW_SIZE.y * 0.5 - ground_screen_y) / zoom)
	camera.offset = shake_offset()
	camera.force_update_scroll()


func _on_ninja_struck(point: Vector2, dir: float, enemy: Enemy, damage: int, finisher: bool, skill: bool) -> void:
	var kind := ImpactFx.Kind.SKILL if skill else (ImpactFx.Kind.FINISHER if finisher else ImpactFx.Kind.NORMAL)
	impact_fx.enemy_hit(point, dir, enemy.global_position.y, enemy.data.hit_colors, damage, kind, enemy.health.is_dead())


func _on_enemy_status_tick(enemy: Enemy, damage: int, kind: WeaponEffect.Kind) -> void:
	var point := enemy.global_position - Vector2(0, 20)
	impact_fx.periodic_hit(point, GROUND_Y, enemy.data.hit_colors, damage, kind)


func _on_enemy_status_impact(enemy: Enemy, kind: WeaponEffect.Kind, landed: bool) -> void:
	var point := enemy.global_position - Vector2(0, 3 if landed else 20)
	impact_fx.status_hit(point, GROUND_Y, kind, landed)


func _on_ninja_hurt(point: Vector2, dir: float, damage: int) -> void:
	impact_fx.player_hit(point, dir, ninja.global_position.y, damage)


func _on_impact(strength: float) -> void:
	if GameFeel.screen_shake:
		shake = maxf(shake, strength)
		shake_time = SHAKE_TIME


## Random offset fading out over SHAKE_TIME. Uses its own generator so loot rolls stay seeded.
func shake_offset() -> Vector2:
	if not GameFeel.screen_shake or shake_time <= 0.0:
		return Vector2.ZERO
	var amount := shake * shake_time / SHAKE_TIME
	return Vector2(shake_rng.randf_range(-amount, amount), shake_rng.randf_range(-amount, amount)).round()


func _draw() -> void:
	if camera == null or ninja == null:
		return
	var view := VIEW_SIZE / camera.zoom
	var top_left := camera.position - view * 0.5
	var drift := clampf((camera.position.x - 230.0) / 850.0, 0.0, 1.0)
	var overhang := 260.0 / camera.zoom.x
	draw_texture_rect(BACKDROP, Rect2(top_left - Vector2(overhang * drift, 0), view + Vector2(overhang, 0)), false)
	ForestArt.tree(self, Vector2(-55, GROUND_Y + 48), 374)
	var river_trees := smoothstep(455.0, 553.0, top_left.x)
	if river_trees > 0.0:
		ForestArt.tree(self, Vector2(top_left.x - 24, GROUND_Y + 32), 481, river_trees)
	ForestArt.water(self, GAP_START - 95, GAP_END + 115, GROUND_Y, elapsed)
	ForestArt.boulders(self, Vector2(12, GROUND_Y + 2), 147)
	ForestArt.boulders(self, Vector2(347, GROUND_Y + 4), 49, Color("#789798"))
	ForestArt.boulders(self, Vector2(490, GROUND_Y + 4), 74, Color("#769598"))
	ForestArt.boulders(self, Vector2(570, GROUND_Y + 2), 93)
	ForestArt.boulders(self, Vector2(1477, GROUND_Y + 2), 111)

	var has_dash := ninja.has_skill(DASH_ID)
	ForestArt.checkpoint(self, Vector2(LANTERN_X - 18, GROUND_Y), has_dash, elapsed)
	ForestArt.gate(self, Vector2(EXIT_X, GROUND_Y), has_dash)
	if has_dash and absf(ninja.position.x - LANTERN_X) < 63.0 and ninja.is_on_floor():
		draw_world_hint(Vector2(LANTERN_X - 20, GROUND_Y - 148), "Điểm hồi sinh")
	var shard := shard_pickup()
	if shard != null and absf(ninja.position.x - shard.position.x) < 100.0:
		draw_world_hint(shard.position + Vector2(0, -35), "Đến gần để nhặt")


func draw_river_surface(canvas: Node2D) -> void:
	if not ninja.traversal.enabled:
		return
	canvas.draw_rect(WATER, Color(0.13, 0.42, 0.50, 0.23))
	canvas.draw_line(WATER.position, Vector2(WATER.end.x, WATER.position.y), Color("#9ac9b9"), 2.0)
	for x in [GAP_START, GAP_END]:
		for y in range(int(GROUND_Y) + 19, int(WATER.position.y), 17):
			var at := Vector2(x, y)
			canvas.draw_polyline(PackedVector2Array([at + Vector2(-4, 3), at + Vector2(0, -2), at + Vector2(4, 3)]), ForestArt.FOAM, 2.0)
	var mode := ninja.traversal.mode
	if mode == Ninja.RiverTraversal.Mode.WATER_RUN or mode == Ninja.RiverTraversal.Mode.SWIM:
		ForestArt.wake(canvas, ninja.position, WATER.position.y, ninja.facing, mode == Ninja.RiverTraversal.Mode.SWIM, elapsed)


func draw_ground(canvas: CanvasItem) -> void:
	const LEFT_BANK_WIDTH := 306.0
	ForestArt.meadow(canvas, Rect2(-65, GROUND_Y, GAP_START - LEFT_BANK_WIDTH + 65, 205))
	ForestArt.bank(canvas, Vector2(GAP_START, GROUND_Y), LEFT_BANK_WIDTH, false)
	ForestArt.bank(canvas, Vector2(GAP_END, GROUND_Y), WORLD_WIDTH - GAP_END + 25, true)
	for index in range(2, TERRAIN.size()):
		ForestArt.shelf(canvas, TERRAIN[index])


func draw_world_hint(at: Vector2, label: String) -> void:
	var font := ThemeDB.fallback_font
	var width := ceilf(font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x) + 16
	var rect := Rect2(at - Vector2(width * 0.5, 16), Vector2(width, 20))
	draw_rect(rect, Color(Palette.PANEL_DEEP, 0.84))
	draw_string(font, rect.position + Vector2(0, 14), label, HORIZONTAL_ALIGNMENT_CENTER, width, 12, Palette.XP)
