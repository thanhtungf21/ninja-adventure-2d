extends RefCounted
## Bộ vẽ nền đất, vách, trần và thang cho các phòng Rừng Bờ Suối (đã duyệt, docs/reviews/terrain-kit).
## Nguyên tắc: không kéo giãn texture. Mọi vùng ảnh vẽ ở một tỉ lệ cố định rồi lặp (tile),
## mép lộ ra dùng đầu khối bo tròn, thang vẽ theo lưới pixel cố định.

const PROPS := preload("res://art/forest_props.png")
const REFERENCE := preload("res://art/forest_reference.png")

## Tỉ lệ cố định của khối gờ (forest_props.png) và đá (forest_reference.png) để cỡ pixel
## gần với Ninja và phông tre (~4 px màn hình mỗi pixel vẽ).
const LEDGE_SCALE := 1.0
const STONE_SCALE := 0.85

## Khối gờ rêu trong forest_props.png, có alpha thật.
const LEDGE_TOP := 366.0      # ngọn cỏ cao nhất
const LEDGE_SURFACE := 383.0  # mặt rêu = mặt va chạm
const LEDGE_BOTTOM := 578.0
const SRC_START := 20.0   # cột nguồn trái nhất (đầu trái)
const LEFT_EDGE := 40.0   # cột nguồn nơi mép đá trái bắt đầu, khớp mép va chạm
const SRC_END := 607.0
const RIGHT_EDGE := 598.0
## Đoạn giữa lặp lại; hai cột đầu/cuối được chọn vì khớp màu nhau nhất (đo bằng script).
const LOOP := Vector2(165, 513)
## Gờ mỏng: lấy dải trên và dải chân bo tròn của cùng khối.
const THIN_UPPER := Vector2(366, 432)
const THIN_LOWER := Vector2(552, 578)

## Đá xếp sạch trong ảnh duyệt, lặp làm thân vách và phần đất sâu.
const STONE := Rect2(640, 1146, 360, 56)
const DEEP := Color("#141c22")
const MOSS := Color("#9eae66")

## Thang gỗ và thang dây vẽ trên lưới 4 px.
const PIXEL := 4.0
const WOOD_DARK := Color("#2b1d16")
const WOOD := Color("#7a4e2f")
const WOOD_LIGHT := Color("#a8743f")
const ROPE := Color("#d2b073")
const ROPE_DARK := Color("#7d6138")


static func _hash(value: float) -> int:
	return absi(int(floorf(value)) * 73856093 ^ 19349663) % 997


## Vẽ một hàng của khối gờ: dải nguồn [src_y0, src_y1] tại `dest_y`.
## Cột nguồn chạy liền mạch: đầu trái → vòng lặp giữa → đầu phải, nên chỉ có mối nối ở điểm
## lặp (đã chọn cột khớp màu nhất) và một mối khi cắt bớt trước đầu phải. Không giãn texture.
static func _ledge_band(canvas: CanvasItem, x0: float, x1: float, src_y0: float, src_y1: float,
		dest_y: float, left_cap: bool, right_cap: bool, tint := Color.WHITE) -> void:
	var k := LEDGE_SCALE
	var src_h := src_y1 - src_y0
	var dest_h := src_h * k
	var left := x0 - ((LEFT_EDGE - SRC_START) * k if left_cap else 0.0)
	var right := x1 + ((SRC_END - RIGHT_EDGE) * k if right_cap else 0.0)
	var span := right - left
	var right_w := 0.0
	if right_cap:
		right_w = (SRC_END - LOOP.y) * k
		if left_cap and span < (SRC_END - SRC_START) * k:
			right_w = span * 0.5
		right_w = minf(right_w, span)
		var src_w := right_w / k
		canvas.draw_texture_rect_region(PROPS, Rect2(roundf(right - right_w), dest_y, ceilf(right_w), dest_h),
			Rect2(SRC_END - src_w, src_y0, src_w, src_h), tint)
	var finish := right - right_w
	var x := left
	var src := SRC_START if left_cap else LOOP.x + fposmod(x0 / k, LOOP.y - LOOP.x)
	while x < finish - 0.5:
		var limit := LOOP.x if src < LOOP.x else LOOP.y
		var w := minf((limit - src) * k, finish - x)
		canvas.draw_texture_rect_region(PROPS, Rect2(roundf(x), dest_y, ceilf(w), dest_h),
			Rect2(src, src_y0, w / k, src_h), tint)
		x += w
		src += w / k
		if src >= LOOP.y - 0.01:
			src = LOOP.x


