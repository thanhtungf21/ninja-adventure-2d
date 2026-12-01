extends SceneTree
## Without rendering, checks the route and inputs. With rendering, pass an output
## directory after -- to also save paired screenshots.

const COURSE := preload("res://art/concepts/mobility/course.tscn")
const Runner := preload("res://art/concepts/mobility/runner.gd")

var course: Node2D
var output_dir := ""
var failures := 0
var baseline: Dictionary[String, Image] = {}


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().is_empty():
		output_dir = OS.get_cmdline_user_args()[0]
		if DirAccess.make_dir_recursive_absolute(output_dir) != OK:
			printerr("Cannot create ", output_dir)
			quit(2)
			return
	await test_current()
	await test_prototype()
	print("PASS: mobility preview" if failures == 0 else "FAILED: %s mobility checks" % failures)
	quit(0 if failures == 0 else 1)


func test_current() -> void:
	await load_course(true)
	var player: Ninja = course.player
	Input.action_press("move_right")
	check(await until(func() -> bool: return player.position.y > course.RIVER.position.y + 10.0, 100), "current movement drops below the surface")
	await capture("boi")
	check(await until(func() -> bool: return player.position.y > course.RIVER.position.y + 70.0, 30), "current movement keeps sinking")
	await capture("chay-nuoc")
	check(await until(func() -> bool: return course.resets > 0, 45), "current fall returns to the lantern")
	Input.action_release("move_right")

	course.reset_player(Vector2(675, course.START.y))
	await frames(5)
	Input.action_press("move_right")
	Input.action_press("menu_up")
	await frames(40)
	check(player.is_on_floor() and player.is_on_wall(), "current movement stops at the base of the wall")
	await capture("chay-tuong")
	release_inputs()


func test_prototype() -> void:
	await load_course(false)
	var player: Runner = course.player
	Input.action_press("move_right")
	check(await until(func() -> bool: return player.mode == Runner.Mode.WATER_RUN, 100), "run-up enters water-run mode")
	check(await until(func() -> bool: return player.position.x >= 440.0, 40), "runner travels along the surface")
	check(is_equal_approx(player.position.y, course.RIVER.position.y), "feet stay at water level")
	await capture("chay-nuoc")
	check(await until(func() -> bool: return player.position.x >= 650.0 and player.is_on_floor(), 90), "water run ends with a landing on the opposite shore")

	Input.action_press("menu_up")
	check(await until(func() -> bool: return player.mode == Runner.Mode.WALL_RUN and player.position.y <= 318.0, 90), "holding up and toward the rock runs up the wall")
	await capture("chay-tuong")
	check(await until(func() -> bool: return player.is_on_floor() and player.position.y < 250.0, 80), "wall runner lands on the ledge")
	Input.action_release("menu_up")
	check(await until(func() -> bool: return player.position.x >= 916.0 and player.is_on_floor(), 90), "walk off the ledge to the right")
	Input.action_release("move_right")
	Input.action_press("move_left")
	Input.action_press("menu_up")
	check(await until(func() -> bool: return player.mode == Runner.Mode.WALL_RUN and player.position.y <= 327.0, 70), "the opposite face of the wall also works")
	Input.action_press("jump")
	await frames(2)
	Input.action_release("jump")
	check(player.mode == Runner.Mode.LAND and player.velocity.x > 0.0 and player.velocity.y < 0.0,
		"space kicks away from the wall")
	release_inputs()

	course.reset_player(Vector2(685, course.START.y))
	await frames(5)
	Input.action_press("move_left")
	check(await until(func() -> bool: return player.mode == Runner.Mode.WATER_RUN and player.position.x < 510.0, 85), "water running works from right to left")
	Input.action_release("move_left")
	check(await until(func() -> bool: return player.mode == Runner.Mode.SWIM, 12), "letting go of the direction transitions to swimming")
	await frames(24)
	await capture("boi")

	Input.action_press("crouch")
	check(await until(func() -> bool: return player.position.y >= 500.0, 65), "holding down dives")
	await frames(45)
	check(player.is_on_floor() and player.position.y <= course.RIVER.end.y + 1.0, "the riverbed stops the dive")
	Input.action_release("crouch")
	Input.action_press("menu_up")
	check(await until(func() -> bool: return player.position.y <= course.RIVER.position.y + 33.0, 75), "holding up returns to the surface")
	Input.action_release("menu_up")
	Input.action_press("move_left")
	check(await until(func() -> bool: return player.is_on_wall(), 100), "swim back to the riverbank")
	Input.action_press("jump")
	await frames(2)
	Input.action_release("jump")
	check(await until(func() -> bool: return player.position.x < 302.0 and player.is_on_floor(), 75), "space lets the swimmer get out on the bank")
	release_inputs()
	Input.action_press("restart")
	await frames(2)
	Input.action_release("restart")
	check(player.position.is_equal_approx(course.START) and player.mode == Runner.Mode.LAND, "reset returns to the lantern in land mode")


func load_course(original: bool) -> void:
	if course != null:
		course.queue_free()
		await process_frame
	course = COURSE.instantiate()
	course.baseline = original
	root.add_child(course)
	await frames(8)


func release_inputs() -> void:
	for action in ["move_right", "move_left", "menu_up", "crouch", "jump"]:
		Input.action_release(action)


func frames(count: int) -> void:
	for index in range(count):
		await physics_frame


func until(condition: Callable, limit: int) -> bool:
	for index in range(limit):
		if condition.call():
			return true
		await physics_frame
	return condition.call()


func check(passed: bool, description: String) -> void:
	if not passed:
		failures += 1
		printerr("FAIL: ", description)
	else:
		print("ok: ", description)


func capture(id: String) -> void:
	if output_dir.is_empty():
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var shot := root.get_texture().get_image()
	if course.baseline:
		baseline[id] = shot
	else:
		var previous := baseline[id]
		if shot.get_size() != previous.get_size():
			check(false, "capture viewports have the same dimensions")
			return
		var comparison := Image.create(shot.get_width() * 2, shot.get_height(), false, shot.get_format())
		var area := Rect2i(Vector2i.ZERO, shot.get_size())
		comparison.blit_rect(previous, area, Vector2i.ZERO)
		comparison.blit_rect(shot, area, Vector2i(shot.get_width(), 0))
		check(comparison.save_png(output_dir.path_join(id + ".png")) == OK, "saved " + id)
