extends Node3D
## 지렁이 타워 3D 본체. 규칙과 수치는 three.js 버전의 loop()를 그대로 옮긴 것입니다.
var tower := Tower.new(); var world := World.new(); var fx := Fx.new(); var sfx := Sfx.new(); var net := Net.new(); var worm := Worm.new(); var foes: Array[Foe] = [null, Foe.new(1), Foe.new(2)]; var last_fk := 0; var me := Char.new(); var cam := Camera3D.new(); var hud: Hud; var shop: Shop; var dragon: Dragon; var post: ShaderMaterial; var post_r: ColorRect; var post_l := CanvasLayer.new()
# 플레이어
var P := Vector3(6.4, 0, -2.6); var vy := 0.0; var face := PI; var ground := true; var step := 0; var best := 0; var kx := 0.0; var kz := 0.0; var on: Tower.St; var safe := false; var gy := 0.0
# 지렁이
var wi := -12.0; var w_stun := 0.0; var w_delay := 3.0; var w_ds := 0; var w_dst := 6.0; var bananas: Array = []; var frz := 0.0
# 상태
var mode := "shop"; var wallet := 100.0; var inv := {}; var jump_v := D.JB; var speed_t := 0.0; var invis_t := 0.0; var jet_t := 0.0; var riding := false; var hid := false; var nick := ""; var look: Array = []; var own := {}; var X: Array = [0, 0, 0]; var sel := ""
var grace := 0.0; var safe_t := 0.0; var hit_t := 0.0; var zone_seen := 0; var tier := 0; var sec_seen := {}; var last_st := 1; var last_ds := 0; var pc := 0.0; var pa: Variant = null; var col := 0
var acts: Array = []; var act_n := 0; var sl_n := 0; var last_sl := 0; var last_act := {}; var is_host := true; var rem := {}; var ban_m := {}; var em: Variant = null; var em_n := 0; var pres_t := 0.0
# 카메라/입력
var yaw := PI; var pitch := 0.45; var dist := 9.0; var man_t := 0.0; var cpos := Vector3(6.4, 2, -9); var jump_q := false; var danger := 0.0; var beat_t := 0.0; var shake := 0.0; var fov := 60.0; var spin := 0.0; var hx := 0.0; var hz := 0.0; var T := 0.0; var shop_snap := true
# 그래픽 품질: -1 자동, 0 낮음, 1 보통, 2 높음
var q_set := -1; var q := 2; var q_t := 0.0; var q_n := 0; var q_bad := 0; var q_scale := 1.0; var touch := false; var dev: Node; var frozen := false

func _ready() -> void:
	touch = DisplayServer.is_touchscreen_available(); randomize(); _load()
	for n in [world, tower, fx, sfx, net, worm, foes[1], foes[2], me, cam]: add_child(n)
	cam.fov = 60; cam.near = 0.12; cam.far = 1500; cam.current = true
	post_l.layer = 0; add_child(post_l); post_r = ColorRect.new(); post_r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); post_r.mouse_filter = Control.MOUSE_FILTER_IGNORE; post = Art.shader("post"); post_r.material = post; post_l.add_child(post_r)
	apply_look(); me.set_name_label(nick, Color(1, 0.9, 0.45)); me.stepped.connect(func() -> void: if mode == "run": sfx.play("step", 0.35, randf_range(0.85, 1.2)); fx.puff(P + Vector3(0, 0.06, 0), Color(0.95, 0.92, 0.86, 0.4), 1, 0.5, 0.35, 0.3, "p_puff", 0.09))
	var ui := CanvasLayer.new(); ui.layer = 5; add_child(ui); hud = Hud.new(); hud.g = self; ui.add_child(hud); shop = Shop.new(); shop.g = self; ui.add_child(shop)
	get_window().size_changed.connect(_resize); _resize(); set_quality(q_set); _connect(); shop.open("")
	world.tick(0, 0, P, cpos, true)
	if OS.is_debug_build() and ResourceLoader.exists("res://dev/dev.gd"): dev = load("res://dev/dev.gd").new(); dev.set("g", self); add_child(dev)
func _connect() -> void:
	var u := ""
	if OS.has_feature("web"): u = str(JavaScriptBridge.eval("(location.protocol=='https:'?'wss://':'ws://')+location.host+'/ws'"))
	for a in OS.get_cmdline_user_args(): if a.begins_with("--server="): u = a.substr(9)
	net.start(u)
func _resize() -> void:
	var w := get_window(); var s := DisplayServer.screen_get_scale() if OS.has_feature("web") else 1.0; var css := Vector2(w.size) / s
	w.content_scale_factor = s * clampf(minf(css.x / 1280, css.y / 720), 1.0, 1.8); _scale()
	if shop: shop.layout.call_deferred()
func _scale() -> void:
	var s := DisplayServer.screen_get_scale() if OS.has_feature("web") else 1.0; get_viewport().scaling_3d_scale = clampf([1.0, 1.5, 2.0][q] / s, 0.3, 1.0) * q_scale
func set_quality(v: int) -> void: q_set = v; q = v if v >= 0 else (1 if touch else 2); q_scale = 1.0; q_t = 0; q_n = 0; Store.write("wtg", str(v)); _apply_q()
func _apply_q() -> void:
	var vp := get_viewport(); vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]; world.env.ssao_enabled = q == 2; world.env.glow_enabled = q > 0; post_r.visible = q > 0
	world.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if q > 0 else DirectionalLight3D.SHADOW_ORTHOGONAL; world.sun.directional_shadow_max_distance = [24, 40, 52][q]; RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096][q], true)
	for n in world.grass: n.visible = q > 0
	world.amb_fx.visible = q > 0; _scale()

