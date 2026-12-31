extends Puzzle
## Nonogramma risolvibile per sola logica (riga per riga).
var n := 5
var sol: Array = []
var val: Array = [] # 0 vuota, 1 piena, 2 croce
var rows: Array = []
var cols: Array = []
var cross := false

func help() -> String:
	return "Numbers show the runs of filled cells. Reveal the picture."

func clues(line: Array) -> Array:
	var out := []
	var run := 0
	for v in line:
		if v == 1:
			run += 1
		elif run:
			out.append(run)
			run = 0
	if run:
		out.append(run)
	return out

func build() -> void:
	n = 5 if level < 6 else (8 if level < 20 else 10)
	for attempt in 500:
		sol = []
		sol.resize(n * n)
		# disegni simmetrici
		for y in n:
			for x in (n + 1) / 2:
				var v := 1 if rng.randf() < 0.62 else 0
				sol[y * n + x] = v
				sol[y * n + n - 1 - x] = v
		rows = []
		cols = []
		for k in n:
			rows.append(clues(sol.slice(k * n, k * n + n)))
			cols.append(clues(range(n).map(func(y): return sol[y * n + k])))
		if line_solvable():
			break
	val.resize(n * n)
	val.fill(0)

func patterns(c: Array) -> Array:
	var out := []
	for mask in 1 << n:
		var line := []
		for k in n:
			line.append((mask >> k) & 1)
		if clues(line) == c:
			out.append(line)
	return out

func line_solvable() -> bool:
	var lines := []
	for k in n:
		lines.append([range(n).map(func(x): return k * n + x), patterns(rows[k])])
		lines.append([range(n).map(func(y): return y * n + k), patterns(cols[k])])
	var known := []
	known.resize(n * n)
	known.fill(-1)
	var progress := true
	while progress:
		progress = false
		for l in lines:
			var idx: Array = l[0]
			l[1] = l[1].filter(func(p): return range(n).all(func(k): return known[idx[k]] < 0 or known[idx[k]] == p[k]))
			for k in n:
				if known[idx[k]] < 0 and not l[1].is_empty():
					var v = l[1][0][k]
					if l[1].all(func(p): return p[k] == v):
						known[idx[k]] = v
						progress = true
	return not known.has(-1)

func bd() -> Dictionary:
	var margin := 70.0
	var c: float = floor(minf((size.x - margin - 10) / n, (size.y - margin - 10) / n))
	return {"c": c, "o": Vector2((size.x - c * n + margin) / 2, margin).floor(), "w": n, "h": n}

func actions() -> Array:
	return [["Fill / Cross", toggle]]

func toggle() -> void:
	cross = not cross
	note("Mode: cross" if cross else "Mode: fill")

func press(p: Vector2) -> void:
	var c := cell_at(bd(), p)
	if c.x < 0:
		return
	var i := c.y * n + c.x
	if val[i] != 0:
		if val[i] == 2:
			val[i] = 0
		return
	anim("p%d" % i, 0.25)
	if cross:
		val[i] = 2
		Snd.play("move", 1.3)
	elif sol[i] == 1:
		val[i] = 1
		cheer(rect_of(bd(), c.x, c.y, 1).get_center(), UI.RED, 1.1)
		if range(n * n).all(func(k): return sol[k] != 1 or val[k] == 1):
			win()
	else:
		val[i] = 2
		oops(rect_of(bd(), c.x, c.y, 1).get_center())

func _draw() -> void:
	if not started:
		return
	var b := bd()
	var fs := int(clampf(b.c * 0.6, 14, 22))
	draw_rect(Rect2(b.o, Vector2.ONE * b.c * n).grow(5), UI.INK)
	for i in n * n:
		var r := rect_of(b, i % n, i / n, 1)
		draw_rect(r, UI.PAPER)
		if val[i] == 1:
			tile(grown(r.grow(-2), bounce("p%d" % i)), UI.RED)
		elif val[i] == 2:
			text(r, "x", int(b.c * 0.7), Color("8a7aa0"))
	for k in n:
		var rc: Array = rows[k] if not rows[k].is_empty() else [0]
		var cc: Array = cols[k] if not cols[k].is_empty() else [0]
		text(Rect2(b.o.x - 80, b.o.y + k * b.c, 72, b.c), " ".join(rc.map(func(v): return str(v))), fs, UI.PAPER)
		for j in cc.size():
			text(Rect2(b.o.x + k * b.c, b.o.y - 8 - (cc.size() - j) * fs * 0.85, b.c, fs * 0.85), str(cc[j]), fs, UI.PAPER)
