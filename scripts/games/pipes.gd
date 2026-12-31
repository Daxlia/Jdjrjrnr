extends Puzzle
## Ruota i tubi finche l'acqua arriva ovunque. Bit: 1 su, 2 destra, 4 giu, 8 sinistra.
const D := [Vector2i(0,-1), Vector2i(1,0), Vector2i(0,1), Vector2i(-1,0)]
var n := 4
var cells := {}
var wet := {}

func help() -> String:
	return "Tap to rotate. Carry the water to every pipe."

func rot(m: int) -> int:
	return ((m << 1) | (m >> 3)) & 15

func build() -> void:
	n = clampi(4 + level / 5, 4, 7)
	for y in n:
		for x in n:
			cells[Vector2i(x, y)] = 0
	var seen := {Vector2i.ZERO: true}
	var edge: Array = [Vector2i.ZERO]
	while not edge.is_empty():
		var i := rng.randi_range(0, edge.size() - 1) if rng.randf() < 0.4 else edge.size() - 1
		var c: Vector2i = edge[i]
		var opts := range(4).filter(func(d): return cells.has(c + D[d]) and not seen.has(c + D[d]))
		if opts.is_empty():
			edge.remove_at(i)
			continue
		var d: int = opts[rng.randi_range(0, opts.size() - 1)]
		var to: Vector2i = c + D[d]
		cells[c] |= 1 << d
		cells[to] |= 1 << ((d + 2) % 4)
		seen[to] = true
		edge.append(to)
	var goal := cells.duplicate()
	for t in 10:
		cells = goal.duplicate()
		for c in cells:
			for k in rng.randi_range(0, 3):
				cells[c] = rot(cells[c])
		flow()
		if wet.size() < n * n:
			break
	var need := 0
	for c in cells:
		var m: int = cells[c]
		while m != goal[c]:
			m = rot(m)
			need += 1
	budget = need + maxi(6, n * n / 3)

func flow() -> void:
	wet = {Vector2i.ZERO: true}
	var st: Array = [Vector2i.ZERO]
	while not st.is_empty():
		var c: Vector2i = st.pop_back()
		for d in 4:
			var to: Vector2i = c + D[d]
			if cells[c] & (1 << d) and cells.has(to) and cells[to] & (1 << ((d + 2) % 4)) and not wet.has(to):
				wet[to] = true
				st.append(to)

func press(p: Vector2) -> void:
	var c := cell_at(board(n, n), p)
	if c.x < 0:
		return
	var before := wet.size()
	cells[c] = rot(cells[c])
	anim("r%d_%d" % [c.x, c.y], 0.18)
	Snd.play("move")
	flow()
	if wet.size() > before:
		cheer(rect_of(board(n, n), c.x, c.y).get_center(), Color("3ad0ff"), 0.9 + wet.size() * 0.03)
	if wet.size() == n * n:
		win()
	else:
		spend()

func _draw() -> void:
	if not started:
		return
	var b := board(n, n)
	draw_rect(Rect2(b.o, Vector2.ONE * b.c * n).grow(5), UI.INK)
	for c in cells:
		var r := rect_of(b, c.x, c.y)
		tile(r, Color("3b4a7a"))
		var m := r.get_center()
		var col := Color("3ad0ff") if wet.has(c) else Color("b8c4d8")
		var spin := (1.0 - prog("r%d_%d" % [c.x, c.y])) * -PI / 2
		draw_set_transform(m, spin)
		m = Vector2.ZERO
		for pass_i in 2:
			var w: float = b.c * (0.36 if pass_i == 0 else 0.24)
			var colr := UI.INK if pass_i == 0 else col
			for d in 4:
				if cells[c] & (1 << d):
					draw_line(m, m + Vector2(D[d]) * (b.c / 2 - 2), colr, w)
			draw_circle(m, w * (0.75 if cells[c] in [1, 2, 4, 8] else 0.5), colr)
		draw_set_transform(Vector2.ZERO)
	ball(rect_of(b, 0, 0).get_center(), b.c * 0.14, UI.GREEN)
