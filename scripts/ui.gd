class_name UI
extends RefCounted
## Pezzi di interfaccia in stile pixel.
const INK := Color("2e1c34")
const PAPER := Color("fff1d6")
const WOOD := Color("8a5530")
const NIGHT := Color("2b2150")
const YELLOW := Color("ffd23f")
const GREEN := Color("8bd646")
const BLUE := Color("2e9bf0")
const RED := Color("f2455b")
static var font: Font = preload("res://fonts/jersey.woff2")

static var cache := {}

## Le texture vanno tenute in memoria: se si liberano, i disegni restano bianchi.
static func tex(n: String) -> Texture2D:
	if not cache.has(n):
		cache[n] = load("res://art/%s.png" % n)
	return cache[n]

static func box(bg: Color, radius := 14, shadow := true) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = INK
	s.set_border_width_all(3)
	s.set_corner_radius_all(radius)
	s.anti_aliasing = false
	s.set_content_margin_all(8)
	if shadow:
		s.shadow_color = INK
		s.shadow_size = 1
		s.shadow_offset = Vector2(0, 4)
	return s

static func label(text: String, size := 20, color := INK, center := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if center:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func icon(n: String, size: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex(n)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(size, size)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

static func button(text: String, bg: Color, cb: Callable, size := 24, height := 52) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(48, height)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", size)
	for c in ["font_color","font_hover_color","font_pressed_color","font_disabled_color"]:
		b.add_theme_color_override(c, INK)
	for st in ["normal","hover","disabled"]:
		b.add_theme_stylebox_override(st, box(bg))
	b.add_theme_stylebox_override("pressed", box(bg.darkened(0.12), 14, false))
	juice(b)
	b.pressed.connect(cb)
	return b

## Il bottone si schiaccia e rimbalza, con un click.
static func juice(b: Button) -> void:
	b.button_down.connect(func():
		b.pivot_offset = b.size / 2
		b.create_tween().tween_property(b, "scale", Vector2(0.93, 0.93), 0.06)
		var snd = b.get_tree().root.get_node_or_null("Snd")
		if snd:
			snd.play("tap"))
	b.button_up.connect(func():
		b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))

static func panel(bg := PAPER) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(bg))
	return p

static func vbox(sep := 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

static func hbox(sep := 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

static func grid(cols: int, sep := 8) -> GridContainer:
	var g := GridContainer.new()
	g.columns = cols
	g.add_theme_constant_override("h_separation", sep)
	g.add_theme_constant_override("v_separation", sep)
	return g

static func spacer() -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

## Bottone con un contenuto qualsiasi dentro.
static func card(content: Control, bg: Color, cb: Callable, height := 90) -> Button:
	var b := button("", bg, cb, 20, height)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(content)
	return b
