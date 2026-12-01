extends SceneTree
## Capture either the current build or an isolated copy with the W3–W7 art proposal applied.

const Menu = preload("res://demo/game_menu.gd")
const WEAPONS := {
	"stream_sabers": "steel_sabers",
	"bamboo_spear": "iron_spear",
	"grass_sickle": "steel_sickle",
	"wood_glaive": "steel_glaive",
	"wooden_sword": "bamboo_sword",
	"bamboo_staff": "ironwood_staff",
	"gold_bamboo_sword": "thunder_staff",
}
var output_dir: String
var world: Node2D
var ninja: Ninja

func _initialize() -> void:
	run.call_deferred()

func capture(name: String) -> void:
	ninja.queue_redraw()
	world.menu.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	print(name, " ", root.get_texture().get_image().save_png(output_dir.path_join(name + ".png")))

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("Pass a screenshot output directory after --")
		quit(2)
		return
	output_dir = args[0]
	if DirAccess.make_dir_recursive_absolute(output_dir) != OK:
		printerr("Could not create ", output_dir)
		quit(2)
		return
	SaveGame.path = "user://w3w7_preview.json"
	SaveGame.erase()
	GameFeel.settings_path = "user://w3w7_preview.cfg"
	change_scene_to_file("res://demo/forest.tscn")
	await process_frame
	for i in range(12):
		await physics_frame
	world = current_scene
	ninja = world.ninja
	for enemy in world.enemies:
		enemy.retire()
	ninja.respawn(Vector2(685, world.GROUND_Y))
	for i in range(12):
		await physics_frame
	ninja.set_physics_process(false)
	for id in WEAPONS:
		var item := ItemDB.find(id)
		var alternate := ItemDB.find(WEAPONS[id])
		ninja.equipment.set_item(ItemData.Slot.WEAPON, item)
		for face in [1.0, -1.0]:
			var side := "right" if face > 0 else "left"
			ninja.facing = face
			await capture(id + "-" + side + "-idle")
			ninja.blocking = true
			await capture(id + "-" + side + "-guard")
			ninja.blocking = false
			for i in range(item.weapon.steps.size()):
				ninja.combo_timer = 1.0
				ninja.combo_next = i
				ninja._start_attack()
				ninja.action_time = ninja.swing.active_from - 0.01
				if i == 0 and face > 0:
					await capture(id + "-wind")
				ninja.action_time = (ninja.swing.active_from + ninja.swing.active_to) * 0.5
				await capture("%s-%s-%d" % [id, side, i + 1])
				ninja._end_action()
		ninja.inventory.add(item)
		ninja.inventory.add(alternate)
		world.menu.open(Menu.Tab.BAG)
		world.menu.bag_focus = 0
		await capture(id + "-menu")
		world.menu.close()
		world.menu.open(Menu.Tab.CHARACTER)
		await capture(id + "-character")
		world.menu.close()
		ninja.inventory.remove_at(1, 1)
		ninja.inventory.remove_at(0, 1)
		ninja.equipment.set_item(ItemData.Slot.WEAPON, alternate)
		ninja.facing = 1.0
		await capture(str(alternate.id) + "-right-idle")
		ninja.facing = -1.0
		await capture(str(alternate.id) + "-left-idle")
	ninja.equipment.set_item(ItemData.Slot.WEAPON, ItemDB.find("stream_sabers"))
	ninja.facing = 1.0
	ninja.velocity.x = 60.0
	await capture("hidden-run")
	ninja.velocity.x = 0.0
	ninja._set_crouching(true)
	await capture("hidden-crouch")
	ninja._set_crouching(false)
	ninja._begin(Ninja.Action.DASH, 0.25)
	await capture("hidden-dash")
	ninja._end_action()
	ninja.equipment.set_item(ItemData.Slot.WEAPON, null)
	await capture("hidden-empty")
	quit()
