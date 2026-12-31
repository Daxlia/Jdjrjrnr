extends Puzzle
## Tocca una freccia: vola via solo se la strada e' libera.
const DIRS := [Vector2i(0,-1), Vector2i(1,0), Vector2i(0,1), Vector2i(-1,0)]
var n := 5
var grid := {}
var mistakes := 0
var flying := {}

func help() -> String:
	return "Tap an arrow to send it off. Its path must be clear."

func build() -> void:
	n = clampi(4 + level / 5, 4, 8)
	# costruzione al contrario: ogni freccia aggiunta ha la strada libera in quel momento
	var free: Array = []
	for y in n:
		for x in n:
			free.append(Vector2i(x, y))
	shuffle(free)
	var progress := true
	while progress and not free.is_empty():
		progress = false
		for c in free.duplicate():
			var dirs := shuffle([0, 1, 2, 3])
			for d in dirs:
				if clear_path(c, d):
					grid[c] = d
					free.erase(c)
					progress = true
					break

func clear_path(c: Vector2i, d: int) -> bool:
	var p: Vector2i = c + DIRS[d]
	while p.x >= 0 and p.y >= 0 and p.x < n and p.y < n:
		if grid.has(p):
			return false
		p += DIRS[d]
	return true

func press(p: Vector2) -> void:
	var c := cell_at(board(n, n), p)
	if not grid.has(c):
		return
	var d: int = grid[c]
	grid.erase(c)
	if clear_path(c, d):
		var key := "f%d_%d" % [c.x, c.y]
		flying[key] = [c, d]
		anim(key, 0.35)
		cheer(rect_of(board(n, n), c.x, c.y).get_center(), PAL[[4, 0, 7, 5][d]])
		if grid.is_empty():
			win()
	else:
		grid[c] = d
		anim("shake", 0.3)
		oops(rect_of(board(n, n), c.x, c.y).get_center())

func _draw() -> void:
	if not started:
		return
	var b := board(n, n)
	draw_style_box(UI.box(Color("eae4ff"), 10, false), Rect2(b.o, Vector2.ONE * b.c * n).grow(6))
	var items: Array = grid.keys().map(func(c): return [c, grid[c], 0.0])
	for key in flying:
		if prog(key) < 1.0:
			items.append([flying[key][0], flying[key][1], prog(key)])
	for it in items:
		var d: int = it[1]
		var r := rect_of(b, it[0].x, it[0].y)
		r.position += Vector2(DIRS[d]) * it[2] * it[2] * size.y
		tile(r, PAL[[4, 0, 7, 5][d]])
		var m := r.get_center()
		var f := Vector2(DIRS[d])
		var s := Vector2(-f.y, f.x)
		var k: float = b.c * 0.28
		draw_colored_polygon(PackedVector2Array([m + f * k, m + s * k * 0.8, m - s * k * 0.8]), Color.WHITE)
		draw_line(m, m - f * k, Color.WHITE, b.c * 0.16)
