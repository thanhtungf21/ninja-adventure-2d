extends RefCounted
## Original fantasy headwear drawn against the approved Forest actor atlas.

const ACTOR := preload("res://art/actor_art.gd")
const CAP := preload("res://art/concepts/layered-ninja/forest_cap.gd")

enum Style { CLOTH_CAP, HEAD_WRAP, PALM_HAT, GUARD_HELMET }

const HAIR_CUT := [74, 132, 246, 132, 241, 200, 224, 198, 210, 196,
	192, 197, 175, 200, 160, 206, 149, 214, 139, 219, 90, 220, 74, 210]
const ART_BOX := Rect2(106, 142, 156, 112)
const PIXEL := 4
const FIT_OFFSETS := {
	Style.HEAD_WRAP: Vector2(10, 3),
	Style.PALM_HAT: Vector2(12, 2),
	Style.GUARD_HELMET: Vector2(10, 2),
}
const WRAP := [
	["#252531", [139,187, 151,180, 156,173, 170,167, 183,170, 192,169, 205,174, 219,184, 226,194, 224,204, 214,206, 201,201, 185,202, 171,205, 154,209, 145,205, 137,197]],
	["#343448", [143,190, 156,181, 160,175, 173,172, 184,175, 195,174, 209,179, 218,188, 221,197, 218,201, 204,197, 188,199, 166,204, 150,204, 142,198]],
	["#50617b", [157,181, 168,174, 176,173, 186,178, 199,176, 211,183, 211,187, 197,182, 181,184, 165,188, 154,194]],
	["#53627a", [146,196, 164,187, 184,184, 203,183, 217,188, 220,193, 203,189, 185,190, 170,193, 152,201]],
	["#433d54", [153,202, 170,194, 191,191, 210,193, 221,198, 217,202, 206,197, 188,196, 173,198, 159,205]],
	["#59647b", [152,199, 174,191, 197,187, 209,190, 201,191, 177,196, 157,202]],
	["#6e7085", [164,187, 174,182, 185,181, 190,183, 176,185, 167,189]],
	["#786051", [145,191, 153,188, 158,192, 151,198, 144,198]],
	["#9d7861", [148,191, 155,190, 155,193, 148,195]],
]
const LEAF := [
	["#352e30", [127,198, 143,186, 163,166, 178,155, 184,155, 203,169, 218,184, 243,197, 248,207, 230,215, 214,212, 191,208, 168,210, 142,212, 124,206]],
	["#6f6149", [130,198, 148,184, 165,169, 181,158, 199,171, 215,187, 241,200, 239,206, 226,211, 206,206, 187,204, 163,207, 141,208, 129,204]],
	["#b2a077", [132,197, 149,185, 166,169, 180,160, 187,163, 201,175, 215,188, 234,198, 223,199, 190,196, 161,199, 138,203]],
	["#d2bc91", [148,185, 168,168, 180,160, 189,166, 175,171, 161,181, 152,191, 140,196]],
	["#937b57", [181,165, 188,174, 201,186, 220,195, 203,193, 188,181]],
	["#c5b389", [171,173, 177,168, 169,182, 155,192, 149,193]],
	["#d8c396", [131,199, 161,193, 190,191, 220,195, 239,200, 239,204, 221,199, 191,196, 162,198, 133,204]],
	["#524637", [142,205, 168,200, 191,198, 218,202, 235,206, 228,209, 219,207, 192,203, 164,204, 145,208]],
	["#a38c68", [161,208, 167,207, 170,223, 184,236, 199,241, 200,245, 178,239, 165,226]],
]
const HELMET := [
	["#252731", [143,187, 153,172, 169,164, 184,161, 188,153, 194,154, 195,161, 202,165, 217,173, 230,188, 231,200, 224,209, 212,208, 200,204, 187,209, 187,225, 177,235, 164,234, 153,229, 145,220, 143,208]],
	["#404656", [148,190, 158,176, 171,169, 185,166, 200,168, 215,177, 225,189, 227,198, 220,203, 207,203, 199,198, 184,204, 182,224, 175,229, 164,230, 153,223, 148,210]],
	["#627582", [155,185, 164,175, 177,170, 187,169, 201,173, 212,179, 218,187, 204,183, 193,178, 179,179, 164,185, 152,198]],
	["#7a8990", [162,178, 174,173, 186,169, 197,173, 193,176, 181,175, 168,181]],
	["#2f3340", [148,204, 163,198, 179,195, 203,192, 220,195, 227,199, 220,204, 199,199, 185,202, 179,212, 176,226, 166,229, 156,224]],
	["#756451", [150,201, 165,195, 186,192, 205,190, 220,193, 225,198, 218,199, 203,196, 184,198, 165,201, 150,207]],
	["#b28a5e", [181,193, 187,192, 190,195, 187,199, 180,198]],
	["#69747a", [157,208, 166,205, 171,205, 169,212, 157,217]],
	["#826746", [158,218, 163,216, 166,219, 162,224, 158,223]],
]

