class_name Sfx
extends Node
var muted := false; var pl := []; var st := {}; var music := AudioStreamPlayer.new(); var k := 0; var on := false
func _ready() -> void:
	for n in ["jump", "land", "chest", "slap", "freeze", "item", "whoosh", "slip", "safe", "caught", "win", "beat", "emote", "stage", "growl", "roar", "boo", "dash", "boing", "bonk", "crack", "warn", "step"]: st[n] = load("res://art/sfx/%s.wav" % n)
	for i in 14: var p := AudioStreamPlayer.new(); add_child(p); pl.append(p)
	var b: AudioStreamWAV = load("res://art/sfx/bgm.wav"); b.loop_mode = AudioStreamWAV.LOOP_FORWARD; b.loop_begin = 0; b.loop_end = int(b.get_length() * b.mix_rate) - 1; music.stream = b; music.volume_db = -15.0; add_child(music)
func start() -> void: # 브라우저는 첫 입력 뒤에만 소리를 낼 수 있음
	if on: return
	on = true; music.play(); music.stream_paused = muted
func play(n: String, v := 1.0, pitch := 1.0) -> void:
	if muted or not on: return
	var p: AudioStreamPlayer = pl[k]; k = (k + 1) % pl.size(); p.stream = st[n]; p.volume_db = linear_to_db(clampf(v * 0.72, 0.001, 1)); p.pitch_scale = pitch; p.play()
func set_muted(m: bool) -> void: muted = m; music.stream_paused = m
