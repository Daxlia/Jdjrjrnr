extends Control
## Schermate e flusso dell'app.
const GAMES := {
	"water":["Water Sort","g_water"],"bubble":["Bubble","g_bubble"],"nuts":["Bolts","g_nuts"],"hexa":["Hexa","g_hexa"],
	"wood":["Wood","g_wood"],"unblock":["Unblock","g_unblock"],"tile":["Triple","g_tile"],"arrows":["Arrows","g_arrows"],
	"sudoku":["Sudoku","g_sudoku"],"crowns":["Crowns","g_crowns"],"sunmoon":["Sun Moon","g_sunmoon"],"nono":["Pixels","g_nono"],
	"trail":["Trail","g_trail"],"pipes":["Pipes","g_pipes"],"g2048":["2048","g_2048"],"mines":["Mines","g_mines"]}
const GROUPS := {"Sort":["water","bubble","nuts","hexa"],"Blocks":["wood","unblock","tile","arrows"],
	"Logic":["sudoku","crowns","sunmoon","nono"],"Brain":["trail","pipes","g2048","mines"]}
const AD_EVERY := 6
var page: Control
var overlay: Control
var current := "home"
var game_id := ""
var daily := false
var puzzle: Puzzle
var mistakes := 0
var status_label: Label
var pet_node: TextureRect

func _ready() -> void:
	get_window().size_changed.connect(fit, CONNECT_DEFERRED)
	fit()
	var bg := TextureRect.new()
	bg.texture = UI.tex("t_night")
	bg.stretch_mode = TextureRect.STRETCH_TILE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	show_screen("home")
	if not S.d.tutorial:
		tutorial(0)

## Su schermi larghi (computer) tiene il formato telefono, con bande ai lati.
func fit() -> void:
	var w := get_window()
	var wide := float(w.size.x) / maxf(1.0, w.size.y) > 0.6
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP if wide else Window.CONTENT_SCALE_ASPECT_EXPAND

func _process(_dt: float) -> void:
	# respiro del pet
	if is_instance_valid(pet_node):
		var k := 1.0 + sin(Time.get_ticks_msec() / 450.0) * 0.02
		pet_node.pivot_offset = Vector2(pet_node.size.x / 2, pet_node.size.y)
		pet_node.scale = Vector2(2.0 - k, k)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(overlay):
			return
		if current != "home":
			show_screen("home")
		else:
			get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		S.tick()
		if current != "play":
			show_screen(current)

func _enter_tree() -> void:
	get_tree().quit_on_go_back = false

# ---------- struttura ----------
func show_screen(which: String) -> void:
	S.tick()
	current = which
	pet_node = null
	puzzle = null
	close_overlay()
	if is_instance_valid(page):
		page.queue_free()
	page = MarginContainer.new()
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right"]:
		page.add_theme_constant_override("margin_" + side, 14)
	page.add_theme_constant_override("margin_top", 24)
	page.add_theme_constant_override("margin_bottom", 14)
	add_child(page)
	var v := UI.vbox(10)
	page.add_child(v)
	match which:
		"home": home(v)
		"games": games(v)
		"daily": daily_screen(v)
		"pet": pet_screen(v)
		"skins": skins_screen(v)
		"play": play_screen(v)
	if which != "play":
		v.add_child(UI.spacer())
		v.add_child(nav(which))

func hearts_row(px: float) -> HBoxContainer:
	var h := UI.hbox(3)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in S.MAX_HEARTS:
		h.add_child(UI.icon("heart" if i < S.d.hearts else "heart_empty", px))
	return h

func chip(content: Control, cb: Callable, w: float) -> Button:
	var b := UI.card(content, UI.PAPER, cb, 48)
	b.custom_minimum_size.x = w
	return b

