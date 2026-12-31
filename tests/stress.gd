## Tocchi a caso in tutti i giochi: nessun errore deve comparire. Usare una HOME di prova.
extends SceneTree
func _init() -> void:
	run()

func run() -> void:
	await process_frame
	var S = root.get_node("S")
	S.d = S.defaults()
	S.d.tutorial = true
	root.size = Vector2i(390, 844)
	var m = load("res://main.tscn").instantiate()
	root.add_child(m)
	seed(5)
	for id in m.GAMES:
		var moves := 0
		var ends := 0
		for round_i in 3:
			S.d.hearts = 3
			S.d.levels[id] = [1, 9, 20][round_i]
			m.open_game(id, false)
			await process_frame
			await process_frame
			var p = m.puzzle
			for i in 250:
				if not is_instance_valid(p) or p.done:
					ends += 1
					break
				var a := Vector2(randf() * p.size.x, randf() * p.size.y)
				var b := Vector2(randf() * p.size.x, randf() * p.size.y)
				p.press(a)
				p.drag(b)
				p.release(b)
				p.queue_redraw()
				moves += 1
				if i % 10 == 0:
					await process_frame
			await create_timer(1.2).timeout
		print("GAME ", id, " touches=", moves, " ended=", ends)
	print("STRESS END")
	quit()
