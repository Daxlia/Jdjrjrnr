extends Node
## Effetti sonori e musica. Autoload "Snd".
var players: Array = []
var music: AudioStreamPlayer
var next := 0

func _ready() -> void:
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	music = AudioStreamPlayer.new()
	var m: AudioStreamWAV = load("res://audio/music.wav")
	m.loop_mode = AudioStreamWAV.LOOP_FORWARD
	m.loop_end = int(m.get_length() * m.mix_rate)
	music.stream = m
	music.volume_db = -14
	add_child(music)
	apply()

func apply() -> void:
	if S.d.get("music", true):
		if not music.playing:
			music.play()
	else:
		music.stop()

func play(n: String, pitch := 1.0) -> void:
	if not S.d.get("sound", true):
		return
	var p: AudioStreamPlayer = players[next]
	next = (next + 1) % players.size()
	p.stream = load("res://audio/%s.wav" % n)
	p.pitch_scale = pitch
	p.play()