## Lặp đá nguồn phủ kín `area` ở tỉ lệ cố định; hàng so le nửa viên như đá xếp.
static func stone_fill(canvas: CanvasItem, area: Rect2, tint := Color.WHITE) -> void:
	var k := STONE_SCALE
	var tile := STONE.size * k
	var row := 0
	var y := area.position.y
	while y < area.end.y - 0.5:
		var h := minf(tile.y, area.end.y - y)
		var x := area.position.x - (tile.x * 0.5 if row % 2 == 1 else 0.0)
		while x < area.end.x - 0.5:
			var left := maxf(x, area.position.x)
			var right := minf(x + tile.x, area.end.x)
			var src_x := STONE.position.x + (left - x) / k
			canvas.draw_texture_rect_region(REFERENCE, Rect2(roundf(left), roundf(y), ceilf(right - left), ceilf(h)),
				Rect2(src_x, STONE.position.y, (right - left) / k, h / k), tint)
			x += tile.x
		y += tile.y
		row += 1


## Tối dần theo chiều sâu để phần đất dưới không tranh với lớp chơi.
static func depth_shade(canvas: CanvasItem, area: Rect2, from_y: float) -> void:
	var steps := 6
	var span := 120.0
	for index in range(steps):
		var y := from_y + index * span / steps
		if y >= area.end.y:
			break
		var h := (area.end.y - y) if index == steps - 1 else minf(span / steps, area.end.y - y)
		canvas.draw_rect(Rect2(area.position.x, y, area.size.x, h), Color(DEEP, 0.12 + index * 0.13))


## Khối đất dày: gờ rêu đủ chiều cao, phần sâu hơn lặp đá và tối dần.
static func ground(canvas: CanvasItem, slab: Rect2, left_cap: bool, right_cap: bool) -> void:
	var k := LEDGE_SCALE
	var ledge_y := slab.position.y - (LEDGE_SURFACE - LEDGE_TOP) * k
	var ledge_end := ledge_y + (LEDGE_BOTTOM - LEDGE_TOP) * k
	if slab.end.y > ledge_end - 40.0:
		var inset_l := 6.0 if left_cap else 0.0
		var inset_r := 6.0 if right_cap else 0.0
		var deep := Rect2(slab.position.x + inset_l, ledge_end - 40.0, slab.size.x - inset_l - inset_r, slab.end.y - ledge_end + 40.0)
		stone_fill(canvas, deep, Color(0.72, 0.76, 0.8))
		depth_shade(canvas, deep, deep.position.y)
	_ledge_band(canvas, slab.position.x, slab.end.x, LEDGE_TOP, minf(LEDGE_BOTTOM,
		LEDGE_TOP + (slab.end.y - ledge_y) / k), ledge_y, left_cap, right_cap)


## Gờ mỏng lơ lửng: dải rêu trên + chân đá bo tròn ngay dưới, không ép dẹt texture.
static func thin(canvas: CanvasItem, slab: Rect2, left_cap: bool, right_cap: bool) -> void:
	var k := LEDGE_SCALE
	var upper_y := slab.position.y - (LEDGE_SURFACE - THIN_UPPER.x) * k
	var lower_y := upper_y + (THIN_UPPER.y - THIN_UPPER.x) * k
	_ledge_band(canvas, slab.position.x, slab.end.x, THIN_LOWER.x, THIN_LOWER.y,
		lower_y - 2, left_cap, right_cap, Color(0.82, 0.86, 0.9))
	_ledge_band(canvas, slab.position.x, slab.end.x, THIN_UPPER.x, THIN_UPPER.y,
		upper_y, left_cap, right_cap)


## Vách cao: đá xếp lặp dọc, viền tối hai mép, rêu chỉ ở mặt trên khi lộ ra.
static func wall(canvas: CanvasItem, slab: Rect2, top_open: bool) -> void:
	stone_fill(canvas, slab, Color(0.78, 0.83, 0.86))
	for index in range(4):
		var w := 3.0
		canvas.draw_rect(Rect2(slab.position.x + index * w, slab.position.y, w, slab.size.y), Color(DEEP, 0.45 - index * 0.1))
		canvas.draw_rect(Rect2(slab.end.x - (index + 1) * w, slab.position.y, w, slab.size.y), Color(DEEP, 0.45 - index * 0.1))
	# Rêu bám thưa dọc mép, theo vị trí để ổn định giữa các khung hình.
	var y := slab.position.y + 18.0
	while y < slab.end.y:
		var h := _hash(y + slab.position.x)
		if h % 3 == 0:
			var drip := 8.0 + (h % 5) * 4.0
			canvas.draw_rect(Rect2(slab.position.x, roundf(y), 4, drip), Color(MOSS, 0.8))
			canvas.draw_rect(Rect2(slab.end.x - 4, roundf(y + 20), 4, drip * 0.7), Color(MOSS, 0.7))
		y += 26.0
	if top_open:
		_ledge_band(canvas, slab.position.x, slab.end.x, LEDGE_TOP, LEDGE_TOP + 46,
			slab.position.y - (LEDGE_SURFACE - LEDGE_TOP) * LEDGE_SCALE, true, true)


