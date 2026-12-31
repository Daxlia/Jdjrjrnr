class_name Fx
extends Control
## Particelle, scritte volanti e lampi sopra a tutto.
static var node: Fx
var bits: Array = []
var texts: Array = []
var flash_col := Color(0, 0, 0, 0)

func _ready() -> void:
	node = self
	z_index = 100
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

static func burst(at: Vector2, col: Color, n := 14, power := 220.0) -> void:
	if not is_instance_valid(node):
		return
	for i in n:
		var v := Vector2.from_angle(randf() * TAU) * randf_range(0.3, 1.0) * power
		node.bits.append({"p": at, "v": v - Vector2(0, power * 0.4), "c": col.lightened(randf() * 0.4), "s": float(randi_range(2, 4) * 2), "t": randf_range(0.5, 0.9), "tex": null})

static func icons(at: Vector2, tex: Texture2D, n := 4, size := 22.0) -> void:
	if not is_instance_valid(node):
		return
	for i in n:
		node.bits.append({"p": at + Vector2(randf_range(-40, 40), randf_range(-20, 20)), "v": Vector2(randf_range(-40, 40), randf_range(-260, -140)), "c": Color.WHITE, "s": size, "t": randf_range(0.8, 1.2), "tex": tex})

static func confetti() -> void:
	if not is_instance_valid(node):
		return
	var cols := [UI.YELLOW, UI.GREEN, UI.BLUE, UI.RED, Color("b06cff")]
	for i in 110:
		node.bits.append({"p": Vector2(randf() * node.get_viewport_rect().size.x, randf_range(-250, -10)), "v": Vector2(randf_range(-40, 40), randf_range(60, 220)), "c": cols[i % 5], "s": float(randi_range(3, 6) * 2), "t": randf_range(2.0, 3.0), "tex": null})

static func word(at: Vector2, s: String, col: Color, size := 30) -> void:
	if is_instance_valid(node):
		node.texts.append({"p": at, "s": s, "c": col, "z": size, "t": 1.0})

static func flash(col: Color) -> void:
	if is_instance_valid(node):
		node.flash_col = col

func _process(dt: float) -> void:
	if bits.is_empty() and texts.is_empty() and flash_col.a <= 0:
		return
	for b in bits:
		b.v.y += 420.0 * dt
		b.p += b.v * dt
		b.t -= dt
	for t in texts:
		t.p.y -= 45.0 * dt
		t.t -= dt
	bits = bits.filter(func(b): return b.t > 0)
	texts = texts.filter(func(t): return t.t > 0)
	flash_col.a = maxf(0.0, flash_col.a - dt * 1.6)
	queue_redraw()

func _draw() -> void:
	if flash_col.a > 0:
		draw_rect(get_viewport_rect(), flash_col)
	for b in bits:
		var a := clampf(b.t * 3.0, 0, 1)
		if b.tex:
			draw_texture_rect(b.tex, Rect2(b.p - Vector2.ONE * b.s / 2, Vector2.ONE * b.s), false, Color(1, 1, 1, a))
		else:
			draw_rect(Rect2(b.p, Vector2.ONE * b.s), Color(b.c, a))
	for t in texts:
		var a := clampf(t.t * 2.0, 0, 1)
		var at: Vector2 = t.p - Vector2(150, 0)
		draw_string_outline(UI.font, at, t.s, HORIZONTAL_ALIGNMENT_CENTER, 300, t.z, 8, Color(UI.INK, a))
		draw_string(UI.font, at, t.s, HORIZONTAL_ALIGNMENT_CENTER, 300, t.z, Color(t.c, a))