func top_bar(v: Control) -> void:
	var h := UI.hbox(8)
	v.add_child(h)
	h.add_child(chip(hearts_row(28), hearts_popup, 110))
	h.add_child(UI.spacer())
	var st := UI.hbox(4)
	st.alignment = BoxContainer.ALIGNMENT_CENTER
	st.add_child(UI.icon("i_fire", 28))
	st.add_child(UI.label(str(int(S.d.streak)), 28))
	h.add_child(chip(st, streak_popup, 82))
	var g := CenterContainer.new()
	g.add_child(UI.icon("i_gear", 30))
	h.add_child(chip(g, settings_popup, 48))

func title(v: Control, t: String) -> void:
	v.add_child(UI.label(t, 36, UI.PAPER, false))

func nav(on: String) -> Control:
	var p := UI.panel(UI.WOOD)
	var h := UI.hbox(6)
	p.add_child(h)
	for it in [["home","Home","i_home"],["games","Games","i_games"],["daily","Daily","i_daily"],["pet","Pet","i_pet"]]:
		var active: bool = it[0] == on or (it[0] == "pet" and on == "skins")
		var c := UI.vbox(0)
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		c.add_child(UI.icon(it[2], 30))
		c.add_child(UI.label(it[1], 18, UI.INK if active else UI.PAPER))
		var b := UI.card(c, UI.PAPER if active else UI.WOOD, show_screen.bind(it[0]), 60)
		if not active:
			for s in ["normal","hover","pressed"]:
				b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)
	return p

func room(height: float, pet_px: float, low := false) -> Control:
	var frame := Panel.new()
	frame.custom_minimum_size.y = height
	frame.add_theme_stylebox_override("panel", UI.box(UI.INK))
	var bg := TextureRect.new()
	bg.texture = UI.tex("room_low" if low else "room")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 3)
	bg.clip_contents = true
	frame.add_child(bg)
	var pet := UI.icon("pet_" + S.d.skin, pet_px)
	pet.size = Vector2(pet_px, pet_px)
	pet.anchor_left = 0.5
	pet.anchor_right = 0.5
	pet.anchor_top = 1.0
	pet.anchor_bottom = 1.0
	pet.offset_left = -pet_px / 2
	pet.offset_right = pet_px / 2
	pet.offset_top = -pet_px - 8
	pet.offset_bottom = -8
	if S.d.food < 20 or S.d.water < 20:
		pet.modulate = Color(0.75, 0.75, 0.85)
	frame.add_child(pet)
	pet_node = pet
	return frame

func mood() -> String:
	if S.d.water < 40:
		return "I'm thirsty!"
	if S.d.food < 40:
		return "I'm hungry!"
	return "Let's play!"

func bars() -> Control:
	var p := UI.panel()
	var v := UI.vbox(6)
	p.add_child(v)
	for it in [["f_apple", S.d.food, Color("f08c00")], ["f_water", S.d.water, UI.BLUE]]:
		var h := UI.hbox(8)
		h.add_child(UI.icon(it[0], 26))
		var bar := ProgressBar.new()
		bar.value = it[1]
		bar.show_percentage = false
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.custom_minimum_size.y = 18
		bar.add_theme_stylebox_override("background", UI.box(Color("d8c49c"), 9, false))
		var fill := UI.box(it[2], 9, false)
		fill.set_content_margin_all(0)
		bar.add_theme_stylebox_override("fill", fill)
		h.add_child(bar)
		var l := UI.label("%d%%" % int(it[1]), 20)
		l.custom_minimum_size.x = 46
		h.add_child(l)
		v.add_child(h)
	return p

func side_button(ic: String, t: String, cb: Callable, left: bool) -> Control:
	var c := UI.vbox(0)
	c.add_child(UI.icon(ic, 40))
	c.add_child(UI.label(t, 16))
	var b := UI.card(c, UI.PAPER, cb, 68)
	b.size = Vector2(68, 68)
	b.anchor_left = 0.0 if left else 1.0
	b.anchor_right = b.anchor_left
	b.offset_left = 10 if left else -78
	b.offset_right = 78 if left else -10
	b.offset_top = 12
	b.offset_bottom = 80
	return b

