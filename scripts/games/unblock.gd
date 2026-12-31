extends Puzzle
## Sblocca il pezzo rosso. Ogni livello e' verificato con una ricerca completa.
const N := 6
var pieces: Array = [] # {"h":bool,"len":int,"fix":int,"pos":int}
var sel := -1
var grab := 0.0
var moves := 0
var shown := {}
var from_pos := 0

func help() -> String:
	return "Slide the blocks and drive the red one out to the right."

func build() -> void:
	var want := clampi(3 + level / 3, 3, 10)
	var best: Array = []
	var best_d := -1
	for attempt in 30:
		var ps: Array = [{"h": true, "len": 2, "fix": 2, "pos": 0}]
		var occ := {}
		occ[Vector2i(0, 2)] = true
		occ[Vector2i(1, 2)] = true
		for t in 40:
			if ps.size() >= clampi(7 + level / 4, 7, 12):
				break
			var h := rng.randf() < 0.45
			var ln := 3 if rng.randf() < 0.22 else 2
			var fx := rng.randi_range(0, N - 1)
			if h and fx == 2:
				continue
			var pos := rng.randi_range(0, N - ln)
			var cs := []
			for k in ln:
				cs.append(Vector2i(pos + k, fx) if h else Vector2i(fx, pos + k))
			if cs.any(func(c): return occ.has(c)):
				continue
			for c in cs:
				occ[c] = true
			ps.append({"h": h, "len": ln, "fix": fx, "pos": pos})
		var dist := solve(ps)
		if dist > best_d:
			best_d = dist
			best = ps
		if best_d >= want:
			break
	pieces = best
	budget = maxi(1, best_d) * 2 + 5

func occupancy(ps: Array, state: Array, skip: int) -> Dictionary:
	var occ := {}
	for i in ps.size():
		if i == skip:
			continue
		for k in ps[i].len:
			occ[Vector2i(state[i] + k, ps[i].fix) if ps[i].h else Vector2i(ps[i].fix, state[i] + k)] = true
	return occ

func free_range(ps: Array, state: Array, i: int) -> Vector2i:
	var occ := occupancy(ps, state, i)
	var p: Dictionary = ps[i]
	var lo: int = state[i]
	var hi: int = state[i]
	while lo > 0 and not occ.has(Vector2i(lo - 1, p.fix) if p.h else Vector2i(p.fix, lo - 1)):
		lo -= 1
	while hi + p.len < N and not occ.has(Vector2i(hi + p.len, p.fix) if p.h else Vector2i(p.fix, hi + p.len)):
		hi += 1
	return Vector2i(lo, hi)

## Numero minimo di mosse, -1 se impossibile. Stati codificati come interi, caselle come bit.
func solve(ps: Array) -> int:
	var n := ps.size()
	var lens := PackedInt32Array()
	var mul := PackedInt64Array()
	var base := PackedInt64Array()
	var stp := PackedInt32Array()
	var m := 1
	var first := 0
	for p in ps:
		lens.append(p.len)
		mul.append(m)
		first += p.pos * m
		m *= N
		base.append(p.fix * N if p.h else p.fix)
		stp.append(1 if p.h else N)
	var seen := {first: true}
	var frontier := [first]
	var depth := 0
	var pos := PackedInt32Array()
	pos.resize(n)
	while not frontier.is_empty() and seen.size() < 4000:
		var next := []
		for code in frontier:
			var occ := 0
			for i in n:
				pos[i] = (code / mul[i]) % N
				for k in lens[i]:
					occ |= 1 << (base[i] + (pos[i] + k) * stp[i])
			if pos[0] == N - 2:
				return depth
			for i in n:
				var v := pos[i] - 1
				while v >= 0 and not (occ & (1 << (base[i] + v * stp[i]))):
					var c: int = code + (v - pos[i]) * mul[i]
					if not seen.has(c):
						seen[c] = true
						next.append(c)
					v -= 1
				v = pos[i] + 1
				while v + lens[i] <= N and not (occ & (1 << (base[i] + (v + lens[i] - 1) * stp[i]))):
					var c: int = code + (v - pos[i]) * mul[i]
					if not seen.has(c):
						seen[c] = true
						next.append(c)
					v += 1
		frontier = next
		depth += 1
	return -1

func prect(b: Dictionary, p: Dictionary) -> Rect2:
	var at := Vector2(p.pos, p.fix) if p.h else Vector2(p.fix, p.pos)
	var i := pieces.find(p)
	if shown.has(i):
		at = Vector2(shown[i], p.fix) if p.h else Vector2(p.fix, shown[i])
	var sz := Vector2(p.len, 1) if p.h else Vector2(1, p.len)
	return Rect2(b.o + at * b.c, sz * b.c).grow(-3)

func press(q: Vector2) -> void:
	var b := board(N, N)
	for i in pieces.size():
		if prect(b, pieces[i]).has_point(q):
			sel = i
			from_pos = pieces[i].pos
			Snd.play("tap")
			grab = (q.x if pieces[i].h else q.y)

func drag(q: Vector2) -> void:
	if sel < 0:
		return
	var b := board(N, N)
	var p: Dictionary = pieces[sel]
	var cur: float = q.x if p.h else q.y
	var step := int(round((cur - grab) / b.c))
	if step == 0:
		return
	var st := pieces.map(func(x): return x.pos)
	var r := free_range(pieces, st, sel)
	var v := clampi(p.pos + step, r.x, r.y)
	if v != p.pos:
		grab += (v - p.pos) * b.c
		p.pos = v
		moves += 1

func release(_q: Vector2) -> void:
	if sel < 0:
		return
	var changed_pos: bool = pieces[sel].pos != from_pos
	sel = -1
	if pieces[0].pos == N - 2:
		cheer(Vector2(size.x - 20, size.y / 2), UI.RED, 1.4)
		win()
	elif changed_pos:
		Snd.play("move", 0.8)
		spend()

## I blocchi scivolano verso la nuova posizione.
func _process(dt: float) -> void:
	for i in pieces.size():
		var v: float = shown.get(i, float(pieces[i].pos))
		var nv := move_toward(v, pieces[i].pos, dt * 14.0)
		if nv != v:
			queue_redraw()
		shown[i] = nv

func _draw() -> void:
	if not started:
		return
	var b := board(N, N)
	draw_style_box(UI.box(Color("5e3620"), 10, false), Rect2(b.o, Vector2.ONE * b.c * N).grow(6))
	draw_rect(Rect2(b.o + Vector2(N * b.c + 3, 2 * b.c + 4), Vector2(8, b.c - 8)), UI.YELLOW)
	for i in pieces.size():
		var r := prect(b, pieces[i])
		tile(r, UI.RED if i == 0 else (Color("d99a52") if pieces[i].h else Color("b9773f")))