# ---------- 저장 ----------
func _load() -> void:
	var d: Variant = Store.read_json("wt")
	if typeof(d) == TYPE_DICTIONARY: wallet = clampf(D.num(d, "w", 100), 0, D.MAX_WALLET); jump_v = D.num(d, "j", D.JB); hid = D.num(d, "h") > 0
	jump_v = clampf(jump_v, D.JB, D.JB + D.JMAX * D.JS); nick = Store.read("wtn").left(10); if nick == "": nick = "플레이어%d" % randi_range(100, 999)
	look = [randi() % 4, randi() % 5, randi() % 4, randi() % 10, randi() % 8, 0]; col = randi() % 6; var l := D.ints(Store.read_json("wtl"), D.LOOKN); if l.size(): look = l
	var c: Variant = Store.read_json("wtc")
	if typeof(c) == TYPE_DICTIONARY:
		if typeof(c.get("o")) == TYPE_ARRAY:
			for v in c.o:
				if typeof(v) == TYPE_STRING: own[v] = true
		var x := D.ints(c.get("x"), D.XN)
		if x.size(): X = x
	if not owns("a", look[5]): look[5] = 0
	for i in 3:
		if not owns("btp"[i], X[i]): X[i] = 0
	sfx.muted = Store.read("wtm") == "1"; var qs := Store.read("wtg"); q_set = clampi(int(qs), -1, 2) if qs != "" else -1
func save() -> void: Store.write("wt", JSON.stringify({"w": int(wallet), "j": jump_v, "h": 1 if hid else 0}))
func save_cos() -> void: Store.write("wtc", JSON.stringify({"o": own.keys(), "x": X}))
func owns(c: String, v: int) -> bool: return v == 0 or (c == "a" and v < D.FREEACC) or own.has(c + str(v))
func boot_lv() -> int: return roundi((jump_v - D.JB) / D.JS)
func set_nick(t: String) -> void:
	nick = t.strip_edges().left(10)
	if nick == "": nick = "플레이어"
	Store.write("wtn", nick); me.set_name_label(nick, Color(1, 0.9, 0.45))
func apply_look() -> void: me.build(look, X[0]); me.set_pet(X[2], self)
func set_look(l: Array) -> void:
	if not owns("a", l[5]): return
	look = l; Store.write("wtl", JSON.stringify(l)); apply_look()
func worn(c: String, v: int) -> bool: return look[5] == v if c == "a" else X["btp".find(c)] == v
func wear(c: String, v: int) -> void:
	if c == "a": var l := look.duplicate(); l[5] = v; set_look(l); return
	X["btp".find(c)] = v; save_cos(); apply_look()

# ---------- 아이템 ----------
func usable() -> Array: return D.ITEM_IDS.filter(func(i: String) -> bool: return inv.has(i) and i != "totem")
func give(id: String) -> void: inv[id] = inv.get(id, 0) + 1
func fix_sel() -> void:
	if not inv.has(sel) or sel == "totem":
		var u := usable(); sel = u[0] if u.size() else ""
func sel_item(id: String) -> void:
	if not inv.has(id) or id == "totem": return
	sel = id; sfx.play("emote"); hud.show_sel()
func cycle(d: int) -> void:
	var u := usable()
	if u.is_empty(): hud.note("아이템이 없어요 · 상점에서 사세요"); return
	sel_item(u[posmod(u.find(sel) + d, u.size())])
func wpos() -> Vector3: return tower.pos(wi)
func in_safe() -> bool: return safe and absf(P.y - tower.pos(step).y) < 2.5
func use_item(id: String) -> void:
	if mode != "run" or not inv.has(id): return
	var ok := true; var w := wpos()
	match id:
		"slap":
			if w.distance_to(P) < 7: do_act("slap"); safe_t = 1; hud.toast("짝!", "it_slap"); fx.puff(w + Vector3(0, 1.2, 0), Color(1, 0.9, 0.5), 10, 3, 0.5, 2, "p_star", 0.3); fx.ring(w + Vector3(0, 1, 0), Color(1, 0.9, 0.6), 0.5); shake = 0.35
			else: ok = false; hud.toast("너무 멀어요", "it_slap")
		"speed": speed_t = 15; fx.ring(P + Vector3(0, 0.6, 0), Color(0.4, 1, 0.6), 0.4)
		"banana":
			if step in bananas or bananas.size() >= 8: ok = false; hud.toast("여기엔 못 깔아요", "it_banana")
			else: do_act("banana", step); hud.toast("바나나 설치", "it_banana")
		"freeze": do_act("freeze"); hud.toast("꽁꽁!", "it_freeze"); fx.puff(w + Vector3(0, 1, 0), Color(0.7, 0.92, 1), 18, 2.5, 0.8, 2, "p_star", 0.28); fx.ring(w + Vector3(0, 1, 0), Color(0.6, 0.9, 1), 0.6)
		"grapple":
			fx.puff(P + Vector3(0, 0.8, 0), Color(0.8, 0.9, 1), 10, 2, 0.5, 5, "p_star", 0.25); var s := tower.safe_step(mini(D.N, step + 100)); P = tower.pos(s) + Vector3(0, 0.6, 0); vy = 0; step = s; best = maxi(best, s); fx.ring(P, Color(0.7, 0.9, 1))
		"invis": invis_t = 10; hud.toast("투명화!", "it_invis")
		"jet": jet_t = 5; hud.toast("제트팩 발사!", "it_jet")
		"dragon":
			if riding: ok = false; hud.toast("이미 드래곤을 타고 있어요", "it_dragon")
			else: riding = true; vy = 8; ground = false; hud.toast("드래곤 탑승! 점프를 꾹 누르면 올라가요", "it_dragon"); fx.puff(P, Color(0.4, 1, 0.6), 20, 4, 0.8, 3)
	if ok:
		inv[id] -= 1; if inv[id] <= 0: inv.erase(id)
		sfx.play({"slap": "slap", "freeze": "freeze", "grapple": "whoosh", "jet": "whoosh", "dragon": "stage"}.get(id, "item"))
	fix_sel()
func do_act(k: String, i := 0) -> void:
	if is_host: apply_act(k, i); return
	act_n += 1; acts.append([act_n, k, i]); if acts.size() > 6: acts.pop_front()