# ---------- schermate ----------
func home(v: Control) -> void:
	top_bar(v)
	var r := room(400, 230)
	r.add_child(side_button("pet_king", "Skins", show_screen.bind("skins"), true))
	r.add_child(side_button("crate", "Crates", func(): message("Crates", "Win a level to get a crate. Play 7 days in a row for the Star Crate.", "crate"), false))
	var say := UI.panel()
	say.add_child(UI.label(mood(), 20))
	say.anchor_left = 0.5
	say.anchor_right = 0.5
	say.offset_left = -70
	say.offset_right = 70
	say.offset_top = 96
	r.add_child(say)
	v.add_child(r)
	v.add_child(bars())
	var last: String = S.d.last_game
	var h := UI.hbox(12)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(UI.icon(GAMES[last][1], 46))
	var t := UI.vbox(0)
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	t.add_child(UI.label("CONTINUE", 28))
	t.add_child(UI.label("%s - Level %d" % [GAMES[last][0], S.level(last)], 18))
	h.add_child(t)
	v.add_child(UI.card(h, UI.YELLOW, open_game.bind(last, false), 76))

func games(v: Control) -> void:
	top_bar(v)
	for g in GROUPS:
		v.add_child(UI.label(g, 24, UI.YELLOW, false))
		var gr := UI.grid(4, 8)
		for id in GROUPS[g]:
			var c := UI.vbox(0)
			c.alignment = BoxContainer.ALIGNMENT_CENTER
			c.add_child(UI.icon(GAMES[id][1], 52))
			c.add_child(UI.label(GAMES[id][0], 17))
			c.add_child(UI.label("Lv %d" % S.level(id), 14, Color("6b4a3a")))
			var b := UI.card(c, UI.PAPER, open_game.bind(id, false), 108)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			gr.add_child(b)
		v.add_child(gr)

func daily_screen(v: Control) -> void:
	top_bar(v)
	title(v, "Daily")
	var list := S.daily_games()
	for id in list:
		var done: bool = id in S.d.daily_done
		var h := UI.hbox(12)
		h.add_child(UI.icon(GAMES[id][1], 56))
		var l := UI.label(GAMES[id][0], 26, UI.INK, false)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(UI.label("DONE " if done else "PLAY ", 24))
		v.add_child(UI.card(h, UI.GREEN if done else UI.PAPER, open_game.bind(id, true), 82))
	var p := UI.panel(UI.WOOD)
	var h2 := UI.hbox(12)
	h2.add_child(UI.icon("crate_star", 72))
	h2.add_child(UI.label("Finish all 4\nBonus crate - %d of 4" % S.d.daily_done.size(), 22, UI.PAPER, false))
	p.add_child(h2)
	v.add_child(p)

func pet_tabs(v: Control, on: int) -> void:
	var h := UI.hbox(10)
	for i in 2:
		var b := UI.button(["Food","Skins"][i], UI.PAPER if i == on else Color("c99a6b"), show_screen.bind(["pet","skins"][i]), 24, 44)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)
	v.add_child(h)

func pet_screen(v: Control) -> void:
	top_bar(v)
	v.add_child(room(190, 150, true))
	v.add_child(bars())
	pet_tabs(v, 0)
	var gr := UI.grid(5, 8)
	for id in S.FOODS:
		var n := int(S.d.inv.get(id, 0))
		var c := Control.new()
		var ic := UI.icon("f_" + id, 48)
		ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if n == 0:
			ic.modulate = Color(0.5, 0.5, 0.5, 0.4)
		c.add_child(ic)
		var l := UI.label(str(n), 18)
		l.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		l.offset_left = -20
		l.offset_top = -20
		c.add_child(l)
		var b := UI.card(c, UI.PAPER, func():
			if S.feed(id):
				buzz()
				show_screen("pet")
			else:
				message("No %s yet" % id, "Food comes from level crates, daily challenges and your streak.", "f_" + id), 62)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gr.add_child(b)
	v.add_child(gr)

