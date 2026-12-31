extends Puzzle
var sol: Array = []
var val: Array = []
var given: Array = []
var sel := -1

func help() -> String:
	return "Every row, column and 3x3 box holds 1 to 9."

func build() -> void:
	var base := []
	for y in 9:
		for x in 9:
			base.append((y * 3 + y / 3 + x) % 9)
	var digits := shuffle([1,2,3,4,5,6,7,8,9])
	var rows := []
	var cols := []
	for band in shuffle([0,1,2]):
		for r in shuffle([0,1,2]):
			rows.append(band * 3 + r)
	for band in shuffle([0,1,2]):
		for c in shuffle([0,1,2]):
			cols.append(band * 3 + c)
	for y in 9:
		for x in 9:
			sol.append(digits[base[rows[y] * 9 + cols[x]]])
	val = sol.duplicate()
	var holes := clampi(34 + level, 34, 52)
	for i in shuffle(range(81)):
		if holes == 0:
			break
		var keep = val[i]
		val[i] = 0
		if count_solutions(val.duplicate(), 2) != 1:
			val[i] = keep
		else:
			holes -= 1
	given = val.map(func(v): return v != 0)

func candidates(g: Array, i: int) -> Array:
	var used := 0
	var x := i % 9
	var y := i / 9
	for k in 9:
		used |= 1 << g[y * 9 + k]
		used |= 1 << g[k * 9 + x]
		used |= 1 << g[(y / 3 * 3 + k / 3) * 9 + x / 3 * 3 + k % 3]
	var out := []
	for v in range(1, 10):
		if not used & (1 << v):
			out.append(v)
	return out

func count_solutions(g: Array, limit: int) -> int:
	var best := -1
	var opts: Array = []
	for i in 81:
		if g[i] == 0:
			var c := candidates(g, i)
			if best < 0 or c.size() < opts.size():
				best = i
				opts = c
				if c.size() <= 1:
					break
	if best < 0:
		return 1
	var total := 0
	for v in opts:
		g[best] = v
		total += count_solutions(g, limit - total)
		g[best] = 0
		if total >= limit:
			break
	return total

func bd() -> Dictionary:
	var c: float = floor(minf((size.x - 8) / 9.0, (size.y - 70) / 9.0))
	return {"c": c, "o": Vector2((size.x - c * 9) / 2, 6).floor(), "w": 9, "h": 9}

func pad(k: int) -> Rect2:
	var w := (size.x - 4) / 9.0
	var b := bd()
	return Rect2(2 + k * w, b.o.y + b.c * 9 + 16, w, 46).grow(-2)

func press(p: Vector2) -> void:
	var c := cell_at(bd(), p)
	if c.x >= 0:
		sel = c.y * 9 + c.x
		Snd.play("tap")
		return
	for k in 9:
		if pad(k).has_point(p) and sel >= 0 and not given[sel] and val[sel] != sol[sel]:
			if sol[sel] == k + 1:
				val[sel] = k + 1
				anim("p%d" % sel, 0.3)
				cheer(rect_of(bd(), sel % 9, sel / 9).get_center(), UI.YELLOW, 1.0 + k * 0.05)
				if val == sol:
					win()
			else:
				oops(rect_of(bd(), sel % 9, sel / 9).get_center())

func _draw() -> void:
	if not started:
		return
	var b := bd()
	draw_rect(Rect2(b.o, Vector2.ONE * b.c * 9).grow(5), UI.INK)
	for i in 81:
		var r := rect_of(b, i % 9, i / 9, 1)
		var col := UI.PAPER
		if sel >= 0:
			if val[sel] != 0 and val[i] == val[sel]:
				col = Color("a5d8ff")
			if i == sel:
				col = UI.YELLOW
		draw_rect(r, col)
		if val[i]:
			text(r, str(val[i]), maxi(1, int(b.c * 0.75 * bounce("p%d" % i))), UI.INK if given[i] else Color("3a57c9"))
	for k in [3, 6]:
		draw_line(b.o + Vector2(k * b.c, 0), b.o + Vector2(k * b.c, 9 * b.c), UI.INK, 4)
		draw_line(b.o + Vector2(0, k * b.c), b.o + Vector2(9 * b.c, k * b.c), UI.INK, 4)
	for k in 9:
		tile(pad(k), UI.PAPER)
		text(pad(k), str(k + 1), 32)
