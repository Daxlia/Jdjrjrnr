class_name Puzzle
extends Control
## Base di tutti i giochi. Ogni gioco implementa build(), _draw() e press()/drag()/release().
signal won
signal mistake
signal lost
signal changed
var level := 1
var rng := RandomNumberGenerator.new()
var done := false
var started := false # niente disegno prima che il livello esista
var status := ""
const PAL := [Color("f2455b"), Color("3aa7f0"), Color("ffd23f"), Color("8bd646"), Color("b06cff"),
	Color("ff8a3d"), Color("ff86b0"), Color("2fbf9f"), Color("a96a3c"), Color("c9d1e6")]

func start(lv: int, seed_value: int) -> void:
	level = maxi(1, lv)
	rng.seed = seed_value
	mouse_filter = Control.MOUSE_FILTER_STOP
	build()
	started = true
	queue_redraw()

func build() -> void:
	pass

func help() -> String:
	return ""

## Bottoni extra sotto la griglia: [[testo, Callable], ...]
func actions() -> Array:
	return []

func press(_p: Vector2) -> void:
	pass

func drag(_p: Vector2) -> void:
	pass

func release(_p: Vector2) -> void:
	pass

func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			press(e.position)
		else:
			release(e.position)
		queue_redraw()
	elif e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		drag(e.position)
		queue_redraw()

func win() -> void:
	if not done:
		done = true
		queue_redraw()
		won.emit()

func fail() -> void:
	if not done:
		done = true
		queue_redraw()
		lost.emit()

func note(text: String) -> void:
	status = text
	changed.emit()

func shuffle(a: Array) -> Array:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t
	return a

## Quadrato centrato per una griglia w x h.
func board(w: int, h: int) -> Dictionary:
	var c: float = floor(minf((size.x - 12) / w, (size.y - 12) / h))
	var o := Vector2((size.x - c * w) / 2, (size.y - c * h) / 2).floor()
	return {"c": c, "o": o, "w": w, "h": h}

func cell_at(b: Dictionary, p: Vector2) -> Vector2i:
	var q: Vector2 = ((p - b.o) / b.c).floor()
	if q.x < 0 or q.y < 0 or q.x >= b.w or q.y >= b.h:
		return Vector2i(-1, -1)
	return Vector2i(q)

func rect_of(b: Dictionary, x: int, y: int, gap := 2.0) -> Rect2:
	return Rect2(b.o + Vector2(x, y) * b.c, Vector2(b.c, b.c)).grow(-gap)

## Tassello pixel con luce in alto e ombra in basso.
func tile(r: Rect2, col: Color) -> void:
	draw_rect(r.grow(2), UI.INK)
	draw_rect(r, col)
	var k := maxf(2.0, floor(r.size.y * 0.12))
	draw_rect(Rect2(r.position, Vector2(r.size.x, k)), col.lightened(0.35))
	draw_rect(Rect2(r.position + Vector2(0, r.size.y - k), Vector2(r.size.x, k)), col.darkened(0.3))

func text(r: Rect2, s: String, fs: int, col := UI.INK) -> void:
	var asc := UI.font.get_ascent(fs)
	var desc := UI.font.get_descent(fs)
	draw_string(UI.font, Vector2(r.position.x, r.position.y + (r.size.y + asc - desc) / 2), s, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, col)

func ball(center: Vector2, radius: float, col: Color) -> void:
	draw_circle(center, radius + 2, UI.INK)
	draw_circle(center, radius, col.darkened(0.2))
	draw_circle(center - Vector2(radius, radius) * 0.1, radius * 0.82, col)
	draw_rect(Rect2(center - Vector2(radius, radius) * 0.5, Vector2(radius, radius) * 0.28), col.lightened(0.6))
