extends Puzzle
var cells: Array = []
var goal := 128
var from := Vector2.ZERO
var slides: Array = []
var popped := {}

func help() -> String:
	return "Swipe to merge equal tiles."

func build() -> void:
	goal = 128 << clampi((level - 1) / 3, 0, 4)
	cells.resize(16)
	cells.fill(0)
	spawn()
	spawn()
	budget = int(goal * 0.75)
	note("Reach %d" % goal)

func spawn() -> void:
	var free := range(16).filter(func(i): return cells[i] == 0)
	if not free.is_empty():
		var at: int = free[rng.randi_range(0, free.size() - 1)]
		cells[at] = 4 if rng.randf() < 0.1 else 2
		popped[at] = true

## dir: 0 sinistra, 1 destra, 2 su, 3 giu
func slide(g: Array, dir: int) -> Array:
	var out := g.duplicate()
	for k in 4:
		var idx := range(4).map(func(j): return k * 4 + j if dir < 2 else j * 4 + k)
		if dir % 2 == 1:
			idx.reverse()
		var line: Array = idx.map(func(i): return g[i]).filter(func(v): return v > 0)
		var res := []
		while not line.is_empty():
			var v = line.pop_front()
			if not line.is_empty() and line[0] == v:
				v *= 2
				line.pop_front()
			res.append(v)
		for j in 4:
			out[idx[j]] = res[j] if j < res.size() else 0
	return out

func move(dir: int) -> void:
	var u := slide(cells, dir)
	if u == cells:
		return
	popped = {}
	slides = []
	for k in 4:
		var idx := range(4).map(func(j): return k * 4 + j if dir < 2 else j * 4 + k)
		if dir % 2 == 1:
			idx.reverse()
		var to := -1
		var last := 0
		for i in idx:
			var v: int = cells[i]
			if v == 0:
				continue
			if v == last:
				last = 0
				popped[idx[to]] = true
				cheer(rect_of(board(4, 4), idx[to] % 4, idx[to] / 4).get_center(), UI.YELLOW, 0.8 + log(v) * 0.12)
			else:
				to += 1
				last = v
			slides.append([i, idx[to], v])
	cells = u
	Snd.play("move")
	anim("s", 0.12)
	anim("pop", 0.22, 0.12)
	if cells.max() >= goal:
		win()
		return
	spawn()
	if range(4).all(func(d): return slide(cells, d) == cells):
		reason = "Board full"
		fail()
	else:
		spend()

func press(p: Vector2) -> void:
	from = p

func release(p: Vector2) -> void:
	var v := p - from
	if v.length() < 24:
		return
	if absf(v.x) > absf(v.y):
		move(1 if v.x > 0 else 0)
	else:
		move(3 if v.y > 0 else 2)

func _draw() -> void:
	if not started:
		return
	var b := board(4, 4)
	draw_style_box(UI.box(UI.WOOD, 12, false), Rect2(b.o, Vector2.ONE * b.c * 4).grow(6))
	var t := prog("s")
	for i in 16:
		draw_rect(rect_of(b, i % 4, i / 4, 4), Color("5e3620"))
	if t < 1.0:
		for s in slides:
			var a := rect_of(b, s[0] % 4, s[0] / 4, 4)
			a.position = a.position.lerp(rect_of(b, s[1] % 4, s[1] / 4, 4).position, t)
			number(a, s[2], b.c)
		return
	for i in 16:
		if cells[i]:
			var r := rect_of(b, i % 4, i / 4, 4)
			number(grown(r, bounce("pop")) if popped.has(i) else r, cells[i], b.c)

func number(r: Rect2, v: int, c: float) -> void:
	if r.size.x < 4:
		return
	var step := int(round(log(v) / log(2)))
	tile(r, UI.PAPER.lerp(PAL[[2, 5, 0, 4, 1, 7, 3][step % 7]], clampf(step / 4.0, 0, 1)))
	text(r, str(v), int(c * (0.5 if v < 1000 else 0.38)))
