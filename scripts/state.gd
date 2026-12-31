extends Node
## Stato del giocatore, salvato in locale.
const PATH := "user://save.json"
const MAX_HEARTS := 3
const REGEN := 1800
const FOODS := {"water":[0,30],"milk":[10,25],"juice":[5,40],"boba":[15,30],"apple":[20,8],"berry":[30,10],
	"carrot":[18,8],"bread":[30,0],"cheese":[30,0],"cookie":[20,0],"fish":[35,0],"sushi":[40,0],"cake":[45,0],
	"donut":[30,0],"melon":[20,20],"honey":[25,5],"star":[100,100]}
const SKINS := {"mint":0,"peach":0,"snow":1,"sun":1,"berry":1,"night":2,"king":2,"galaxy":3}
const RARITY := ["Common","Rare","Epic","Legendary"]
const ODDS := {"normal":[10,[80,17,3,0]],"boost":[35,[45,40,14,1]],"star":[100,[0,60,32,8]]}
var d := {}

func _ready() -> void:
	load_game()
	tick()

func defaults() -> Dictionary:
	return {"name":"Ziv","hearts":3,"heart_t":0,"food":80.0,"water":80.0,"pet_t":now(),
		"inv":{"water":3,"apple":3,"cookie":2},"skins":["mint"],"skin":"mint","streak":0,"last_day":0,
		"saves":3,"save_month":0,"levels":{},"last_game":"water","daily_day":0,"daily_done":[],
		"cleared":0,"tutorial":false,"sound":true,"music":true,"vibration":true,"gift_day":0}

func load_game() -> void:
	d = defaults()
	if FileAccess.file_exists(PATH):
		var j = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if j is Dictionary:
			d.merge(j, true)

func save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))

func now() -> int:
	return int(Time.get_unix_time_from_system())

## Numero del giorno nel fuso orario del telefono.
func today() -> int:
	var bias: int = Time.get_time_zone_from_system().bias
	return int(floor((now() + bias * 60) / 86400.0))

func tick() -> void:
	var t := now()
	var hours := maxf(0.0, (t - int(d.pet_t)) / 3600.0)
	d.food = maxf(0.0, d.food - 4.0 * hours)
	d.water = maxf(0.0, d.water - 5.0 * hours)
	d.pet_t = t
	while d.hearts < MAX_HEARTS and t - int(d.heart_t) >= REGEN:
		d.hearts += 1
		d.heart_t = int(d.heart_t) + REGEN
	var month: int = Time.get_date_dict_from_system().month
	if int(d.save_month) != month:
		d.save_month = month
		d.saves = 3
	save()

func lose_heart() -> void:
	if d.hearts >= MAX_HEARTS:
		d.heart_t = now()
	d.hearts = maxi(0, d.hearts - 1)
	save()

func add_heart() -> void:
	d.hearts = mini(MAX_HEARTS, d.hearts + 1)
	save()

func add_food(id: String, n := 1) -> void:
	d.inv[id] = int(d.inv.get(id, 0)) + n
	save()

func feed(id: String) -> bool:
	if int(d.inv.get(id, 0)) <= 0:
		return false
	d.inv[id] = int(d.inv[id]) - 1
	d.food = minf(100.0, d.food + FOODS[id][0])
	d.water = minf(100.0, d.water + FOODS[id][1])
	save()
	return true

func level(game: String) -> int:
	return int(d.levels.get(game, 1))

## Aggiorna la streak quando si risolve un puzzle. Ritorna true se e' il primo di oggi.
func mark_played() -> bool:
	var t := today()
	var last := int(d.last_day)
	if last == t:
		return false
	var missed := t - last - 1
	if last > 0 and missed > 0 and missed <= int(d.saves):
		d.saves = int(d.saves) - missed
	elif last > 0 and missed > 0:
		d.streak = 0
	d.streak = int(d.streak) + 1
	d.last_day = t
	save()
	return true

func random_food(rare := false) -> String:
	var pool: Array = ["cake","sushi","fish","boba","honey","star"] if rare else FOODS.keys().filter(func(k): return k != "star")
	return pool[randi() % pool.size()]

## Apre un crate: {"foods":[...], "skin":"" oppure id, "duplicate":bool}
func open_crate(kind: String) -> Dictionary:
	var out := {"foods":[], "skin":"", "duplicate":false}
	for i in (3 if kind != "star" else 5):
		out.foods.append(random_food(kind == "star" and i == 0))
	if kind == "star":
		out.foods.append("star")
	if randi() % 100 < ODDS[kind][0]:
		var roll := randi() % 100
		var rarity := 0
		var acc := 0
		for i in 4:
			acc += ODDS[kind][1][i]
			if roll < acc:
				rarity = i
				break
		var pool := SKINS.keys().filter(func(k): return SKINS[k] == rarity)
		var skin: String = pool[randi() % pool.size()]
		out.skin = skin
		if skin in d.skins:
			out.duplicate = true
			out.foods.append(random_food(true))
		else:
			d.skins.append(skin)
	for f in out.foods:
		add_food(f)
	save()
	return out

func daily_games() -> Array:
	var all := ["water","bubble","nuts","hexa","wood","unblock","tile","arrows","sudoku","crowns","sunmoon","nono","trail","pipes","g2048","mines"]
	var r := RandomNumberGenerator.new()
	r.seed = today() * 7919
	var out := []
	while out.size() < 4:
		var g: String = all[r.randi() % all.size()]
		if g not in out:
			out.append(g)
	if int(d.daily_day) != today():
		d.daily_day = today()
		d.daily_done = []
	return out