func apply_act(k: String, i: Variant) -> void:
	match k:
		"slap": wi -= 14; w_stun = maxf(w_stun, 1.5)
		"freeze": w_stun = maxf(w_stun, 6)
		"pet": if D.is_int(i) and i >= 1 and i <= 6: w_stun = maxf(w_stun, i * 0.5)
		"totem": wi = maxf(-12, wi - 20)
		"banana": if D.is_int(i) and i >= 0 and i <= D.N and bananas.size() < 8 and not int(i) in bananas: bananas.append(int(i))
func to_shop(msg: String) -> void:
	mode = "shop"; riding = false; save(); P = Vector3(6.4, 0, -2.6); face = PI; vy = 0; ground = true; kx = 0; kz = 0; safe = false; spin = 0; shop_snap = true; me.set_ghost(0); hud.release(); shop.open(msg)
func go() -> void:
	sfx.start(); sec_seen = {}; hit_t = 0; kx = 0; kz = 0; tower.reset(); mode = "run"; riding = false; shop.hide_shop(); zone_seen = 0; tier = 0; yaw = PI; pitch = 0.45; man_t = 0; face = 0; safe = false; P = Vector3(6, 0, -2); vy = 0; step = 0; best = 0; grace = 3; safe_t = 0; speed_t = 0; invis_t = 0; jet_t = 0; cam.h_offset = 0; cam.v_offset = 0; fix_sel()
	cpos = P + Vector3(0, 6, -9); hud.big(D.ZONE[0], "먹보가 곧 쫓아와요. 위로 달려요!"); sfx.play("item")
func earn(v: float) -> void: wallet = minf(D.MAX_WALLET, wallet + v)
func emote(k: int) -> void: sfx.start(); em_n += 1; em = [k, em_n]; me.bubble(k); sfx.play("emote")
func buy(price: int) -> bool:
	if wallet < price: return false
	sfx.start(); wallet -= price; save(); return true

func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo or mode != "run": return
	sfx.start(); var c: int = e.physical_keycode if e.physical_keycode else e.keycode
	match c:
		KEY_SPACE: jump_q = true
		KEY_Q: cycle(-1)
		KEY_E: cycle(1)
		KEY_F:
			if sel != "": use_item(sel)
			else: hud.note("선택된 아이템이 없어요")
		_:
			if c < KEY_1 or c > KEY_9: return
			var k := c - KEY_1; var u := usable()
			if e.shift_pressed:
				if k < 6: emote(k)
			elif k < u.size():
				if u[k] == sel: use_item(sel)
				else: sel_item(u[k])
func key(a: int, b: int) -> bool: return Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b)

# ---------- 매 프레임 ----------
## 불러오기 화면 뒤에서 구역마다 한 장면씩 미리 그려 둠. 처음 보는 재질 때문에 플레이 중에 멈칫하지 않게 함
const WARM := [4, 30, 64, 118, 300, 520, 706, 926, 1010, 1100, 1300]
var warm := 0
func _warm() -> bool:
	if warm > WARM.size() or dev: return false
	if warm == WARM.size():
		warm += 1; dragon.visible = false; worm.visible = false; foes[1].visible = false; foes[2].visible = false; wi = -12; me.set_ghost(0); fx.clear(); shop_snap = true; world.tick(0, 0, P, cpos, true)
		if OS.has_feature("web"): JavaScriptBridge.eval("window.wtReady&&window.wtReady()")
		return false
	var s: int = WARM[warm]; var p := tower.pos(s) + Vector3(0, 0.1, 0); var q := tower.pos(s + 5); var b := (p - q); b.y = 0; b = b.normalized(); warm += 1; T += 0.02
	if not dragon: dragon = Dragon.new(); add_child(dragon)
	dragon.visible = true; dragon.tick(T, q + Vector3(0, 3, 0), 0, 0); wi = s + 3; worm.visible = true; worm.tick(0.02, T, wpos(), p, 1 + warm % 3, 0, warm % 2 == 0, false, 0.5)
	for k in [1, 2]: foes[k].visible = true; foes[k].tick(0.02, T, wpos() + b * (k * 2.0), p, warm % 3, warm % 2 == 0, warm % 4 == 0, 0.5)
	me.position = p; me.set_ghost(0.6 if warm % 2 else 0.0); me.animate(0.02, T, 3, true, 0, 0)
	for k in ["p_puff", "p_star", "p_glow", "p_heart"]: fx.puff(p + Vector3(0, 1, 0), Color.WHITE, 2, 1, 0.5, 1, k, 0.2)
	fx.ring(p, Color.WHITE, 0.4); fx.tick(0.02); cam.fov = 70; cam.position = p + b * 9 + Vector3(0, 5, 0); cam.look_at(p + Vector3(0, 1, 0)); tower.tick(0.02, T, cam.position.y, func(_v: Tower.St) -> void: pass); world.tick(0.02, T, p, cam.position, true); return true
func _process(d: float) -> void:
	if _warm(): return
	var dt := minf(d, 0.05); T += dt; _auto_q(d)
	if frozen: dt = 0.0001
	if mode == "run": _run(dt)
	var spd := Vector2(P.x - hx, P.z - hz).length() / maxf(dt, 0.001); hx = P.x; hz = P.z; var sv := spd if spd < 20 else 0.0
	me.position = P + Vector3(0, -0.10 if riding and mode == "run" else 0.0, 0); me.rotation.y = face + spin
	me.animate(dt, T, sv if ground else 0.0, ground, vy, 1 if riding and mode == "run" else 2 if mode == "shop" else 0)
	me.set_ghost(0.62 if invis_t > 0 and mode == "run" else 0.0); me.blob(gy, not ground and gy > -1e6 and mode == "run"); me.name_l.visible = mode == "run"
	if riding and mode == "run":
		if not dragon: dragon = Dragon.new(); add_child(dragon)
		dragon.visible = true; dragon.tick(T, P, face, vy)
	elif dragon: dragon.visible = false
	if me.pet: me.pet.tick(P, face + (0.0 if mode == "run" else -0.9), dt, T, true); _pet_attack(dt)
	if mode == "run": _trail(me, X[1], P, sv, dt)
	_worm_ai(dt); _worm_vis(dt); _presence(dt); _remotes(dt)
	tower.tick(dt, T, cam.position.y, func(v: Tower.St) -> void: if mode == "run" and absf(P.y - v.y) < 6: sfx.play("crack"); fx.puff(Vector3(v.x, v.y - 0.2, v.z), Color(1, 0.55, 0.85), 8, 2, 0.6, 0.6, "p_star", 0.22))
	fx.tick(dt); _camera(dt, spd); world.tick(dt, T, P if mode == "run" else Vector3(P.x, 0, P.z), cam.position, false); _post(dt); hud.tick(dt)

