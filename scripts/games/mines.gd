extends Puzzle
var n := 7
var bombs := {}
var open := {}
var flags := {}
var total := 7
var flag_mode := false

func help() -> String:
	return "Numbers count nearby mines. The first tap is safe."

func build() -> void:
	n = clampi(6 + level / 8, 6, 9)
	total = clampi(int(n * n * (0.12 + mini(level, 30) * 0.002)), 4, n * n - 10)
	note("Mines: %d" % total)

func around(c: Vector2i) -> Array:
	var out := []
	for y in range(-1, 2):
		for x in range(-1, 2):
			var q := c + Vector2i(x, y)
			if (x or y) and q.x >= 0 and q.y >= 0 and q.x < n and q.y < n:
				out.append(q)
	return out

func seed_bombs(safe: Vector2i) -> void:
	var free: Array = []
	for y in n:
		for x in n:
			var c := Vector2i(x, y)
			if absi(c.x - safe.x) > 1 or absi(c.y - safe.y) > 1:
				free.append(c)
	for c in shuffle(free).slice(0, total):
		bombs[c] = true

func count(c: Vector2i) -> int:
	return around(c).filter(func(q): return bombs.has(q)).size()

func reveal(c: Vector2i) -> void:
	var st: Array = [c]
	while not st.is_empty():
		var q: Vector2i = st.pop_back()
		if open.has(q) or flags.has(q):
			continue
		open[q] = true
		anim("o%d_%d" % [q.x, q.y], 0.25, Vector2(q - c).length() * 0.04)
		if count(q) == 0:
			st.append_array(around(q))

func actions() -> Array:
	return [["Dig / Flag", func():
		flag_mode = not flag_mode
		note("Mode: flag" if flag_mode else "Mode: dig")]]

func press(p: Vector2) -> void:
	var c := cell_at(board(n, n), p)
	if c.x < 0 or open.has(c):
		return
	if flag_mode and not bombs.is_empty():
		if flags.has(c):
			flags.erase(c)
		else:
			flags[c] = true
		return
	if flags.has(c):
		return
	if bombs.is_empty():
		seed_bombs(c)
	if bombs.has(c):
		open[c] = true
		oops(rect_of(board(n, n), c.x, c.y).get_center())
		return
	reveal(c)
	cheer(rect_of(board(n, n), c.x, c.y).get_center(), Color("8c78ee"))
	if open.keys().filter(func(q): return not bombs.has(q)).size() == n * n - bombs.size():
		win()

func _draw() -> void:
	if not started:
		return
	var b := board(n, n)
	draw_rect(Rect2(b.o, Vector2.ONE * b.c * n).grow(5), UI.INK)
	for y in n:
		for x in n:
			var c := Vector2i(x, y)
			var r := rect_of(b, x, y)
			if open.has(c) and prog("o%d_%d" % [x, y]) > 0:
				r = grown(r, bounce("o%d_%d" % [x, y]))
				draw_rect(r, UI.PAPER)
				if bombs.has(c):
					draw_texture_rect(UI.tex("g_mines"), r.grow(-2), false)
				elif count(c) > 0:
					text(r, str(count(c)), int(b.c * 0.7), [UI.INK, Color("3a57c9"), Color("2f8f3a"), UI.RED, Color("7a4ddb")][mini(count(c), 4)])
			else:
				tile(r, Color("8c78ee"))
				if flags.has(c):
					text(r, "!", int(b.c * 0.8), UI.YELLOW)
