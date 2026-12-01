extends RefCounted
## Loose weapon sprites painted in code, one pixel = one world pixel at in-game scale.
## Each sprite faces right with its grip point recorded, so a pose can place and
## rotate it (see docs/adr/0003-layered-actor-sprites.md). ActorArt draws these in the hand
## for non-sword weapons until the hand-painted atlas exists; the concept sheet uses them too.
## Items of the same type share a painter and differ only in palette and accents.

const OUTLINE := Color("#21180f")

static var _cache := {}


## Texture and grip point (in sprite pixels) for `id`.
static func sprite(id: StringName) -> Dictionary:
	if not _cache.has(id):
		var painted := _paint(id)
		var image: Image = painted.image
		_outline(image)
		_cache[id] = {"texture": ImageTexture.create_from_image(image), "grip": painted.grip, "size": Vector2(image.get_size())}
	return _cache[id]


## Draws `id` with its grip at `at`, rotated by `angle` and mirrored when `face` < 0.
static func draw(canvas: CanvasItem, id: StringName, at: Vector2, angle := 0.0, scale := 1.0, face := 1.0) -> void:
	var data := sprite(id)
	canvas.draw_set_transform(at, angle * face, Vector2(scale * face, scale))
	canvas.draw_texture(data.texture, -data.grip)
	canvas.draw_set_transform(Vector2.ZERO)


static func _paint(id: StringName) -> Dictionary:
	match id:
		# Kiếm
		&"wooden_sword":
			return _sword(Color("#c08a4e"), Color("#9a6a38"), Color("#dcae72"), 4, Color("#6b4a32"), Color("#a37d55"), 0)
		&"bamboo_sword":
			return _sword(Color("#b7c46a"), Color("#8a9a48"), Color("#dfe59a"), 3, Color("#e6d6b0"), Color("#b9a47f"), 8)
		&"gold_bamboo_sword":
			return _sword(Color("#e7c35a"), Color("#b8902f"), Color("#fff0a0"), 3, Color("#a83a32"), Color("#d8705f"), 6)
		# Côn
		&"bamboo_staff":
			return _staff(Color("#c9b25a"), Color("#9c8a3e"), Color("#e6d58a"), Color("#7d6e2f"), Color("#b5583a"), Color("#8a3f2a"), 13, Color.TRANSPARENT)
		&"ironwood_staff":
			return _staff(Color("#5a3826"), Color("#3f2619"), Color("#7a5038"), Color("#2f1c12"), Color("#b08a4a"), Color("#7d5f30"), 0, Color.TRANSPARENT)
		&"thunder_staff":
			return _staff(Color("#3d4248"), Color("#2a2e33"), Color("#5c636b"), Color("#22262a"), Color("#c9d3d8"), Color("#8b979d"), 0, Color("#8fd3ff"))
		# Song đao
		&"stream_sabers":
			return _saber(Color("#7f9a98"), Color("#5d7472"), Color("#c4d6cf"), Color("#6b4a32"), Color("#a37d55"), Color("#5f6d6b"))
		&"steel_sabers":
			return _saber(Color("#a9b4b8"), Color("#6f7b80"), Color("#e3ecee"), Color("#3d2b22"), Color("#5e4536"), Color("#b08a4a"))
		&"blood_moon_sabers":
			return _saber(Color("#59606a"), Color("#3c4148"), Color("#d5464a"), Color("#2b1d1d"), Color("#7a2a2a"), Color("#a83a32"))
		# Thương
		&"bamboo_spear":
			return _spear(Color("#c9b25a"), Color("#9c8a3e"), Color("#9aa6a2"), Color("#6f7b78"), Color("#d7e0dc"), Color.TRANSPARENT, 12, Color.TRANSPARENT)
		&"iron_spear":
			return _spear(Color("#6b4a32"), Color("#4d3423"), Color("#a9b4b8"), Color("#6f7b80"), Color("#e3ecee"), Color("#b5583a"), 0, Color.TRANSPARENT)
		&"root_spear":
			return _spear(Color("#5a3e2a"), Color("#3f2b1d"), Color("#5fb7a0"), Color("#3f8a77"), Color("#a8e6d3"), Color.TRANSPARENT, 0, Color("#7fae4a"))
		# Đại đao
		&"wood_glaive":
			return _glaive(Color("#6e4a2f"), Color("#c09a6b"), Color("#8a8f3c"), Color("#5a3826"))
		&"steel_glaive":
			return _glaive(Color("#8e999e"), Color("#e3ecee"), Color("#5f6a6f"), Color("#3d2b22"))
		&"amber_glaive":
			return _glaive(Color("#d9892e"), Color("#ffd28a"), Color("#a5611c"), Color("#4a2f1e"))
		# Liềm
		&"grass_sickle":
			return _sickle(Color("#8a7a6a"), Color("#655748"), Color("#c2b4a2"), Color("#9a6a38"), Color.TRANSPARENT)
		&"steel_sickle":
			return _sickle(Color("#a9b4b8"), Color("#6f7b80"), Color("#e3ecee"), Color("#3d2b22"), Color.TRANSPARENT)
		&"spore_sickle":
			return _sickle(Color("#8d6fae"), Color("#644d80"), Color("#d6c4ee"), Color("#4a3a2a"), Color("#d6e08a"))
	push_warning("WeaponArt: unknown weapon %s" % id)
	return {"image": Image.create(1, 1, false, Image.FORMAT_RGBA8), "grip": Vector2.ZERO}