func _auto_q(d: float) -> void:
	if q_set >= 0 or T < 3 or dev: return
	if d > 0.15: return # 잠깐 멈칫한 것은 성능으로 치지 않음
	q_t += d; q_n += 1
	if q_t < 3.0: return
	var f := q_n / q_t; q_t = 0; q_n = 0
	q_bad = q_bad + 1 if f < 42 else 0
	if q_bad >= 2:
		q_bad = 0
		if q > 0: q -= 1; _apply_q()
		elif q_scale > 0.6: q_scale -= 0.2; _scale()

func _run(dt: float) -> void:
	var ix: float = hud.stick.x; var iz: float = -hud.stick.y
	if key(KEY_W, KEY_UP): iz += 1
	if key(KEY_S, KEY_DOWN): iz -= 1
	if key(KEY_D, KEY_RIGHT): ix += 1
	if key(KEY_A, KEY_LEFT): ix -= 1
	var l := Vector2(ix, iz).length(); var sp := 16.0 if riding else 8.0 if speed_t > 0 else 5.2; var mv := Vector2.ZERO
	if l > 0.05: var n := minf(l, 1) / l; ix *= n; iz *= n; mv = Vector2(-sin(yaw) * iz + cos(yaw) * ix, -cos(yaw) * iz - sin(yaw) * ix) * sp; face = atan2(mv.x, mv.y)
	if jump_q and ground: vy = jump_v; ground = false; sfx.play("jump"); fx.puff(P + Vector3(0, 0.1, 0), Color(0.96, 0.93, 0.88, 0.8), 6, 1.6, 0.4, 0.5)
	jump_q = false; speed_t -= dt; invis_t -= dt; if jet_t > 0: jet_t -= dt
	var was := ground; var vy0 := vy; var n := ceili(dt * 60.0 - 0.05); n = maxi(n, 1)
	for i in n: _move(dt / n, mv)
	if not was and ground and vy0 < -9: fx.puff(P + Vector3(0, 0.1, 0), Color(0.96, 0.93, 0.88, 0.85), 12, 3.2, 0.55, 0.6); fx.ring(P + Vector3(0, 0.15, 0), Color(1, 1, 1, 0.4), 0.25, 0.3, 4); sfx.play("land"); shake = maxf(shake, 0.12)
	if riding and not ground: step = clampi(roundi(P.y / D.SH), 0, D.N)
	if jet_t > 0:
		for i in 2: fx.add("p_glow", P + Vector3(-sin(face) * 0.28, 0.7, -cos(face) * 0.28), Vector3(randf() - 0.5, -5 - randf() * 2, randf() - 0.5), Color(1, 0.7, 0.25) if randf() < 0.5 else Color(1, 0.35, 0.12), 0.35, 0.16)
	# 오비
	if ground and on:
		if on.isvan and on.van == 0: on.van = 1; on.vt = maxf(0.28, 0.6 - 0.08 * D.zone_of(on.n)); sfx.play("warn")
		if on.pad: vy = 21; ground = false; kx = on.ax * 6; kz = on.az * 6; sfx.play("boing"); fx.puff(P + Vector3(0, 0.1, 0), Color(1, 0.65, 0.25), 12, 2.5, 0.5, 3, "p_star", 0.26); fx.ring(P + Vector3(0, 0.3, 0), Color(1, 0.7, 0.3), 0.5)
	hit_t -= dt
	for b in tower.bars:
		if hit_t > 0: break
		if absf(P.y - b.y) > 2: continue
		var dx := P.x - b.x; var dz := P.z - b.z; var al := dx * cos(b.a) - dz * sin(b.a); var pe := dx * sin(b.a) + dz * cos(b.a)
		if absf(al) < 2.35 and absf(pe) < 0.42 and P.y < b.y + 0.7 and P.y > b.y - 0.4:
			var sg := -signf(b.w * al); if sg == 0: sg = 1
			var nx := b.dz; var nz := -b.dx; var side := signf(sin(b.a) * sg * nx + cos(b.a) * sg * nz); if side == 0: side = 1
			kx = nx * side * 9; kz = nz * side * 9; vy = 7; ground = false; hit_t = 0.6; sfx.play("bonk"); fx.puff(P + Vector3(0, 0.8, 0), Color(1, 0.95, 0.7), 8, 2.5, 0.4, 1.5, "p_star", 0.3); shake = 0.45; break
	var z := D.zone_of(best); if z > tier: tier = z; sfx.play("stage"); hud.big(D.ZONE[z], ["", "", "", "", "", "설인 꽁꽁이가 기다리고 있어요", "유령왕 부우가 기다리고 있어요"][z] if z > 4 else "계단이 좁아지고 더 빨라져요")
	var k := step / 21; if Tower.sec(k) != "" and not sec_seen.has(k) and step % 21 >= 2: sec_seen[k] = true; hud.toast(D.OBN[Tower.sec(k)], "up" if Tower.sec(k) in ["lift", "pad"] else "sparkle")
	if P.y < tower.pos(step).y - 14: var rs := tower.safe_step(step); step = rs; P = tower.pos(rs) + Vector3(0, 0.6, 0); vy = 0; kx = 0; kz = 0; safe = false; cpos = P + Vector3(sin(yaw) * 9, 5, cos(yaw) * 9); fx.ring(P, Color(0.8, 0.9, 1))
	grace -= dt; safe_t -= dt; if riding: safe_t = 1
	var w := wpos(); var vs := _vs()
	if grace <= 0 and safe_t <= 0 and Vector3(w.x - P.x, w.y + 0.7 * vs - (P.y + 0.4), w.z - P.z).length() < 1.6 * sqrt(vs) and w_stun <= 0 and w_delay <= 0 and not in_safe():
		if inv.has("totem"):
			inv.totem -= 1; if inv.totem <= 0: inv.erase("totem")
			do_act("totem"); safe_t = 1.5; hud.toast("토템이 살려줬어요!", "it_totem"); sfx.play("safe"); fx.puff(P + Vector3(0, 1, 0), Color(0.4, 1, 0.6), 24, 3.5, 0.9, 3, "p_star", 0.32); fx.ring(P + Vector3(0, 1, 0), Color(0.4, 1, 0.6), 0.6); shake = 0.4
		else: sfx.play("caught"); to_shop("잡혔다! 상점으로 돌아왔어요"); return
	if in_safe() and zone_seen != step: zone_seen = step; sfx.play("safe"); hud.toast("세이프존! 추격자가 못 들어와요", "shield"); fx.ring(P + Vector3(0, 0.3, 0), Color(0.35, 1, 0.6), 0.7)
	for c in tower.chests:
		if not safe or c.open or absf(P.y - c.y) >= 2 or Vector2(P.x - c.x, P.z - c.z).length() >= 1.8: continue
		c.open = true; c.gem.visible = false; c.beam.visible = false; var m: float = 5000 * c.k * [1.0, 1.2, 1.5, 2.0][c.tr]; earn(m); var cp := Vector3(c.x, c.y + 1, c.z)
		fx.puff(cp, Color(1, 0.85, 0.35), 24, 2.6, 0.9, 5, "p_star", 0.26); fx.puff(cp, D.col(D.CHC[c.tr]), 12, 1.8, 0.9, 4, "p_glow", 0.2); fx.ring(cp, Color(1, 0.85, 0.4), 0.6); sfx.play("chest")
		var got := []
		for i in (2 if c.tr == 3 else 1): var it := D.roll_item(); give(it); got.append(D.ITEMS[it][0])
		fix_sel(); hud.toast("%s 상자! +$%s · %s" % [D.CHN[c.tr], D.money(m), ", ".join(got)], "it_box")
	for u in tower.luckies:
		if u.got or absf(P.y + 1 - u.y) >= 1.4 or Vector2(P.x - u.x, P.z - u.z).length() >= 1.1: continue
		u.got = true; u.t = 0; fx.puff(Vector3(u.x, u.y, u.z), Color(1, 0.82, 0.3), 16, 2.4, 0.6, 2.5, "p_star", 0.28); fx.ring(Vector3(u.x, u.y, u.z), Color(1, 0.85, 0.4), 0.4); sfx.play("item")
		if randf() < 0.2: var m := 500 + randi() % 4 * 500; earn(m); hud.toast("랜덤 블록! +$" + D.money(m), "coin")
		else: var it := D.roll_item(); give(it); fix_sel(); hud.toast("랜덤 아이템: %s!" % D.ITEMS[it][0], "it_" + it)
	if not hid and wallet >= D.HIDP: hid = true; save(); hud.toast("숨겨진 상점이 열렸어요! 상점에서 확인해요", "question")
	var dw := w.distance_to(P); var live := w_delay <= 0 and w_stun <= 0 and not in_safe() and grace <= 0; var tgt := clampf(1 - (dw - 2) / 14, 0, 1) if live else 0.0; danger += (tgt - danger) * minf(1, dt * 4); beat_t -= dt
	if danger > 0.08 and beat_t <= 0: sfx.play("beat", 0.4 + danger * 0.6); beat_t = 1.05 - danger * 0.68
	var gp := tower.pts[D.N]
	if riding and P.y >= gp.y - 0.5 and Vector2(P.x - gp.x, P.z - gp.z).length() < 5: best = D.N; _win("드래곤과 함께 꼭대기 클리어!")
	elif best >= D.N and ground: _win("꼭대기 클리어!")
