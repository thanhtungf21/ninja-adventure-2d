extends Node2D
## Rừng Bờ Suối: terrain, enemies, drops, checkpoint, area map and the exit gate.

const Hud := preload("res://demo/hud.gd")
const GameMenu := preload("res://demo/game_menu.gd")
const MUSHROOM := preload("res://enemies/data/mushroom.tres")
const BEETLE := preload("res://enemies/data/beetle.tres")
const SHARD := preload("res://items/data/bark_shard.tres")
const BAMBOO_SWORD := preload("res://items/data/bamboo_sword.tres")
const CLOTH_HAT := preload("res://items/data/cloth_hat.tres")
const CLOTH_ARMOR := preload("res://items/data/cloth_armor.tres")
const GRASS_BOOTS := preload("res://items/data/grass_boots.tres")

const GROUND_Y := 416.0
const START_X := 110.0
const GAP_START := 850.0
## Gap is 260px: a plain jump at the speed cap (+15%) with coyote time still falls short.
const GAP_END := 1110.0
const EXIT_X := 1375.0
const WORLD_WIDTH := 1540
const VIEW_WIDTH := 960
const INK := Color("#142738")
const MINT := Color("#89e8ca")
const GOLD := Color("#ffd79b")
const PICKUP_RADIUS := 34.0

const TERRAIN: Array[Rect2] = [
	Rect2(0, GROUND_Y, GAP_START, 144),
	Rect2(GAP_END, GROUND_Y, WORLD_WIDTH - GAP_END, 144),
	Rect2(289, 376, 110, 21),
	Rect2(445, 349, 92, 21),
]

const DASH_ID := &"wind_dash"
const CHECKPOINT_X := 764.0

var ninja: Ninja
var hud: Hud
var menu: GameMenu
var camera: Camera2D
var area_map: AreaMap
var enemies: Array[Enemy] = []
var quest_beetle: Beetle
var guard_beetle: Beetle
var rng := RandomNumberGenerator.new()
var elapsed := 0.0
## True while a save is being applied, so loading does not write the file back.
var loading := false
var save_queued := false
## Remembers a failed write so the warning toast shows once, not every frame.
var save_failed := false


func _ready() -> void:
	for piece in TERRAIN:
		var body := StaticBody2D.new()
		body.collision_layer = Layers.WORLD
		body.collision_mask = 0
		var collider := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = piece.size
		collider.shape = shape
		body.position = piece.get_center()
		body.add_child(collider)
		add_child(body)

	area_map = AreaMap.new("Rừng Bờ Suối", Vector2(WORLD_WIDTH, 540), TERRAIN)
	area_map.view = Rect2(0, 250, WORLD_WIDTH, 290)

	ninja = Ninja.new()
	ninja.position = Vector2(START_X, GROUND_Y)
	add_child(ninja)
	ninja.progression.leveled_up.connect(func(level: int) -> void:
		hud.toast("Lên cấp %d! +1 điểm kỹ năng (Tab để nâng)" % level))

	# The low platform at x 289–399 leaves only 19px of headroom, so the first mushroom stays left of it.
	var first := spawn_enemy(Mushroom.new(MUSHROOM, Vector2(230, GROUND_Y), 185.0, 250.0))
	first.bonus_drops = [CLOTH_HAT]
	var second := spawn_enemy(Mushroom.new(MUSHROOM, Vector2(500, GROUND_Y), 460.0, 560.0))
	second.bonus_drops = [GRASS_BOOTS]
	quest_beetle = spawn_enemy(Beetle.new(BEETLE, Vector2(650, GROUND_Y), 610.0, 751.0))
	quest_beetle.drops_quest = true
	quest_beetle.bonus_drops = [BAMBOO_SWORD]
	guard_beetle = spawn_enemy(Beetle.new(BEETLE, Vector2(1245, GROUND_Y), 1190.0, 1300.0))
	guard_beetle.bonus_drops = [CLOTH_ARMOR]

	camera = Camera2D.new()
	camera.position = Vector2(VIEW_WIDTH / 2.0, 270)
	add_child(camera)
	var overlay := CanvasLayer.new()
	add_child(overlay)
	hud = Hud.new()
	overlay.add_child(hud)
	hud.bind(ninja)
	menu = GameMenu.new()
	overlay.add_child(menu)
	menu.bind(ninja, self)
	load_progress()
	for source in [ninja.inventory.changed, ninja.equipment.changed, ninja.progression.changed, ninja.caster.levels_changed]:
		source.connect(queue_save)
	update_hud()