## Blank canvas with a 1 px margin for the outline.
static func _canvas(width: int, height: int) -> Image:
	return Image.create(width + 2, height + 2, false, Image.FORMAT_RGBA8)


static func _rect(image: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	if color.a > 0.0:
		image.fill_rect(Rect2i(x + 1, y + 1, w, h), color)


static func _dot(image: Image, x: int, y: int, color: Color) -> void:
	if color.a > 0.0:
		image.set_pixel(x + 1, y + 1, color)


## Training sword: wrapped handle, block guard, blade with a light edge and blunt tip.
## `nodes` > 0 adds bamboo joints every `nodes` pixels.
static func _sword(blade: Color, shade: Color, light: Color, width: int, wrap: Color, wrap_light: Color, nodes: int) -> Dictionary:
	var length := 32
	var image := _canvas(length, 6)
	var mid := 3
	_rect(image, 0, mid - 1, 8, 2, wrap)
	for x in range(0, 8, 2):
		_dot(image, x, mid - 1, wrap_light)
	_rect(image, 8, 0, 2, 6, shade.darkened(0.25))
	var top := mid - width / 2
	_rect(image, 10, top, length - 11, width, blade)
	_rect(image, 10, top + width - 1, length - 11, 1, shade)
	_rect(image, 11, top, length - 13, 1, light)
	_rect(image, length - 1, top + 1, 1, maxi(1, width - 2), blade)
	if nodes > 0:
		for x in range(10 + nodes, length - 2, nodes):
			_rect(image, x, top, 1, width, shade.darkened(0.2))
			_dot(image, x + 1, top, light.lightened(0.2))
	return {"image": image, "grip": Vector2(5, mid + 1)}


## Long staff with joints and wrapped or capped ends; held about a third along.
## `rune` paints glowing marks along the shaft.
static func _staff(wood: Color, shade: Color, light: Color, joint: Color, cap: Color, cap_shade: Color, nodes: int, rune: Color) -> Dictionary:
	var length := 54
	var image := _canvas(length, 3)
	_rect(image, 0, 0, length, 3, wood)
	_rect(image, 0, 2, length, 1, shade)
	_rect(image, 0, 0, length, 1, light)
	if nodes > 0:
		for x in range(nodes, length - 4, nodes):
			_rect(image, x, 0, 1, 3, joint)
	else:
		for x in range(16, 24, 2):
			_rect(image, x, 0, 1, 3, joint)
	for x in range(28, 48, 5):
		_dot(image, x, 1, rune)
		_dot(image, x + 1, 1, rune)
	for end in [0, length - 5]:
		_rect(image, end, 0, 5, 3, cap)
		_rect(image, end, 2, 5, 1, cap_shade)
		_dot(image, end + 1, 0, cap.lightened(0.35))
	return {"image": image, "grip": Vector2(18, 2)}


## Short curved saber: wrapped handle, round guard, blade rising slightly to the tip.
static func _saber(blade: Color, shade: Color, edge: Color, wrap: Color, wrap_light: Color, guard: Color) -> Dictionary:
	var image := _canvas(22, 6)
	_rect(image, 0, 3, 6, 2, wrap)
	for x in range(0, 6, 2):
		_dot(image, x, 3, wrap_light)
	_rect(image, 6, 1, 1, 5, guard)
	for x in range(7, 22):
		var t := float(x - 7) / 14.0
		var lift := int(round(t * t * 2.0))
		var thick := 3 if t < 0.7 else (2 if t < 0.93 else 1)
		var top := 2 - lift
		_rect(image, x, top, 1, thick, blade)
		_dot(image, x, top + thick - 1, edge)
		if thick == 3:
			_dot(image, x, top, shade)
	return {"image": image, "grip": Vector2(3, 5)}


## Spear: long shaft, collar, leaf-shaped head. Optional tassel under the collar and
## vine wrapped around the shaft.
static func _spear(shaft: Color, shaft_shade: Color, head: Color, head_shade: Color, head_light: Color, tassel: Color, nodes: int, vine: Color) -> Dictionary:
	var length := 58
	var image := _canvas(length, 7)
	var mid := 3
	_rect(image, 0, mid - 1, 46, 2, shaft)
	_rect(image, 0, mid, 46, 1, shaft_shade)
	if nodes > 0:
		for x in range(nodes, 44, nodes):
			_rect(image, x, mid - 1, 1, 2, shaft_shade.darkened(0.25))
	for x in range(4, 44, 4):
		_dot(image, x, mid - 1 + (x / 4) % 2, vine)
	_rect(image, 45, mid - 2, 2, 4, head_shade)
	if tassel.a > 0.0:
		_rect(image, 43, mid + 1, 3, 3, tassel)
		_dot(image, 42, mid + 3, tassel)
		_dot(image, 44, mid + 3, tassel.lightened(0.25))
	for x in range(47, length):
		var t := float(x - 47) / float(length - 48)
		var half := int(round(sin(minf(t * 1.6, 1.0) * PI * 0.5) * 2.0 * (1.0 - t) + 0.4))
		_rect(image, x, mid - half, 1, half * 2 + 1, head)
		_dot(image, x, mid + half, head_shade)
		if half > 0:
			_dot(image, x, mid - half, head_light)
	return {"image": image, "grip": Vector2(20, mid + 1)}


## Two-handed glaive: long pole, broad blade with a straight back and a curved edge.
static func _glaive(blade: Color, edge: Color, spine: Color, pole: Color) -> Dictionary:
	var image := _canvas(46, 10)
	_rect(image, 0, 6, 20, 2, pole)
	_rect(image, 0, 7, 20, 1, pole.darkened(0.3))
	for x in range(3, 18, 3):
		_dot(image, x, 6, pole.lightened(0.25))
	_rect(image, 19, 4, 2, 6, Color("#b08a4a"))
	for x in range(21, 46):
		var t := float(x - 21) / 24.0
		var top := 2 if t < 0.75 else int(round(2.0 - (t - 0.75) * 8.0))
		var bottom := int(round(9.0 - pow(t, 2.2) * 6.5))
		if bottom <= top:
			continue
		_rect(image, x, top, 1, bottom - top, blade)
		_dot(image, x, bottom - 1, edge)
		_dot(image, x, top, spine)
	return {"image": image, "grip": Vector2(6, 7)}


## Sickle: short handle along the grip, blade rising at the end and curving back,
## sharp edge on the inner side. `spots` adds spore dots on the blade.
static func _sickle(blade: Color, shade: Color, edge: Color, handle: Color, spots: Color) -> Dictionary:
	var image := _canvas(18, 14)
	var base := 12
	_rect(image, 0, base, 14, 2, handle)
	_rect(image, 0, base + 1, 14, 1, handle.darkened(0.3))
	_rect(image, 12, base - 1, 3, 1, shade)
	for step in range(12):
		var x := int(round(14.0 + 3.0 * sin(float(step) / 11.0 * PI * 0.5) - pow(float(step) / 11.0, 2.0) * 11.0))
		var y := base - 1 - step
		var thick := 3 if step < 8 else 2
		_rect(image, x - thick + 1, y, thick, 1, blade)
		_dot(image, x - thick + 1, y, edge)
		if step % 3 == 1:
			_dot(image, x, y, spots)
	return {"image": image, "grip": Vector2(4, base + 1)}


## Dark 1 px outline around every painted pixel, like the actor atlas.
static func _outline(image: Image) -> void:
	var source := image.duplicate()
	var size := image.get_size()
	for y in range(size.y):
		for x in range(size.x):
			if source.get_pixel(x, y).a > 0.0:
				continue
			for step in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n: Vector2i = Vector2i(x, y) + step
				if n.x >= 0 and n.y >= 0 and n.x < size.x and n.y < size.y and source.get_pixel(n.x, n.y).a > 0.0:
					image.set_pixel(x, y, OUTLINE)
					break