func _win(t: String) -> void: earn(D.TOPP); sfx.play("win"); to_shop("%s +$%s" % [t, D.money(D.TOPP)]); for i in 5: fx.puff(P + Vector3(randf_range(-2, 2), 2.5, randf_range(-1, 1)), Color.from_hsv(randf(), 0.6, 1), 14, 3, 1.6, 4, "p_star", 0.3)

func _move(dt: float, mv: Vector2) -> void:
	P.x += (mv.x + kx) * dt; P.z += (mv.y + kz) * dt
	if kx != 0 or kz != 0:
		var f := maxf(0, 1 - dt * (8.0 if ground else 0.6)); kx *= f; kz *= f
		if absf(kx) + absf(kz) < 0.05: kx = 0; kz = 0
	if jet_t > 0: vy = maxf(vy, 9)
	if riding: var up: bool = Input.is_physical_key_pressed(KEY_SPACE) or hud.jump_held; var dn := Input.is_physical_key_pressed(KEY_SHIFT); vy += ((11.0 if up else -11.0 if dn else -2.0) - vy) * minf(1, dt * 6)
	else: vy -= 32 * dt
	P.y += vy * dt; ground = false; on = null; var bs := _under(0.7, P.y - 0.001)
	gy = -1e9
	if vy <= 0:
		var by := -1e9; var bi := -1
		if P.x * P.x + P.z * P.z < 256: by = 0; bi = 0
		if bs and bs.y > by: by = bs.y; bi = bs.n
		else: bs = null
		if bi >= 0 and P.y <= by + 0.001:
			P.y = by; vy = 0; ground = true; on = bs; safe = bs != null and bs.safe and bi > 0
			if bi > 0: step = bi
			elif P.y < 0.2: step = 0
			if bi > best: wallet = minf(D.MAX_WALLET, wallet + (bi - best) * (20 + 10 * D.zone_of(bi))); best = bi
	if not ground:
		var u := _under(0.7, P.y - 9); if u: gy = u.y
		elif P.x * P.x + P.z * P.z < 256 and P.y < 9: gy = 0
