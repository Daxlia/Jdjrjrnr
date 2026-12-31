extends Puzzle
## Un percorso solo: passa dai numeri in ordine e riempi la griglia.
var n := 5
var marks := {}
var path: Array = []

func help() -> String:
	return "Draw one path through 1, 2, 3... and fill every cell."

func adjacent(a: Vector2i, b: Vector2i) -> bool:
	return absi(a.x - b.x) + absi(a.y - b.y) == 1

## Percorso hamiltoniano casuale con la mossa "backbite".
func random_path() -> Array:
	var p: Array = []
	for y in n:
		for x in n:
			p.append(Vector2i(x if y % 2 == 0 else n - 1 - x, y))
	for step in n * n * 20:
		if rng.randf() < 0.5:
			p.reverse()
		var end: Vector2i = p[0]
		var near := range(2, p.size()).filter(func(i): return adjacent(p[i], end))
		if near.is_empty():
			continue
		var i: int = near[rng.randi_range(0, near.size() - 1)]
		var head := p.slice(0, i)
		head.reverse()
		p = head + p.slice(i)
	return p

func build() -> void:
	n = clampi(5 + level / 8, 5, 7)
	var sol := random_path()
	var count := clampi(n + 3 - level / 6, 4, 10)
	for k in count:
		marks[sol[int(round(k * (sol.size() - 1) / float(count - 1)))]] = k + 1

func valid_step(c: Vector2i) -> bool:
	if path.is_empty():
		return marks.get(c, 0) == 1
	if not adjacent(path.back(), c) or c in path:
		return false
	if marks.has(c):
		var seen := path.filter(func(q): return marks.has(q)).size()
		return marks[c] == seen + 1
	return true

func extend(c: Vector2i) -> void:
	if c.x < 0:
		return
	var at := path.find(c)
	if at >= 0:
		path = path.slice(0, at + 1)
	elif valid_step(c):
		path.append(c)
		if path.size() == n * n and marks.get(c, 0) == marks.size():
			win()

func press(p: Vector2) -> void:
	extend(cell_at(board(n, n), p))

func drag(p: Vector2) -> void:
	extend(cell_at(board(n, n), p))

func actions() -> Array:
	return [["Clear", func():
		if not done:
			path = []
			queue_redraw()]]

func _draw() -> void:
	if not started:
		return
	var b := board(n, n)
	draw_rect(Rect2(b.o, Vector2.ONE * b.c * n).grow(5), UI.INK)
	for y in n:
		for x in n:
			tile(rect_of(b, x, y), Color("2fbf9f") if Vector2i(x, y) in path else Color("fff1d6"))
	for k in range(1, path.size()):
		draw_line(b.o + (Vector2(path[k - 1]) + Vector2(0.5, 0.5)) * b.c, b.o + (Vector2(path[k]) + Vector2(0.5, 0.5)) * b.c, Color("fff0b4"), b.c * 0.3)
	for c in marks:
		var m: Vector2 = b.o + (Vector2(c) + Vector2(0.5, 0.5)) * b.c
		ball(m, b.c * 0.3, UI.YELLOW)
		text(rect_of(b, c.x, c.y), str(marks[c]), int(b.c * 0.55))