## Trần đá: đá xếp tối, mép dưới là chân đá bo tròn và rêu rủ xuống thay cho mặt rêu.
static func ceiling(canvas: CanvasItem, slab: Rect2, left_cap: bool, right_cap: bool) -> void:
	var lower_h := (THIN_LOWER.y - THIN_LOWER.x) * LEDGE_SCALE
	var body := Rect2(slab.position, Vector2(slab.size.x, slab.size.y - lower_h * 0.5))
	stone_fill(canvas, body, Color(0.6, 0.65, 0.7))
	_ledge_band(canvas, slab.position.x, slab.end.x, THIN_LOWER.x, THIN_LOWER.y,
		slab.end.y - lower_h + 6.0, left_cap, right_cap, Color(0.78, 0.82, 0.86))
	var x := slab.position.x + 10.0
	while x < slab.end.x - 8.0:
		var h := _hash(x * 1.7)
		if h % 3 != 0:
			var drip := 8.0 + (h % 6) * 4.0
			canvas.draw_rect(Rect2(roundf(x), slab.end.y - 2.0, 4, drip), Color(MOSS, 0.85))
			canvas.draw_rect(Rect2(roundf(x) + 4, slab.end.y - 2.0, 4, drip * 0.5), Color(MOSS.darkened(0.25), 0.85))
		x += 16.0 + (h % 4) * 6.0


static func _px(canvas: CanvasItem, x: float, y: float, w: float, h: float, color: Color) -> void:
	canvas.draw_rect(Rect2(x * PIXEL, y * PIXEL, w * PIXEL, h * PIXEL), color)


## Thang gỗ: hai thanh dọc và bậc cách đều 6 ô, buộc dây ở mối, chiều cao bất kỳ không giãn bậc.
## `foot` là điểm chân thang, vẽ lên trên `height` px.
static func ladder(canvas: CanvasItem, foot: Vector2, height: float) -> void:
	var rows := int(ceilf(height / PIXEL))
	canvas.draw_set_transform(Vector2(roundf(foot.x - 4 * PIXEL), roundf(foot.y - rows * PIXEL)))
	for side in [0.0, 6.0]:
		_px(canvas, side, -1, 2, rows + 1, WOOD_DARK)
		_px(canvas, side + 0.5, -0.5, 1, rows, WOOD)
		_px(canvas, side + 0.5, -0.5, 0.5, rows, WOOD_LIGHT)
	var rung := 2.0
	while rung < rows - 1:
		_px(canvas, 1.5, rung, 5, 1.5, WOOD_DARK)
		_px(canvas, 2, rung + 0.25, 4, 0.75, WOOD_LIGHT)
		for side in [0.0, 6.0]:
			_px(canvas, side, rung - 0.25, 2, 0.5, ROPE)
			_px(canvas, side, rung + 1.25, 2, 0.5, ROPE_DARK)
		rung += 6.0
	canvas.draw_set_transform(Vector2.ZERO)


## Thang dây thả xuống: hai sợi thừng xoắn và thanh gỗ nhỏ, khác hẳn thang gỗ để đọc được là lối tắt.
static func rope_ladder(canvas: CanvasItem, foot: Vector2, height: float, sway := 0.0) -> void:
	var rows := int(ceilf(height / PIXEL))
	canvas.draw_set_transform(Vector2(roundf(foot.x - 4 * PIXEL), roundf(foot.y - rows * PIXEL)))
	for row in range(rows):
		var bend := roundf(sin(row / float(rows) * PI) * sway)
		var twist := ROPE if row % 2 == 0 else ROPE_DARK
		for side in [0.5, 6.5]:
			_px(canvas, side + bend, row, 1, 1, twist)
	var rung := 3.0
	while rung < rows - 1:
		var bend := roundf(sin(rung / float(rows) * PI) * sway)
		_px(canvas, 0.5 + bend, rung, 7, 1, WOOD_DARK)
		_px(canvas, 1.5 + bend, rung, 5, 0.5, WOOD_LIGHT)
		rung += 7.0
	# Móc treo trên cùng.
	_px(canvas, -0.5, -1, 3, 1.5, Color("#4a4f55"))
	_px(canvas, 5.5, -1, 3, 1.5, Color("#4a4f55"))
	canvas.draw_set_transform(Vector2.ZERO)