## 발밑에서 가장 높은 판. 높이 칸으로 나눠 필요한 칸만 봄
func _under(top: float, low: float) -> Tower.St:
	var hi := P.y + top; var r: Tower.St = null; var by := low
	for l in tower.lifts: if l.s.y <= hi and l.s.y > by and _in(l.s): r = l.s; by = l.s.y
	var i := mini(D.N, floori(hi / D.SH))
	while i > 0 and i * D.SH > by:
		for s: Tower.St in tower.rows[i]: if not s.off and _in(s): return s
		i -= 1
	return r
func _in(s: Tower.St) -> bool: var dx := P.x - s.x; var dz := P.z - s.z; return absf(dx * s.ax + dz * s.az) < s.ha and absf(-dx * s.az + dz * s.ax) < s.hp

func _pet_attack(dt: float) -> void:
	var k: int = X[2]; if not k or mode != "run": pa = null; return
	pc -= dt; var w := wpos() + Vector3(0, 0.7 * _vs(), 0); var r := me.pet
	if pa == null:
		if pc <= 0 and w_stun <= 0 and w_delay <= 0 and w.distance_to(P) < 12: pa = [0.0, r.position]
		return
	pa[0] += dt; var u := minf(1, pa[0] / 0.35); r.p = pa[1].lerp(w, u) + Vector3(0, sin(u * PI) * 0.6, 0); r.position = r.p; r.ry = atan2(w.x - pa[1].x, w.z - pa[1].z); r.rotation.y = r.ry
	if u >= 1: pa = null; pc = D.PET_CD; do_act("pet", k); fx.puff(w + Vector3(0, 0.3, 0), Color(1, 0.88, 0.4), 14, 2.6, 0.6, 2.5, "p_star", 0.3); fx.ring(w, Color(1, 0.9, 0.5), 0.5); sfx.play("slap"); hud.toast("펫 공격! %s %.1f초 기절" % [D.FOE[D.foe_of(wi)][0], k * 0.5], "paw")
func _trail(o: Char, k: int, p: Vector3, sp: float, dt: float) -> void:
	if not k or sp < 1.2: return
	o.td += sp * dt; if o.td < 0.5: return
	o.td = 0; var q := p + Vector3(0, 0.15, 0)
	match k:
		1: fx.puff(q, [Color(1, 0.96, 0.6), Color.WHITE][randi() % 2], 2, 0.4, 0.9, 1.2, "p_star", 0.17)
		2: fx.puff(q, [Color(1, 0.35, 0.55), Color(1, 0.6, 0.75)][randi() % 2], 1, 0.35, 0.95, 0.9, "p_heart", 0.12)
		3: fx.puff(q, [Color(1, 0.55, 0.12), Color(1, 0.25, 0.1), Color(1, 0.82, 0.25)][randi() % 3], 3, 0.35, 0.5, 2.2, "p_glow", 0.16)
		4: fx.puff(q, Color.from_hsv(fmod(T * 0.35, 1), 0.75, 1), 2, 0.3, 0.9, 0.7, "p_glow", 0.17)

func _vs() -> float: return worm.vs if D.foe_of(wi) == 0 else 1.45
func _stage() -> int: return 3 if wi >= D.N1 * 2 / 3.0 else 2 if wi >= D.N1 / 3.0 else 1
func _worm_ai(dt: float) -> void:
	var live := []; var cands := []
	for k in net.peers:
		if k == net.me: continue
		var d: Dictionary = net.peers[k]; if not D.has_num(d, "x"): continue
		live.append(k); if D.num(d, "v", 1) != 0: cands.append(k)
	if net.me != "": cands.append(net.me)
	cands.sort(); var host: String = cands[0] if cands.size() else ""; is_host = net.me == "" or host == net.me
	for k in live: # 다른 사람이 지렁이에게 한 행동
		var a: Variant = net.peers[k].get("a"); var good := []; var top := 0.0
		if typeof(a) != TYPE_ARRAY: continue
		for e in a:
			if typeof(e) == TYPE_ARRAY and e.size() > 1 and D.is_int(e[0]): good.append(e); top = maxf(top, e[0])
		if not last_act.has(k): last_act[k] = top; continue
		if is_host:
			for e in good:
				if e[0] > last_act[k]: apply_act(str(e[1]), e[2] if e.size() > 2 else 0)
		last_act[k] = maxf(last_act[k], top)
	if is_host:
		var run := []
		if mode == "run": run.append([step, best, in_safe(), invis_t > 0, grace > 0])
		for k in live: var d: Dictionary = net.peers[k]; if D.num(d, "r") == 1 and D.has_num(d, "s"): run.append([D.num(d, "s"), D.num(d, "b"), D.num(d, "sf") == 1, D.num(d, "iv") == 1, D.num(d, "g") == 1])
		if run.is_empty(): wi = -12; w_delay = 3; w_stun = 0; bananas = []
		elif w_delay > 0: w_delay -= dt
		elif w_stun > 0: w_stun -= dt
		else:
			var bt := 0.0; var bd := 1e9; var br: Array = []
			for r in run:
				if r[4]: continue
				var t: float = r[0] - 6 if r[2] else r[0]; var dd := absf(t - wi)
				if dd < bd: bd = dd; bt = t; br = r
			if br.size() and bd > 0.3: var v: float = (6.6 + minf(br[1] * 0.025, 4)) * (0.15 if br[3] else 1.0) * [1.0, 1.0, 1.12, 1.25][_stage()] * (1 + 0.07 * minf(4, D.zone_of(wi))) * (0.1 if w_ds == 1 else 2.1 if w_ds == 2 else 1.0); wi += signf(bt - wi) * minf(bd, v * dt)
		if run.is_empty() or _stage() < 3 or w_stun > 0 or w_delay > 0: w_ds = 0; w_dst = maxf(w_dst, 3)
		else:
			w_dst -= dt
			if w_dst <= 0:
				if w_ds == 0: w_ds = 1; w_dst = 1
				elif w_ds == 1: w_ds = 2; w_dst = 1.4
				else: w_ds = 0; w_dst = 6 + randf() * 3
		for i in bananas:
			if absf(wi - i) < 0.8: w_stun = 4; bananas.erase(i); sl_n += 1; break
	elif net.peers.has(host):
		var hw: Variant = net.peers[host].get("hw")
		if typeof(hw) == TYPE_DICTIONARY and D.has_num(hw, "i"):
			var hi := clampf(D.num(hw, "i"), -1000, D.N); wi = hi if absf(hi - wi) > 30 else wi + (hi - wi) * minf(1, dt * 10); w_stun = D.num(hw, "s"); w_delay = D.num(hw, "d"); var ds := D.num(hw, "ds"); w_ds = int(ds) if ds == 1 or ds == 2 else 0
			bananas = []
			if typeof(hw.get("b")) == TYPE_ARRAY:
				for i in hw.b.slice(0, 8):
					if D.is_int(i): bananas.append(clampi(int(i), 0, D.N))
			sl_n = int(D.num(hw, "sl"))
	if sl_n > last_sl and mode == "run": hud.toast("%s 미끄러졌다!" % D.FOE[D.foe_of(wi)][1], "it_banana"); sfx.play("slip")
	last_sl = sl_n
	for i in ban_m.keys():
		if not i in bananas: ban_m[i].queue_free(); ban_m.erase(i)
	for i in bananas:
		if ban_m.has(i): continue
		var b := Art.inst("banana", Art.skin(Color.WHITE, {"rough": 0.45, "rim": 0.7}), self, tower.pos(i)); b.rotation.y = i * 1.3; b.scale = Vector3.ONE * 1.3; ban_m[i] = b
