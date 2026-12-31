extends Puzzle
## Blocchi di legno 8x8: completa righe e colonne.
const N := 8
const SHAPES := [[[0,0]], [[0,0],[1,0]], [[0,0],[0,1]], [[0,0],[1,0],[2,0]], [[0,0],[0,1],[0,2]],
	[[0,0],[1,0],[0,1]], [[0,0],[1,0],[1,1]], [[0,0],[0,1],[1,1]], [[0,0],[1,0],[0,1],[1,1]],
	[[0,0],[1,0],[2,0],[3,0]], [[0,0],[0,1],[0,2],[0,3]], [[0,0],[1,0],[2,0],[1,1]],
	[[0,0],[0,1],[0,2],[1,2]], [[1,0],[0,1],[1,1],[2,1]], [[0,0],[1,0],[2,0],[0,1],[0,2]]]
var cells: Array = []
var offers: Array = []
var sel := -1
var drag_pos := Vector2.ZERO
var score := 0
var goal := 40

func help() -> String:
	return "Drag blocks onto the board. Clear full rows and columns."

func build() -> void:
	goal = 40 + mini(level, 30) * 10
	cells.resize(N * N)
	cells.fill(0)
	refill()
	note("0 / %d" % goal)

func refill() -> void:
	offers = []
	for i in 3:
		offers.append(SHAPES[rng.randi_range(0, SHAPES.size() - 1)])

func bd() -> Dictionary:
	var c: float = floor(minf((size.x - 12) / N, (size.y - 130) / N))
	return {"c": c, "o": Vector2((size.x - c * N) / 2, 6).floor(), "w": N, "h": N}

func offer_pos(i: int) -> Vector2:
	return Vector2(size.x * (i * 2 + 1) / 6.0, size.y - 55)

func fits(shape: Array, at: Vector2i) -> bool:
	for p in shape:
		var x: int = at.x + p[0]
		var y: int = at.y + p[1]
		if x < 0 or y < 0 or x >= N or y >= N or cells[y * N + x] != 0:
			return false
	return true

func any_move() -> bool:
	for s in offers:
		if s == null:
			continue
		for y in N:
			for x in N:
				if fits(s, Vector2i(x, y)):
					return true
	return false

func place(i: int, at: Vector2i) -> void:
	for p in offers[i]:
		cells[(at.y + p[1]) * N + at.x + p[0]] = 1
	score += offers[i].size()
	offers[i] = null
	var clear := {}
	var lines := 0
	for k in N:
		if range(N).all(func(x): return cells[k * N + x] != 0):
			lines += 1
			for x in N:
				clear[k * N + x] = true
		if range(N).all(func(y): return cells[y * N + k] != 0):
			lines += 1
			for y in N:
				clear[y * N + k] = true
	Snd.play("move")
	for c in clear:
		cells[c] = 0
		Fx.burst(global_position + rect_of(bd(), c % N, c / N).get_center(), Color("ffd27a"), 5, 180)
	if lines > 0:
		Snd.play("pop", 1.0 + lines * 0.2)
		Fx.word(global_position + Vector2(size.x / 2, size.y * 0.3), "COMBO x%d" % lines if lines > 1 else "CLEAR!", UI.YELLOW, 40)
	score += lines * 10
	note("%d / %d" % [mini(score, goal), goal])
	if score >= goal:
		win()
		return
	if offers.all(func(s): return s == null):
		refill()
	if not any_move():
		fail()

## La forma trascinata sta sopra il dito, cosi si vede dove cade.
func target() -> Vector2i:
	var b := bd()
	var w := 0
	var h := 0
	for p in offers[sel]:
		w = maxi(w, p[0] + 1)
		h = maxi(h, p[1] + 1)
	var top: Vector2 = drag_pos - Vector2(w * b.c / 2, h * b.c + 40)
	return Vector2i(((top - b.o) / b.c).round())

func press(p: Vector2) -> void:
	for i in 3:
		if offers[i] != null and p.distance_to(offer_pos(i)) < 60:
			sel = i
			drag_pos = p

func drag(p: Vector2) -> void:
	drag_pos = p

func release(p: Vector2) -> void:
	drag_pos = p
	if sel >= 0:
		var at := target()
		var i := sel
		if fits(offers[i], at):
			place(i, at)
	sel = -1

func _draw() -> void:
	if not started:
		return
	var b := bd()
	draw_style_box(UI.box(Color("5e3620"), 8, false), Rect2(b.o, Vector2.ONE * b.c * N).grow(6))
	for y in N:
		for x in N:
			if cells[y * N + x]:
				tile(rect_of(b, x, y), Color("d99a52"))
			else:
				draw_rect(rect_of(b, x, y, 1), Color("7a4a2a"))
	if sel >= 0:
		var at := target()
		if fits(offers[sel], at):
			for p in offers[sel]:
				draw_rect(rect_of(b, at.x + p[0], at.y + p[1]), Color(1, 0.9, 0.6, 0.5))
	for i in 3:
		if offers[i] == null:
			continue
		var c := 20.0 if sel != i else float(b.c)
		var w := 0
		var h := 0
		for p in offers[i]:
			w = maxi(w, p[0] + 1)
			h = maxi(h, p[1] + 1)
		var o := offer_pos(i) - Vector2(w, h) * c / 2
		if sel == i:
			o = drag_pos - Vector2(w * c / 2, h * c + 40)
		for p in offers[i]:
			tile(Rect2(o + Vector2(p[0], p[1]) * c, Vector2(c, c)).grow(-2), Color("e0a45c"))
