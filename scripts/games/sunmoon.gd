extends Puzzle
const N := 6
var sol: Array = []
var val: Array = []
var given: Array = []

func help() -> String:
	return "3 suns and 3 moons per line. Never three in a row."

func ok(g: Array, i: int) -> bool:
	var x := i % N
	var y := i / N
	var v = g[i]
	for dir in [1, N]:
		var line := []
		for k in N:
			line.append(g[y * N + k] if dir == 1 else g[k * N + x])
		if line.count(v) > N / 2:
			return false
		for k in N - 2:
			if line[k] != 0 and line[k] == line[k + 1] and line[k] == line[k + 2]:
				return false
	return true

func fill(g: Array, i: int) -> bool:
	if i == N * N:
		return true
	for v in shuffle([1, 2]):
		g[i] = v
		if ok(g, i) and fill(g, i + 1):
			return true
	g[i] = 0
	return false

func count(g: Array, limit: int) -> int:
	var i := g.find(0)
	if i < 0:
		return 1
	var total := 0
	for v in [1, 2]:
		g[i] = v
		if ok(g, i):
			total += count(g, limit - total)
		g[i] = 0
		if total >= limit:
			break
	return total

func build() -> void:
	sol.resize(N * N)
	sol.fill(0)
	fill(sol, 0)
	val = sol.duplicate()
	var holes := clampi(20 + level / 2, 20, 26)
	for i in shuffle(range(N * N)):
		if holes == 0:
			break
		var keep = val[i]
		val[i] = 0
		if count(val.duplicate(), 2) != 1:
			val[i] = keep
		else:
			holes -= 1
	given = val.map(func(v): return v != 0)

func actions() -> Array:
	return [["Check", check]]

func check() -> void:
	if done:
		return
	if val == sol:
		win()
	else:
		oops(size / 2)

func press(p: Vector2) -> void:
	var c := cell_at(board(N, N), p)
	if c.x < 0:
		return
	var i := c.y * N + c.x
	if not given[i]:
		val[i] = (val[i] + 1) % 3
		anim("p%d" % i, 0.25)
		Snd.play("move", 1.0 + val[i] * 0.2)
		if val == sol:
			win()

func _draw() -> void:
	if not started:
		return
	var b := board(N, N)
	draw_rect(Rect2(b.o, Vector2.ONE * b.c * N).grow(5), UI.INK)
	for i in N * N:
		var r := rect_of(b, i % N, i / N)
		var col := Color("e3d3b8") if given[i] else UI.PAPER
		tile(r, col)
		var m := r.get_center()
		var k: float = b.c * 0.28 * bounce("p%d" % i)
		if val[i] == 1:
			ball(m, k, Color("ffc62e"))
		elif val[i] == 2:
			ball(m, k, Color("7f95e8"))
			draw_circle(m + Vector2(k, -k) * 0.45, k * 0.75, col)