func _worm_vis(dt: float) -> void:
	var w := wpos(); var tg := P; var td := w.distance_to(P) if mode == "run" else 1e9
	for k in rem:
		var dd: float = rem[k].position.distance_to(w)
		if rem[k].visible and dd < td: td = dd; tg = rem[k].position
	if td > 1e8: tg = w + Vector3(0, 0, 1)
	var st := _stage(); var fk := D.foe_of(wi); var sn := w_stun > 0 and w_delay <= 0; var near := clampf(1 - (td - 2) / 10, 0, 1); var vis := wi > -11.9 or mode == "run"
	if fk == 0: worm.tick(dt, T, w, tg, st, w_ds, sn, sn, near)
	else: foes[fk].tick(dt, T, w, tg, w_ds, sn, sn, near)
	worm.visible = vis and fk == 0
	for k in [1, 2]: foes[k].visible = vis and fk == k
	if fk != last_fk: # 추격자가 바뀜
		fx.puff(w + Vector3(0, 1, 0), [Color(1, 0.7, 0.8), Color(0.9, 0.97, 1), Color(0.4, 1, 0.55)][fk], 26, 4, 0.9, 2.5, "p_puff", 0.4); fx.ring(w + Vector3(0, 1, 0), [Color(1, 0.6, 0.7), Color(0.6, 0.9, 1), Color(0.4, 1, 0.55)][fk], 0.8)
		if mode == "run" and fk > last_fk: hud.toast(D.FOE[fk][3], D.FOE[fk][2]); sfx.play(["growl", "roar", "boo"][fk]); shake = 0.5
		last_fk = fk
	if w_ds == 2 and randf() < 0.5:
		if fk == 0: fx.puff(worm.seg[4], Color(1, 0.4, 0.2, 0.7), 1, 1, 0.5, 0.8, "p_glow", 0.35)
		else: fx.puff(w + Vector3(0, 0.5, 0), Color(0.95, 0.98, 1, 0.8) if fk == 1 else Color(0.3, 1, 0.45, 0.7), 2, 1.2, 0.6, 0.9, "p_puff" if fk == 1 else "p_glow", 0.3)
	if mode == "run":
		if st > last_st and fk == 0: sfx.play("stage"); hud.toast("보스 먹보 등장! 돌진을 조심해요" if st == 3 else "먹보가 더 커지고 빨라졌다! (2단계)", "worm"); shake = 0.5
		if w_ds != last_ds and w_ds == 1: hud.toast(D.FOE[fk][4], D.FOE[fk][2]); sfx.play(["growl", "roar", "boo"][fk]); shake = 0.25
		elif w_ds != last_ds and w_ds == 2: sfx.play("dash"); shake = 0.4
	last_st = st; last_ds = w_ds

func _presence(dt: float) -> void:
	pres_t += dt; if pres_t <= 0.066: return
	pres_t = 0
	net.send({"x": snappedf(P.x, 0.01), "y": snappedf(P.y, 0.01), "z": snappedf(P.z, 0.01), "f": snappedf(face, 0.01), "n": nick, "c": col, "em": em, "L": look, "X": X, "r": 1 if mode == "run" else 0, "s": step, "b": best, "sf": 1 if in_safe() else 0, "iv": 1 if invis_t > 0 else 0, "g": 1 if grace > 0 else 0, "v": 1, "a": acts, "dr": 1 if riding else 0,
		"hw": {"i": snappedf(wi, 0.01), "s": snappedf(maxf(0, w_stun), 0.01), "d": snappedf(maxf(0, w_delay), 0.01), "b": bananas, "sl": sl_n, "ds": w_ds} if is_host else null})
