class_name PetView
extends Control
## Il pet vivo: respira, sbatte gli occhi, salta, mangia, si lascia accarezzare.
var img: TextureRect
var mood := ""
var mood_t := 0.0
var blink_t := 2.0
var hop := 0.0
var clock := 0.0
var rub := 0.0

func _init(px: float) -> void:
	custom_minimum_size = Vector2(px, px)
	size = Vector2(px, px)
	img = TextureRect.new()
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	img.size = size
	add_child(img)

func face(m: String, secs: float) -> void:
	mood = m
	mood_t = secs

func jump() -> void:
	hop = 0.45

func love() -> void:
	face("joy", 1.0)
	jump()
	Snd.play("pet", randf_range(0.9, 1.15))
	Fx.icons(global_position + Vector2(size.x / 2, size.y * 0.3), UI.tex("heart"), 4)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		love()
	elif e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		rub += e.relative.length()
		if rub > 120:
			rub = 0
			love()

func _process(dt: float) -> void:
	clock += dt
	mood_t -= dt
	blink_t -= dt
	if blink_t < -0.14:
		blink_t = randf_range(1.5, 4.0)
		if randf() < 0.15:
			jump()
	var m := mood if mood_t > 0 else ("sad" if S.d.food < 25 or S.d.water < 25 else ("blink" if blink_t < 0 else ""))
	if mood == "eat" and mood_t > 0 and fmod(clock, 0.24) < 0.12:
		m = ""
	img.texture = UI.tex("pet_" + S.d.skin + ("" if m == "" else "_" + m))
	hop = maxf(0.0, hop - dt)
	var y := -sin(hop / 0.45 * PI) * size.y * 0.16
	var k := 1.0 + sin(clock * 2.4) * 0.022
	img.pivot_offset = Vector2(size.x / 2, size.y)
	img.scale = Vector2(2.0 - k, k)
	img.position = Vector2(0, y)