func spawn_enemy(enemy: Enemy) -> Enemy:
	enemy.target = ninja
	enemy.defeated.connect(_on_enemy_defeated)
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
	for index in range(enemy.data.loot_items.size()):
		if rng.randf() < enemy.data.loot_chances[index]:
			drops.append(enemy.data.loot_items[index])
	for index in range(drops.size()):
		var offset := (index - (drops.size() - 1) / 2.0) * 26.0
		spawn_pickup(drops[index], Vector2(enemy.position.x + offset, GROUND_Y - 16.0))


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
		# After the ending R starts a new game; mid-run it reloads the last save.
		if ninja.finished:
			SaveGame.erase()
		get_tree().reload_current_scene()
		return
	elapsed += delta
	if not ninja.finished:
		collect_pickups()
		if ninja.position.y > 590.0 or ninja.health.is_dead():
			reset_ninja()
		ninja.position.x = clampf(ninja.position.x, 15.0, WORLD_WIDTH - 16.0)
		if area_map.discover_around(ninja.position):
			queue_save()
		if ninja.has_skill(DASH_ID) and ninja.position.x >= EXIT_X and ninja.is_on_floor():
			ninja.finished = true
			ninja.velocity = Vector2.ZERO

	camera.position.x = clampf(ninja.position.x, VIEW_WIDTH / 2.0, WORLD_WIDTH - VIEW_WIDTH / 2.0)
	update_hud()
	queue_redraw()


## Respawn at the checkpoint. Bag, equipment, levels and items on the ground are kept.
func reset_ninja() -> void:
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
	if loading or save_queued:
		return
	save_queued = true
	save_progress.call_deferred()


func save_progress() -> void:
	save_queued = false
	if loading or ninja == null:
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
	})
	if not saved and not save_failed:
		hud.toast("Không lưu được tiến trình")
	save_failed = not saved


## Applies the save, if any. Health and mana start full; the player starts at the checkpoint they reached.
func load_progress() -> void:
	var data := SaveGame.read()
	if data.is_empty():
		return
	loading = true
	ninja.inventory.load_save(_as_array(data.get("bag")))
	ninja.equipment.load_save(_as_dict(data.get("equipment")))
	ninja.progression.load_save(_as_dict(data.get("progression")))
	ninja.caster.load_save(_as_dict(data.get("skills")))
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
	ninja.respawn(Vector2(start_x, GROUND_Y - 3.0))
	loading = false
	hud.toast("Đã tải tiến trình đã lưu")


static func _as_array(value) -> Array:
	return value if value is Array else []


static func _as_dict(value) -> Dictionary:
	return value if value is Dictionary else {}


func update_hud() -> void:
	var objective := "Tiến về phía trước và đánh bại Bọ Vỏ Cây."
	if shard_pickup() != null:
		objective = "Tiến lại gần để nhặt Mảnh Vỏ Cây."
	if ninja.has_skill(DASH_ID):
		objective = "Chạy tới mép vực, nhảy rồi nhấn K giữa không trung."
		if ninja.position.x > GAP_END:
			objective = "Đi tới cổng rừng."
	hud.refresh(objective, ninja.finished)


## Markers for the map tab: {pos, kind, label, always}.
func map_markers() -> Array[Dictionary]:
	var markers: Array[Dictionary] = [
		{"pos": Vector2(EXIT_X, GROUND_Y), "kind": "gate", "label": "Cổng rừng", "always": true},
		{"pos": Vector2(801, GROUND_Y), "kind": "sign", "label": "Điểm hồi sinh", "always": false},
	]
	var shard_drop := shard_pickup()
	if not ninja.has_skill(DASH_ID):
		var quest_pos := shard_drop.position if shard_drop != null else quest_beetle.position
		markers.append({"pos": quest_pos, "kind": "quest", "label": "Mảnh Vỏ Cây", "always": true})
	for pickup in pickups():
		if pickup != shard_drop:
			markers.append({"pos": pickup.position, "kind": "item", "label": pickup.item.display_name, "always": false})
	return markers


func _draw() -> void:
	if camera == null:
		return
	var left := camera.position.x - VIEW_WIDTH / 2.0
	draw_forest(left)
	for piece in TERRAIN:
		draw_terrain(piece)
	draw_sign(801.0)
	draw_gate()