func _remotes(dt: float) -> void:
	for k in net.peers:
		if k == net.me: continue
		var d: Dictionary = net.peers[k]; if not D.has_num(d, "x") or not D.has_num(d, "z"): continue
		var lk := D.ints(d.get("L"), D.LOOKN); if lk.is_empty(): lk = [1, 0, 1, absi(int(D.num(d, "c"))) % 10, 0, 0]
		var x := D.ints(d.get("X"), D.XN); if x.is_empty(): x = [0, 0, 0]
		var nm := str(d.get("n", "플레이어")).left(10); var tp := Vector3(D.num(d, "x"), D.num(d, "y"), D.num(d, "z")); var e: Variant = d.get("em"); var ek := -1; var en := 0
		if typeof(e) == TYPE_ARRAY and e.size() > 1 and D.is_int(e[0]) and D.is_int(e[1]) and e[0] >= 0 and e[0] < 6: ek = int(e[0]); en = int(e[1])
		var o: Char
		if not rem.has(k): o = Char.new(); add_child(o); o.build(lk, x[0]); o.set_name_label(nm, Color(0.55, 0.86, 1)); o.position = tp; o.set_meta("en", en); o.set_meta("py", tp.y); rem[k] = o
		else:
			o = rem[k]
			if ek >= 0 and en != o.get_meta("en"): o.set_meta("en", en); if D.num(d, "r") == 1: o.bubble(ek)
			if o.look != lk or o.back != x[0]: o.build(lk, x[0])
			if o.name_l.text != nm: o.set_name_label(nm, Color(0.55, 0.86, 1))
		o.visible = D.num(d, "r") == 1; o.set_ghost(0.5 if D.num(d, "iv") == 1 else 0.0)
		if tp.distance_to(o.position) > 12: o.position = tp
		var sp := Vector2(tp.x - o.position.x, tp.z - o.position.z).length() / maxf(dt, 0.001); o.position = o.position.lerp(tp, minf(1, dt * 12)); o.rotation.y = D.num(d, "f"); sp = minf(sp * minf(1, dt * 12), 12)
		var vv := (tp.y - float(o.get_meta("py"))) / maxf(dt, 0.001); var av := lerpf(o.get_meta("av", 0.0), vv, minf(1, dt * 10)); o.set_meta("av", av); o.set_meta("py", tp.y); var fly := _airborne(tp)
		o.animate(dt, T, sp, not fly, clampf(av, -15, 15), 1 if D.num(d, "dr") == 1 else 0); o.set_pet(x[2], self); if o.pet: o.pet.tick(o.position, o.rotation.y, dt, T, o.visible)
		if D.num(d, "dr") == 1 and o.visible:
			if not o.has_meta("dragon"): var g := Dragon.new(); add_child(g); o.set_meta("dragon", g)
			o.get_meta("dragon").visible = true; o.get_meta("dragon").tick(T, o.position, o.rotation.y, av)
		elif o.has_meta("dragon"): o.get_meta("dragon").visible = false
		if o.visible: _trail(o, x[1], o.position, sp, dt)
	for k in rem.keys():
		if net.peers.has(k): continue
		var o: Char = rem[k]; o.set_pet(0, self)
		if o.has_meta("dragon"): o.get_meta("dragon").queue_free()
		o.queue_free(); rem.erase(k); last_act.erase(k)
func _airborne(p: Vector3) -> bool:
	var s := P; P = p; var u := _under(0.15, p.y - 0.12); P = s; return u == null and not (absf(p.y) < 0.1 and Vector2(p.x, p.z).length() < 16)

func _camera(dt: float, spd: float) -> void:
	shake = maxf(0, shake - dt * 1.4)
	if mode == "shop":
		var port: bool = shop.portrait; var ds := 10.0 if port else 5.2; var c := P + Vector3(sin(T * 0.25) * 0.35, 1.75, -ds); cpos = c if shop_snap else cpos.lerp(c, minf(1, dt * 4)); shop_snap = false; cam.position = cpos; cam.fov = 42; cam.look_at(P + Vector3(0, 1.12, 0)); var th := tan(deg_to_rad(21)) * ds; var asp := get_viewport().get_visible_rect().size.aspect()
		cam.h_offset = 0.0 if port else th * asp * shop.shift; cam.v_offset = 0.0 if port else 0.10
		if port: cam.set_frustum(2 * cam.near * tan(deg_to_rad(21)), Vector2(0, -0.45 * cam.near * tan(deg_to_rad(21))), cam.near, cam.far) # 렌즈를 밀어 제목과 상점 사이에 서 있게
		else: cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		danger = maxf(0, danger - dt * 3); return
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE; man_t -= dt
	if man_t <= 0:
		if spd > 0.8 and spd < 20 and hud.stick.y < 0.2 and not key(KEY_S, KEY_DOWN): yaw += wrapf(face + PI - yaw, -PI, PI) * minf(1, dt * 2.2)
		pitch += ((0.9 if jet_t > 0 else 0.42 if ground else 0.5) - pitch) * minf(1, dt * 2)
	dist += (((13.0 if riding else 11.0 if speed_t > 0 else 9.0)) - dist) * minf(1, dt * 3)
	var c := P + Vector3(sin(yaw) * cos(pitch) * dist, 1.6 + sin(pitch) * dist, cos(yaw) * cos(pitch) * dist); cpos = cpos.lerp(c, minf(1, dt * 8)); fov += ((68.0 if speed_t > 0 or jet_t > 0 or riding else 60.0) - fov) * minf(1, dt * 3); cam.fov = fov; cam.position = cpos
	cam.look_at(P + Vector3(0, 1.4, 0)); var s := shake * shake * 0.5; cam.h_offset = sin(T * 61) * s; cam.v_offset = cos(T * 53) * s
func _post(_dt: float) -> void:
	if q == 0: return
	var d := world.sun.global_basis.z; var fw := -cam.global_basis.z; var f := fw.dot(d); var on_s := smoothstep(0.15, 0.6, f) if q == 2 else 0.0
	if f > 0.05: post.set_shader_parameter("sun", cam.unproject_position(cam.position + d * 100) / get_viewport().get_visible_rect().size)
	post.set_shader_parameter("rays", on_s); post.set_shader_parameter("ray_col", world.sun.light_color); post.set_shader_parameter("danger", danger * (0.75 + 0.25 * maxf(0, sin(beat_t * 9))) if mode == "run" else 0.0); post.set_shader_parameter("speed", 1.0 if mode == "run" and (speed_t > 0 or riding or jet_t > 0) else 0.0)
