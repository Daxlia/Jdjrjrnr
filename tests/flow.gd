## Percorre schermate, vittoria, crate e sconfitta: nessun errore deve comparire.
extends SceneTree
func _init() -> void:
	run()

func wait(s := 0.1) -> void:
	await create_timer(s).timeout

func run() -> void:
	await process_frame
	var S = root.get_node("S")
	S.d = S.defaults()
	var m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await wait()
	for i in 5:
		m.tutorial(i)
	for s in ["home","games","daily","pet","skins"]:
		m.show_screen(s)
		await wait()
	for p in ["hearts_popup","streak_popup","odds_popup","settings_popup"]:
		m.call(p)
		await wait()
	for i in 8:
		m.open_game("water", i % 2 == 1)
		await wait()
		m.on_win()
		await wait(0.7)
		m.open_crate("boost", false)
		await wait()
		for k in 3:
			var b = m.overlay.find_children("*", "Button", true, false) if is_instance_valid(m.overlay) else []
			if b.is_empty():
				break
			b[-1].pressed.emit()
			await wait()
	for id in S.daily_games():
		m.open_game(id, true)
		await wait()
		m.on_win()
		await wait(0.7)
		m.open_crate("normal", true)
		await wait()
	for i in 4:
		m.on_lost()
		await wait()
		S.d.hearts = maxi(S.d.hearts, 0)
	m.open_game("water", false)
	S.add_food("apple") if S.has_method("add_food") else null
	S.feed("apple")
	print("FLOW END levels=", S.d.levels, " streak=", S.d.streak, " skins=", S.d.skins, " hearts=", S.d.hearts)
	quit()