func draw_forest(left: float) -> void:
	var sky := Color("#20364d")
	var haze := Color("#82b6a5")
	for band in range(36):
		var y := band * 15.0
		draw_rect(Rect2(left - 2, y, VIEW_WIDTH + 4, 16), sky.lerp(haze, float(band) / 35.0))
	draw_circle(Vector2(left * 0.83 + 741, 153), 56, Color("#b9cdb0"))
	draw_circle(Vector2(left * 0.83 + 741, 153), 45, Color("#e8d7ab"))

	for index in range(8):
		var x := index * 257.0 + left * 0.73 - 170.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, 396), Vector2(x + 133, 238 + (index % 3) * 24),
			Vector2(x + 204, 293), Vector2(x + 280, 396)
		]), Color("#526e7c"))
	for layer in range(2):
		var parallax := 0.48 - layer * 0.22
		var pine := Color("#3b626b").lerp(Color("#274954"), float(layer))
		for index in range(16):
			var x := index * 126.0 + left * parallax - 110.0 + layer * 44.0
			var height := 95.0 + ((index * 71 + layer * 17) % 148)
			draw_pine(Vector2(x, 422 - (index % 3) * 9), height, pine)

	draw_rect(Rect2(GAP_START, 463, GAP_END - GAP_START, 77), Color("#233c50"))
	for index in range(12):
		var space := GAP_END - GAP_START - 54.0
		var x := GAP_START + fposmod(index * 43.0 + elapsed * 28.0, space)
		var y := 473.0 + (index * 11 % 71)
		draw_line(Vector2(x, y), Vector2(x + 27 + index % 4 * 5, y), Color("#59938e"), 2)

	for index in range(22):
		var x := fposmod(index * 123.0 + elapsed * (7 + index % 6), WORLD_WIDTH)
		var y := 119.0 + index * 39 % 263 + sin(elapsed + index) * 5.0
		draw_circle(Vector2(x, y), 1.0 + index % 3 * 0.4, Color(0.87, 0.97, 0.76, 0.36))


func draw_pine(base: Vector2, height: float, color: Color) -> void:
	draw_rect(Rect2(base.x - 3, base.y - height * 0.82, 6, height * 0.82), color)
	for branch in range(3):
		var point := base - Vector2(0, height * (1.0 - branch * 0.22))
		var width := height * (0.11 + branch * 0.06)
		draw_colored_polygon(PackedVector2Array([
			point, point + Vector2(-width, height * 0.48), point + Vector2(width, height * 0.48)
		]), color)


func draw_terrain(piece: Rect2) -> void:
	draw_rect(piece, Color("#1b303f"))
	draw_rect(Rect2(piece.position, Vector2(piece.size.x, 7)), Color("#5a9a79"))
	draw_line(piece.position, Vector2(piece.end.x, piece.position.y), Color("#a3cca0"), 2)
	for index in range(1, int(piece.size.x / 24.0) + 1):
		var x := piece.position.x + index * 22
		var y := piece.position.y
		draw_line(Vector2(x, y + 10), Vector2(x + index % 5, y + 13 + index % 4), Color("#304d53"), 2)
		if index % 3 != 0:
			draw_line(Vector2(x, y - 1), Vector2(x - 4, y - 5 - index % 5), Color("#81b58f"), 2)


func draw_sign(x: float) -> void:
	draw_rect(Rect2(x - 3, GROUND_Y - 39, 6, 39), Color("#3c363f"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(x - 22, 366), Vector2(x + 16, 366), Vector2(x + 25, 376),
		Vector2(x + 16, 386), Vector2(x - 22, 386)
	]), Color("#b88f6d"))
	draw_line(Vector2(x - 11, 376), Vector2(x + 16, 376), INK, 2)


func draw_gate() -> void:
	var center := Vector2(EXIT_X, GROUND_Y - 52)
	draw_rect(Rect2(center + Vector2(-30, -24), Vector2(9, 76)), INK)
	draw_rect(Rect2(center + Vector2(21, -24), Vector2(9, 76)), INK)
	draw_rect(Rect2(center + Vector2(-41, -31), Vector2(82, 10)), INK)
	draw_rect(Rect2(center + Vector2(-35, -28), Vector2(70, 3)), MINT)
	draw_rect(Rect2(center + Vector2(-20, -10), Vector2(40, 62)), Color(0.53, 0.91, 0.79, 0.23))
	draw_circle(center + Vector2(0, 10), 8 + sin(elapsed * 3.0) * 2.0, MINT)
