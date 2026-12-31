extends Puzzle
## Triple Tile: raccogli tre uguali; il vassoio tiene 7 tessere.
const ICONS := ["f_apple","f_berry","f_carrot","f_cheese","f_cookie","f_fish","f_donut","f_melon","f_cake","f_honey","f_bread","f_sushi"]
var tiles: Array = [] # {"p":Vector2,"z":int,"t":int}
var tray: Array = []
var fly_from := Rect2()
var fly_at := -1

func help() -> String:
	return "Collect three of a kind. Don't fill all seven slots."

func covered(a: Dictionary, list: Array) -> bool:
	for o in list:
		if o.z > a.z and absf(o.p.x - a.p.x) < 0.95 and absf(o.p.y - a.p.y) < 0.95:
			return true
	return false

func build() -> void:
	var triples := clampi(6 + level / 2, 6, 24)
	var spots: Array = []
	for z in 3:
		var w := 6 - z
		var layer: Array = []
		for y in w:
			for x in w:
				layer.append({"p": Vector2(x + z * 0.5, y + z * 0.5), "z": z, "t": -1})
		shuffle(layer)
		spots.append_array(layer.slice(0, mini(layer.size(), int(ceil(triples * 3 * [0.5, 0.33, 0.25][z])))))
	spots = spots.slice(0, triples * 3)
	while spots.size() % 3 != 0:
		spots.pop_back()
	# tipi assegnati seguendo un ordine di rimozione valido: il livello e' sempre risolvibile
	var left := spots.duplicate()
	var order: Array = []
	while not left.is_empty():
		var open := left.filter(func(a): return not covered(a, left))
		var pick: Dictionary = open[rng.randi_range(0, open.size() - 1)]
		order.append(pick)
		left.erase(pick)
	var kinds := clampi(4 + level / 4, 4, ICONS.size())
	for i in range(0, order.size(), 3):
		var t := rng.randi_range(0, kinds - 1)
		for k in 3:
			order[i + k].t = t
	tiles = spots

func unit() -> float:
	return floor(minf((size.x - 16) / 6.0, (size.y - 90) / 6.0))

func trect(a: Dictionary) -> Rect2:
	var u := unit()
	var o := Vector2((size.x - u * 6) / 2, 8)
	return Rect2(o + a.p * u - Vector2(0, a.z * 4), Vector2(u, u)).grow(-2)

func press(p: Vector2) -> void:
	var best: Dictionary = {}
	for a in tiles:
		if trect(a).has_point(p) and not covered(a, tiles) and (best.is_empty() or a.z > best.z):
			best = a
	if best.is_empty():
		return
	fly_from = trect(best)
	tiles.erase(best)
	tray.append(best.t)
	tray.sort()
	fly_at = tray.rfind(best.t)
	anim("fly", 0.25)
	Snd.play("move", 1.0 + tray.count(best.t) * 0.15)
	if tray.count(best.t) >= 3:
		fly_at = -1
		cheer(Vector2(size.x / 2, size.y - 30), UI.YELLOW, 1.4)
		Fx.icons(global_position + Vector2(size.x / 2, size.y - 40), UI.tex(ICONS[best.t]), 3, 36)
		for k in 3:
			tray.erase(best.t)
	if tiles.is_empty() and tray.is_empty():
		win()
	elif tray.size() >= 7:
		fail()

func _draw() -> void:
	if not started:
		return
	var sorted := tiles.duplicate()
	sorted.sort_custom(func(a, b): return a.z < b.z if a.z != b.z else a.p.y < b.p.y)
	for a in sorted:
		var r := trect(a)
		var free := not covered(a, tiles)
		tile(r, UI.PAPER if free else Color("a897a0"))
		draw_texture_rect(UI.tex(ICONS[a.t]), r.grow(-4), false, Color.WHITE if free else Color(0.6, 0.55, 0.6))
	var w := minf(48.0, (size.x - 16) / 7.0)
	var o := Vector2((size.x - w * 7) / 2, size.y - w - 8)
	draw_style_box(UI.box(UI.WOOD, 10, false), Rect2(o, Vector2(w * 7, w)).grow(6))
	for i in 7:
		var r := Rect2(o + Vector2(i * w, 0), Vector2(w, w)).grow(-2)
		draw_rect(r, Color("5e3620"))
		if i < tray.size():
			if i == fly_at and prog("fly") < 1.0:
				var t := prog("fly")
				r = Rect2(fly_from.position.lerp(r.position, t), fly_from.size.lerp(r.size, t))
			tile(r, UI.PAPER)
			draw_texture_rect(UI.tex(ICONS[tray[i]]), r.grow(-3), false)