static var _headwear := {}
static var _body_without_crown := {}


static func draw(canvas: CanvasItem, style: int, pose: StringName, face: float, stride: float,
		centered := true) -> void:
	var frame: Array = ACTOR.FRAMES[pose]
	var region: Rect2 = frame[0]
	var pivot: Vector2 = frame[1]
	var body := CAP.body_transform(pose, face, stride)
	canvas.draw_set_transform_matrix(body)
	draw_atlas_body(canvas, style, pose, region, pivot)
	draw_hat(canvas, style, pose, body, centered)


static func draw_atlas_body(canvas: CanvasItem, style: int, pose: StringName, region: Rect2, pivot: Vector2) -> void:
	if style == Style.CLOTH_CAP:
		canvas.draw_texture_rect_region(ACTOR.ATLAS, Rect2(region.position - pivot, region.size), region)
	else:
		if not _body_without_crown.has(pose):
			var bounds := PackedVector2Array([region.position, Vector2(region.end.x, region.position.y),
				region.end, Vector2(region.position.x, region.end.y)])
			_body_without_crown[pose] = with_hair_cut(bounds, pose)
		for area in _body_without_crown[pose]:
			ACTOR.draw_patch(canvas, area, pivot, Color.WHITE)


static func with_hair_cut(area: PackedVector2Array, pose: StringName) -> Array[PackedVector2Array]:
	var pivot: Vector2 = ACTOR.FRAMES[pose][1]
	var cut := CAP.head_transform(pose).translated(pivot) * _points(HAIR_CUT)
	return Geometry2D.clip_polygons(area, cut)


static func draw_hat(canvas: CanvasItem, style: int, pose: StringName, body: Transform2D, centered := true) -> void:
	canvas.draw_set_transform_matrix(body * CAP.head_transform(pose))
	if style == Style.CLOTH_CAP:
		CAP.draw_fabric(canvas)
	else:
		var destination := ART_BOX
		if centered:
			destination.position += FIT_OFFSETS[style]
		canvas.draw_texture_rect(_texture(style), destination, false)
	canvas.draw_set_transform(Vector2.ZERO)


static func _texture(style: int) -> ImageTexture:
	if not _headwear.has(style):
		var artwork := Image.create_empty(roundi(ART_BOX.size.x / PIXEL), roundi(ART_BOX.size.y / PIXEL),
			false, Image.FORMAT_RGBA8)
		var layers: Array = {Style.HEAD_WRAP: WRAP, Style.PALM_HAT: LEAF, Style.GUARD_HELMET: HELMET}[style]
		for layer in layers:
			var polygon := _points(layer[1])
			var color := Color(layer[0])
			for y in range(artwork.get_height()):
				for x in range(artwork.get_width()):
					var sample := ART_BOX.position + Vector2(x + 0.5, y + 0.5) * PIXEL
					if Geometry2D.is_point_in_polygon(sample, polygon):
						artwork.set_pixel(x, y, color)
		_headwear[style] = ImageTexture.create_from_image(artwork)
	return _headwear[style]


static func _points(coords: Array) -> PackedVector2Array:
	var polygon := PackedVector2Array()
	for index in range(0, coords.size(), 2):
		polygon.append(Vector2(coords[index], coords[index + 1]))
	return polygon
