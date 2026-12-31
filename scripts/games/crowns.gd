extends Puzzle
## Una corona per riga, colonna e colore, senza toccarsi. Soluzione unica.
var n := 5
var region: Array = []
var marks: Array = []
var sol: Array = []
var mistakes := 0

func help() -> String:
	return "One crown per row, column and colour. No touching."

func build() -> void:
	n = clampi(5 + level / 6, 5, 8)
	for attempt in 300:
		sol = random_solution()
		grow()
		if refine():
			break
	marks.resize(n * n)
	marks.fill(0)

func random_solution() -> Array:
	while true:
		var cols := shuffle(range(n))
		var ok := true
		for y in range(1, n):
			if absi(cols[y] - cols[y - 1]) < 2:
				ok = false
		if ok:
			return cols
	return []

func grow() -> void:
	region = []
	region.resize(n * n)
	region.fill(-1)
	for y in n:
		region[y * n + sol[y]] = y
	var left := n * n - n
	while left > 0:
		var i := rng.randi_range(0, n * n - 1)
		if region[i] >= 0:
			continue
		var near := neighbours(i).filter(func(j): return region[j] >= 0)
		if not near.is_empty():
			region[i] = region[near[rng.randi_range(0, near.size() - 1)]]
			left -= 1

func neighbours(i: int) -> Array:
	var out := []
	if i % n > 0:
		out.append(i - 1)
	if i % n < n - 1:
		out.append(i + 1)
	if i >= n:
		out.append(i - n)
	if i < n * (n - 1):
		out.append(i + n)
	return out

func solutions(y: int, cols: int, regs: int, prev: int, cur: Array, out: Array) -> void:
	if out.size() >= 2:
		return
	if y == n:
		out.append(cur.duplicate())
		return
	for x in n:
		var r: int = region[y * n + x]
		if cols & (1 << x) or regs & (1 << r) or (prev >= 0 and absi(prev - x) < 2):
			continue
		cur.append(x)
		solutions(y + 1, cols | (1 << x), regs | (1 << r), x, cur, out)
		cur.pop_back()

func connected(r: int) -> bool:
	var all := range(n * n).filter(func(i): return region[i] == r)
	var seen := {all[0]: true}
	var st := [all[0]]
	while not st.is_empty():
		for j in neighbours(st.pop_back()):
			if region[j] == r and not seen.has(j):
				seen[j] = true
				st.append(j)
	return seen.size() == all.size()

## Sposta celle tra le regioni finche resta una sola soluzione.
func refine() -> bool:
	for step in 80:
		var out: Array = []
		solutions(0, 0, 0, -1, [], out)
		if out.size() == 1:
			return true
		var other: Array = out[0] if out[0] != sol else out[1]
		var diff := range(n).filter(func(y): return other[y] != sol[y])
		shuffle(diff)
		var moved := false
		for y in diff:
			var i: int = y * n + other[y]
			var old: int = region[i]
			for j in shuffle(neighbours(i)):
				if region[j] != old:
					region[i] = region[j]
					if connected(old):
						moved = true
						break
					region[i] = old
			if moved:
				break
		if not moved:
			return false
	return false

func press(p: Vector2) -> void:
	var c := cell_at(board(n, n), p)
	if c.x < 0:
		return
	var i := c.y * n + c.x
	if marks[i] == 2:
		return
	if marks[i] == 0:
		marks[i] = 1
		anim("c%d" % i, 0.18)
		Snd.play("move", 1.3)
	elif sol[c.y] == c.x:
		marks[i] = 2
		anim("c%d" % i, 0.4)
		cheer(rect_of(board(n, n), c.x, c.y).get_center(), UI.YELLOW, 1.2)
		if marks.count(2) == n:
			win()
	else:
		marks[i] = 0
		oops(rect_of(board(n, n), c.x, c.y).get_center())

func _draw() -> void:
	if not started:
		return
	var b := board(n, n)
	draw_rect(Rect2(b.o, Vector2.ONE * b.c * n).grow(5), UI.INK)
	for i in n * n:
		var r := rect_of(b, i % n, i / n)
		tile(r, PAL[[2, 1, 6, 3, 4, 5, 7, 9][region[i]]])
		if marks[i] == 1:
			text(r, "x", maxi(1, int(b.c * 0.7 * bounce("c%d" % i))))
		elif marks[i] == 2:
			draw_texture_rect(UI.tex("g_crowns"), grown(r.grow(-3), bounce("c%d" % i)), false)