func skins_screen(v: Control) -> void:
	title(v, "Skins  %d / %d" % [S.d.skins.size(), S.SKINS.size()])
	pet_tabs(v, 1)
	var gr := UI.grid(2, 10)
	for id in S.SKINS:
		var owned: bool = id in S.d.skins
		var c := UI.vbox(0)
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		var ic := UI.icon("pet_" + id, 90)
		if not owned:
			ic.modulate = Color(0, 0, 0, 0.35)
		c.add_child(ic)
		c.add_child(UI.label((id.capitalize() if owned else "???") + " - " + S.RARITY[S.SKINS[id]], 17))
		var b := UI.card(c, UI.YELLOW if id == S.d.skin else UI.PAPER, func():
			if owned:
				S.d.skin = id
				S.save()
				show_screen("skins"), 128)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gr.add_child(b)
	v.add_child(gr)

# ---------- partita ----------
func open_game(id: String, is_daily: bool) -> void:
	S.tick()
	if S.d.hearts <= 0:
		hearts_popup()
		return
	game_id = id
	daily = is_daily
	mistakes = 0
	if not daily:
		S.d.last_game = id
		S.save()
	show_screen("play")

func play_screen(v: Control) -> void:
	var h := UI.hbox(8)
	v.add_child(h)
	h.add_child(UI.button(" < ", UI.PAPER, show_screen.bind("daily" if daily else "games"), 28, 48))
	var t := UI.vbox(0)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_child(UI.label(GAMES[game_id][0], 28, UI.PAPER))
	t.add_child(UI.label("Daily" if daily else "Level %d" % S.level(game_id), 18, UI.YELLOW))
	h.add_child(t)
	h.add_child(chip(hearts_row(24), hearts_popup, 96))
	puzzle = load("res://scripts/games/%s.gd" % ("tile" if game_id == "tile" else game_id)).new()
	var help := UI.panel()
	var hl := UI.label(puzzle.help(), 19)
	hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.add_child(hl)
	v.add_child(help)
	status_label = UI.label(" ", 22, UI.YELLOW)
	v.add_child(status_label)
	puzzle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(puzzle)
	var p := puzzle
	p.changed.connect(func(): status_label.text = p.status)
	p.won.connect(on_win)
	p.lost.connect(on_lost)
	p.mistake.connect(on_mistake)
	var lv := S.level(game_id)
	var seed_value := hash("%s-%d" % [game_id, lv])
	if daily:
		lv = 8
		seed_value = hash("%s-day-%d" % [game_id, S.today()])
	var row := UI.hbox(10)
	v.add_child(row)
	# il livello si genera quando lo spazio di gioco ha le sue dimensioni
	await get_tree().process_frame
	if not is_instance_valid(p):
		return
	p.start(lv, seed_value)
	for a in [["Restart", func(): show_screen("play")]] + p.actions():
		var b := UI.button(a[0], UI.PAPER, a[1], 24, 52)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)

func buzz() -> void:
	if S.d.vibration:
		Input.vibrate_handheld(40)

func on_mistake() -> void:
	mistakes += 1
	buzz()
	status_label.text = "Mistakes: %d / 3" % mistakes
	if mistakes >= 3:
		puzzle.done = true
		on_lost()

func on_lost() -> void:
	buzz()
	S.lose_heart()
	var v := popup()
	v.add_child(hearts_row(44))
	v.add_child(UI.label("Out of moves", 36))
	if S.d.hearts > 0:
		v.add_child(UI.button("TRY AGAIN", UI.GREEN, func(): show_screen("play")))
	v.add_child(UI.button("AD: +1 HEART", UI.YELLOW, func(): rewarded_ad(func():
		S.add_heart()
		show_screen("play"))))
	v.add_child(UI.button("Home", UI.PAPER, show_screen.bind("home")))

