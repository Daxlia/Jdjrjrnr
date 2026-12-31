extends SceneTree
## Genera tanti livelli di ogni gioco e controlla che siano validi.
const IDS := ["water","bubble","nuts","hexa","wood","unblock","tile","arrows","sudoku","crowns","sunmoon","nono","trail","pipes","g2048","mines"]
var failures := 0

func check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		print("FAIL ", what)

func _initialize() -> void:
	for id in IDS:
		var script: GDScript = load("res://scripts/games/%s.gd" % id)
		if script == null or not script.can_instantiate():
			check(false, id + " does not compile")
			continue
		var worst := 0
		for lv in [1, 4, 8, 15, 25, 40]:
			var g = script.new()
			g.size = Vector2(362, 560)
			var t := Time.get_ticks_msec()
			g.start(lv, hash("%s-%d" % [id, lv]))
			worst = maxi(worst, Time.get_ticks_msec() - t)
			var tag := "%s lv%d" % [id, lv]
			match id:
				"water", "bubble", "nuts": check(g.solvable(g.tubes) and not g.solved(g.tubes), tag)
				"unblock": check(g.solve(g.pieces) > 0, tag)
				"sudoku": check(g.count_solutions(g.val.duplicate(), 2) == 1, tag)
				"sunmoon": check(g.count(g.val.duplicate(), 2) == 1, tag)
				"crowns":
					var out: Array = []
					g.solutions(0, 0, 0, -1, [], out)
					check(out.size() == 1 and out[0] == g.sol, tag)
				"nono": check(g.line_solvable(), tag)
				"arrows":
					var moved := true
					while moved:
						moved = false
						for c in g.grid.keys():
							var d: int = g.grid[c]
							g.grid.erase(c)
							if g.clear_path(c, d):
								moved = true
							else:
								g.grid[c] = d
					check(g.grid.is_empty(), tag)
				"tile": check(g.tiles.size() % 3 == 0 and g.tiles.size() >= 15, tag)
				"trail": check(g.marks.size() >= 4 and g.marks.values().has(1), tag)
				"pipes": check(g.wet.size() < g.n * g.n, tag)
			g.free()
		print("%s ok, max %d ms" % [id, worst])
	print("FAILURES: ", failures)
	quit(1 if failures else 0)
