extends Puzzle
## Travasi: acqua, palline o dadi a seconda di `mode`.
var mode := "water"
var tubes: Array = []
var cap := 4
var sel := -1
var history: Array = []
var fly := {}

func help() -> String:
	if mode == "bubble":
		return "Move one ball at a time. Sort every tube by colour."
	return "Tap a tube, then another. Fill each tube with one colour."

func build() -> void:
	if mode == "nuts":
		cap = 3
	var n := clampi(3 + level / 4, 3, 9 if mode != "nuts" else 10)
	for attempt in 60:
		var bag: Array = []
		for c in n:
			for i in cap:
				bag.append(c)
		shuffle(bag)
		tubes = []
		for c in n:
			tubes.append(bag.slice(c * cap, (c + 1) * cap))
		tubes.append([])
		tubes.append([])
		var depth := solvable(tubes)
		if not solved(tubes) and depth > 0:
			budget = maxi(depth + 4, n * cap)
			return
	# riserva: mescolamento leggero, sempre risolvibile
	tubes = [[0,1,0,1],[1,0,1,0],[],[]]
	if cap == 3:
		tubes = [[0,1,0],[1,0,1],[],[]]
	budget = 14

func solved(t: Array) -> bool:
	for a in t:
		if a.is_empty():
			continue
		if a.size() != cap or a.count(a[0]) != cap:
			return false
	return true

func amount(t: Array, a: int, b: int) -> int:
	if a == b or t[a].is_empty() or t[b].size() >= cap:
		return 0
	if not t[b].is_empty() and t[b].back() != t[a].back():
		return 0
	if mode == "bubble":
		return 1
	var n := 1
	while n < t[a].size() and t[a][t[a].size() - 1 - n] == t[a].back():
		n += 1
	return mini(n, cap - t[b].size())

func pour(t: Array, a: int, b: int, n: int) -> void:
	for i in n:
		t[b].append(t[a].pop_back())

## Lunghezza di una soluzione trovata, -1 se non ne trova.
func solvable(start_state: Array) -> int:
	var seen := {}
	var stack := [[start_state.duplicate(true), 0]]
	var nodes := 0
	while not stack.is_empty() and nodes < 6000:
		var top: Array = stack.pop_back()
		var t: Array = top[0]
		nodes += 1
		if solved(t):
			return top[1]
		for a in t.size():
			if t[a].size() == cap and t[a].count(t[a][0]) == cap:
				continue
			for b in t.size():
				var n := amount(t, a, b)
				if n == 0 or (t[b].is_empty() and t[a].count(t[a][0]) == t[a].size()):
					continue
				var u := t.duplicate(true)
				pour(u, a, b, n)
				var keys := u.map(func(x): return str(x))
				keys.sort()
				var key := "".join(keys)
				if not seen.has(key):
					seen[key] = true
					stack.append([u, top[1] + 1])
	return -1

func tube_rect(i: int) -> Rect2:
	var per := int(ceil(tubes.size() / 2.0)) if tubes.size() > 6 else tubes.size()
	var rows := int(ceil(float(tubes.size()) / per))
	var row := i / per
	var in_row := mini(per, tubes.size() - row * per)
	var w := minf(54.0, size.x / per - 8)
	var h := minf(w * cap * 0.92 + 14, size.y / rows - 30)
	var x := (size.x - in_row * (w + 8) + 8) / 2 + (i % per) * (w + 8)
	var y := (size.y - rows * (h + 30)) / 2 + row * (h + 30) + 18
	return Rect2(x, y, w, h)

func actions() -> Array:
	return [["Undo", undo]]

func undo() -> void:
	if history.size() > 0 and not done:
		tubes = history.pop_back()
		sel = -1
		queue_redraw()

func press(p: Vector2) -> void:
	for i in tubes.size():
		if tube_rect(i).grow(4).has_point(p):
			if sel < 0:
				if not tubes[i].is_empty():
					sel = i
			else:
				var n := amount(tubes, sel, i)
				if n > 0:
					history.append(tubes.duplicate(true))
					pour(tubes, sel, i, n)
					fly = {"a": sel, "b": i, "n": n}
					anim("fly", 0.3)
					Snd.play("move", 0.9 + tubes[i].size() * 0.1)
					sel = -1
					if tubes[i].size() == cap and tubes[i].count(tubes[i][0]) == cap:
						cheer(tube_rect(i).get_center(), PAL[tubes[i][0]], 1.3)
						Fx.word(global_position + tube_rect(i).position, "NICE!", UI.YELLOW)
					if solved(tubes):
						win()
					else:
						spend()
				else:
					sel = -1 if sel == i or tubes[i].is_empty() else i

func _draw() -> void:
	if not started:
		return
	for i in tubes.size():
		var r := tube_rect(i)
		if i == sel:
			r.position.y -= 14
		var u: float = (r.size.y - 10) / cap
		if mode == "nuts":
			draw_rect(Rect2(r.position.x + r.size.x / 2 - 5, r.position.y - 8, 10, r.size.y + 8), Color("8a93a8"))
			draw_rect(Rect2(r.position.x - 2, r.end.y, r.size.x + 4, 8), Color("8a93a8"))
		else:
			draw_style_box(UI.box(Color(0.88, 0.96, 1.0, 0.25), 16, false), r)
			draw_rect(Rect2(r.position.x + 5, r.position.y + 8, 4, r.size.y - 22), Color(1, 1, 1, 0.45))
		for k in tubes[i].size():
			var col: Color = PAL[tubes[i][k]]
			var y: float = r.end.y - 5 - (k + 1) * u
			var keep := r.position.x
			var t := prog("fly")
			if t < 1.0 and fly.get("b", -1) == i and k >= tubes[i].size() - fly.n:
				var from := tube_rect(fly.a)
				r.position.x = lerpf(from.position.x, keep, t)
				y = lerpf(from.position.y - u, y, t) - sin(t * PI) * 60
			if mode == "water":
				draw_rect(Rect2(r.position.x + 5, y, r.size.x - 10, u), col)
				draw_rect(Rect2(r.position.x + 5, y, r.size.x - 10, 4), col.lightened(0.35))
				draw_rect(Rect2(r.end.x - 11, y + 4, 6, u - 4), col.darkened(0.2))
			elif mode == "bubble":
				ball(Vector2(r.get_center().x, y + u / 2), minf(u, r.size.x) / 2 - 5, col)
			else:
				var hidden: bool = level > 8 and k < tubes[i].size() - 1 and tubes[i][k] != tubes[i].back()
				tile(Rect2(r.position.x + 4, y + 3, r.size.x - 8, u - 5), Color("6b5b7a") if hidden else col)
				if hidden:
					text(Rect2(r.position.x, y, r.size.x, u), "?", 24, UI.PAPER)
			r.position.x = keep