func on_win() -> void:
	buzz()
	S.mark_played()
	var first_daily := false
	if daily:
		S.daily_games()
		if game_id not in S.d.daily_done:
			S.d.daily_done.append(game_id)
			first_daily = true
	else:
		S.d.levels[game_id] = S.level(game_id) + 1
	S.d.cleared = int(S.d.cleared) + 1
	S.save()
	await get_tree().create_timer(0.5).timeout
	var v := popup()
	v.add_child(UI.label("LEVEL CLEAR!", 44))
	v.add_child(UI.icon("crate", 140))
	v.add_child(UI.button("OPEN CRATE", UI.GREEN, open_crate.bind("normal", first_daily)))
	v.add_child(UI.button("AD: BOOST CRATE (skin 35%)", UI.YELLOW, func(): rewarded_ad(open_crate.bind("boost", first_daily))))
	v.add_child(UI.button("See all odds", UI.PAPER, odds_popup, 20, 40))

func open_crate(kind: String, first_daily: bool) -> void:
	var loot := S.open_crate(kind)
	var star := false
	# Star Crate: ogni 7 giorni di streak, e finite le 4 sfide del giorno
	if int(S.d.streak) % 7 == 0 and int(S.d.gift_day) != S.today():
		S.d.gift_day = S.today()
		star = true
	if first_daily and S.d.daily_done.size() == 4:
		star = true
	S.save()
	show_loot(loot, func():
		if star:
			show_loot(S.open_crate("star"), after_level, "STAR CRATE!")
		else:
			after_level())

func show_loot(loot: Dictionary, next: Callable, heading := "You got") -> void:
	var v := popup()
	v.add_child(UI.label(heading, 36))
	var gr := UI.grid(3, 8)
	gr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for f in loot.foods:
		gr.add_child(UI.icon("f_" + f, 72))
	v.add_child(gr)
	if loot.skin != "":
		v.add_child(UI.label("Duplicate skin: extra food!" if loot.duplicate else "NEW SKIN: " + str(loot.skin).capitalize(), 26))
		v.add_child(UI.icon("pet_" + loot.skin, 130))
	v.add_child(UI.button("OK", UI.GREEN, next))

func after_level() -> void:
	var go := func():
		if daily:
			show_screen("daily")
		else:
			show_screen("play")
	if int(S.d.cleared) % AD_EVERY == 0:
		interstitial_ad(go)
	else:
		go.call()

# ---------- annunci (finti, da collegare ad AdMob) ----------
func rewarded_ad(reward: Callable) -> void:
	reward.call()

func interstitial_ad(next: Callable) -> void:
	next.call()

# ---------- riquadri ----------
func close_overlay() -> void:
	if is_instance_valid(overlay):
		overlay.queue_free()
	overlay = null

func popup() -> VBoxContainer:
	close_overlay()
	overlay = ColorRect.new()
	overlay.color = Color(0.08, 0.05, 0.15, 0.8)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var p := UI.panel()
	p.custom_minimum_size.x = 340
	center.add_child(p)
	var v := UI.vbox(12)
	p.add_child(v)
	return v

func message(heading: String, body: String, ic: String) -> void:
	var v := popup()
	v.add_child(UI.icon(ic, 100))
	v.add_child(UI.label(heading, 32))
	var l := UI.label(body, 20)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l)
	v.add_child(UI.button("OK", UI.GREEN, close_overlay))

func hearts_popup() -> void:
	S.tick()
	var v := popup()
	v.add_child(hearts_row(48))
	if S.d.hearts < S.MAX_HEARTS:
		var left: int = S.REGEN - (S.now() - int(S.d.heart_t))
		v.add_child(UI.label("Next heart in %d min" % ceili(left / 60.0), 24))
		v.add_child(UI.button("AD: +1 HEART", UI.YELLOW, func(): rewarded_ad(func():
			S.add_heart()
			show_screen(current))))
	else:
		v.add_child(UI.label("Your hearts are full", 24))
	v.add_child(UI.button("Close", UI.PAPER, close_overlay))

