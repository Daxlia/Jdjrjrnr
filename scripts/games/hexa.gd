extends Puzzle
## Pile di esagoni: le pile vicine con lo stesso colore in cima si uniscono; 8 uguali spariscono.
const W := 4
const H := 5
var cells: Array = []
var offers: Array = []
var sel := 0
var score := 0
var goal := 16
var placed := -1

func help() -> String:
	return "Place a stack. Equal tops merge, 8 in a row vanish."

func build() -> void:
	goal = 16 + mini(level, 20) * 4
	for i in W * H:
		cells.append([])
	refill()
	note("0 / %d" % goal)

func refill() -> void:
	var colors := clampi(3 + level / 6, 3, 6)
	offers = []
	for i in 3:
		var s: Array = []
		var parts := rng.randi_range(1, 2)
		for p in parts:
			var c := rng.randi_range(0, colors - 1)
			for k in rng.randi_range(2, 3):
				s.append(c)
		offers.append(s)
	sel = 0

func center(x: int, y: int) -> Vector2:
	var cw := minf((size.x - 20) / (W + 0.5), (size.y - 130) / H * 1.1)
	var ox := (size.x - cw * (W + 0.5)) / 2
	return Vector2(ox + cw * (x + 0.5 + 0.5 * (y % 2)), 20 + cw * 0.5 + y * cw * 0.9)

func radius() -> float:
	return (center(1, 0).x - center(0, 0).x) * 0.52

func neighbours(i: int) -> Array:
	var x := i % W
	var y := i / W
	var s := y % 2
	var out := []
	for d in [[-1,0],[1,0],[s - 1,-1],[s,-1],[s - 1,1],[s,1]]:
		var nx: int = x + d[0]
		var ny: int = y + d[1]
		if nx >= 0 and nx < W and ny >= 0 and ny < H:
			out.append(ny * W + nx)
	return out

func top_run(s: Array) -> int:
	if s.is_empty():
		return 0
	var n := 1
	while n < s.size() and s[s.size() - 1 - n] == s.back():
		n += 1
	return n

func settle(origin: int) -> void:
	var queue := [origin]
	var guard := 0
	while not queue.is_empty() and guard < 200:
		guard += 1
		var i: int = queue.pop_front()
		if cells[i].is_empty():
			continue
		for j in neighbours(i):
			if not cells[j].is_empty() and not cells[i].is_empty() and cells[j].back() == cells[i].back():
				for k in top_run(cells[j]):
					cells[i].append(cells[j].pop_back())
				queue.append(j)
				queue.append(i)
		if top_run(cells[i]) >= 8:
			var n := top_run(cells[i])
			for k in n:
				cells[i].pop_back()
			score += n
			queue.append(i)

func offer_pos(i: int) -> Vector2:
	return Vector2(size.x * (i + 1) / 4.0, size.y - 45)

func press(p: Vector2) -> void:
	for i in offers.size():
		if p.distance_to(offer_pos(i)) < 45:
			sel = i
			return
	for i in W * H:
		if cells[i].is_empty() and p.distance_to(center(i % W, i / W)) < radius():
			if sel >= offers.size() or offers[sel].is_empty():
				return
			cells[i] = offers[sel].duplicate()
			offers[sel] = []
			placed = i
			anim("drop", 0.3)
			Snd.play("move")
			var before := score
			settle(i)
			if score > before:
				cheer(center(i % W, i / W), UI.YELLOW, 1.3)
				Fx.word(global_position + center(i % W, i / W), "+%d" % (score - before), UI.YELLOW)
			note("%d / %d" % [score, goal])
			if score >= goal:
				win()
				return
			if offers.all(func(o): return o.is_empty()):
				refill()
			else:
				for k in 3:
					if not offers[k].is_empty():
						sel = k
						break
			if cells.all(func(c): return not c.is_empty()):
				fail()
			return

func hexagon(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in 6:
		pts.append(c + Vector2.from_angle(PI / 6 + k * PI / 3) * r)
	draw_colored_polygon(pts, col)
	pts.append(pts[0])
	draw_polyline(pts, UI.INK, 2.0)

func stack(c: Vector2, r: float, s: Array) -> void:
	for k in s.size():
		hexagon(c - Vector2(0, mini(k, 12) * 3), r * 0.82, PAL[s[k]])

func _draw() -> void:
	if not started:
		return
	var r := radius()
	for i in W * H:
		hexagon(center(i % W, i / W), r, Color("4a3b73"))
		stack(center(i % W, i / W) + Vector2(0, 6 - (40 * (1.0 - bounce("drop")) if i == placed else 0.0)), r, cells[i])
	for i in offers.size():
		if i == sel and not offers[i].is_empty():
			draw_circle(offer_pos(i), 44, Color(1, 0.82, 0.25, 0.35))
		stack(offer_pos(i) + Vector2(0, 8), r, offers[i])