func streak_popup() -> void:
	var v := popup()
	v.add_child(UI.icon("i_fire", 110))
	v.add_child(UI.label("%d days" % int(S.d.streak), 40))
	var h := UI.hbox(4)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	var in_week := int(S.d.streak) % 7
	if in_week == 0 and int(S.d.streak) > 0:
		in_week = 7
	for i in 7:
		h.add_child(UI.icon("i_fire" if i < in_week else ("crate_star" if i == 6 else "i_lock"), 40))
	v.add_child(h)
	var s := UI.hbox(6)
	s.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		var ic := UI.icon("i_shield", 34)
		if i >= int(S.d.saves):
			ic.modulate = Color(0.5, 0.5, 0.5, 0.4)
		s.add_child(ic)
	s.add_child(UI.label("%d saves left this month" % int(S.d.saves), 20))
	v.add_child(s)
	v.add_child(UI.button("KEEP GOING", UI.GREEN, close_overlay))

func odds_popup() -> void:
	var lines := ""
	for k in [["normal","Crate"],["boost","Ad crate"],["star","Star Crate"]]:
		var o: Array = S.ODDS[k[0]]
		lines += "%s: skin %d%%\nCommon %d  Rare %d  Epic %d  Legendary %d\n\n" % [k[1], o[0], o[1][0], o[1][1], o[1][2], o[1][3]]
	var v := popup()
	v.add_child(UI.label("Odds", 32))
	v.add_child(UI.label(lines.strip_edges(), 19))
	v.add_child(UI.button("Back", UI.PAPER, func():
		close_overlay()
		var w := popup()
		w.add_child(UI.icon("crate", 140))
		w.add_child(UI.button("OPEN CRATE", UI.GREEN, open_crate.bind("normal", false)))
		w.add_child(UI.button("AD: BOOST CRATE", UI.YELLOW, func(): rewarded_ad(open_crate.bind("boost", false))))))

func settings_popup() -> void:
	var v := popup()
	v.add_child(UI.label("Settings", 36))
	for it in [["vibration","Vibration","i_vibe"]]:
		v.add_child(UI.button("%s: %s" % [it[1], "ON" if S.d[it[0]] else "OFF"], UI.PAPER, func():
			S.d[it[0]] = not S.d[it[0]]
			S.save()
			settings_popup()))
	v.add_child(UI.label("Pet name", 20))
	var e := LineEdit.new()
	e.text = S.d.name
	e.max_length = 12
	e.alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.add_theme_font_override("font", UI.font)
	e.add_theme_font_size_override("font_size", 26)
	e.text_changed.connect(func(t):
		S.d.name = t
		S.save())
	v.add_child(e)
	v.add_child(UI.button("Replay tutorial", UI.PAPER, tutorial.bind(0)))
	v.add_child(UI.button("Close", UI.GREEN, close_overlay))

func tutorial(step: int) -> void:
	var steps := [
		["Hi! I'm Ziv.", "Solve puzzles with me. I live on food, water and your wins.", "pet_mint"],
		["Play", "Pick any of 16 puzzles in Games. Every win gives you a crate.", "g_water"],
		["Crates", "Crates hold food for me, and sometimes a new skin.", "crate"],
		["Hearts", "You have 3 hearts, shared by all games. One returns every 30 minutes.", "heart"],
		["Streak", "Play every day. Day 7 brings a Star Crate. You get 3 saves a month.", "i_fire"]]
	var v := popup()
	v.add_child(UI.label("Step %d of %d" % [step + 1, steps.size()], 18))
	v.add_child(UI.icon(steps[step][2], 150))
	v.add_child(UI.label(steps[step][0], 34))
	var l := UI.label(steps[step][1], 21)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l)
	var finish := func():
		S.d.tutorial = true
		S.save()
		show_screen("home")
	if step < steps.size() - 1:
		v.add_child(UI.button("NEXT", UI.GREEN, tutorial.bind(step + 1)))
		v.add_child(UI.button("Skip", UI.PAPER, finish, 20, 40))
	else:
		v.add_child(UI.button("LET'S PLAY", UI.GREEN, finish))
