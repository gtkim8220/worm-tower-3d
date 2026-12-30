class_name Hud
extends Control
## 플레이 화면 표시와 터치 입력. 터치는 손가락마다 따로 처리(스틱 + 점프 + 시점 동시에)
var g: Node; var stick := Vector2.ZERO; var jump_held := false; var emo_open := false; var _own := {}; var _tm := ""; var _ti := ""; var _tt := 0.0; var _bt := 0.0; var _b1 := ""; var _b2 := ""; var _nm := ""; var _nt := 0.0; var show_touch := false; var F: Font; var _sb := {}; var ins := Vector4.ZERO; var slots := []; var lb := []; var lbt := 0.0; var wal := 0.0
const GOLD := Color(1, 0.82, 0.3)
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; F = load("res://fonts/NotoSansKR-Bold.otf"); show_touch = g.touch; wal = g.wallet
	if OS.has_feature("web"):
		var v: Variant = JavaScriptBridge.eval("(()=>{const d=document.createElement('div');d.style.cssText='position:fixed;padding:env(safe-area-inset-top,0px) env(safe-area-inset-right,0px) env(safe-area-inset-bottom,0px) env(safe-area-inset-left,0px)';document.body.appendChild(d);const c=getComputedStyle(d),r=[c.paddingTop,c.paddingRight,c.paddingBottom,c.paddingLeft].map(parseFloat).join();d.remove();return r})()")
		var a := str(v).split_floats(",")
		if a.size() == 4: ins = Vector4(a[0], a[1], a[2], a[3])
func small() -> bool: return size.x < 620
func release() -> void: stick = Vector2.ZERO; jump_held = false; _own = {}; emo_open = false
func toast(t: String, i := "") -> void: _tm = t; _ti = i; _tt = 2.0
func big(a: String, b: String) -> void: _b1 = a; _b2 = b; _bt = 3.2
func note(t: String) -> void: _nm = t; _nt = 2.4
func show_sel() -> void:
	if g.sel != "": note("%s — %s (%s)" % [D.ITEMS[g.sel][0], D.ITEMS[g.sel][2], "한 번 더 누르면 사용" if show_touch else "F 또는 같은 숫자 키로 사용 · Q/E 바꾸기"])
# 자리
func r_stick() -> Rect2: return Rect2(24 + ins.w, size.y - ins.z - 158, 128, 128)
func r_jump() -> Rect2: return Rect2(size.x - ins.y - 118, size.y - ins.z - 134, 94, 94)
func r_use() -> Rect2: return Rect2(size.x - ins.y - 204, size.y - ins.z - 124, 74, 74)
func r_emo() -> Rect2: return Rect2(size.x - ins.y - 88, size.y - ins.z - 208, 58, 58) if show_touch else Rect2(size.x - ins.y - 76, size.y - ins.z - 76, 52, 52)
func r_snd() -> Rect2: return Rect2(12 + ins.w, 10 + ins.x, 44, 44)
func r_emos() -> Array:
	var o := []; var e := r_emo(); var cols := 3 if small() else 6
	for i in 6: var rw := i / cols; o.append(Rect2(e.position.x - 14 - (cols - i % cols) * 54, e.position.y + 2 - (1 - rw if small() else 0) * 54, 50, 50))
	return o
func _hit(r: Rect2, p: Vector2, circle := true) -> bool: return p.distance_to(r.get_center()) < r.size.x * 0.5 + 8 if circle else r.grow(4).has_point(p)
func _input(e: InputEvent) -> void:
	if g.mode != "run": return
	if e is InputEventScreenTouch:
		if not show_touch: show_touch = true
		if e.pressed: _down(e.index, e.position)
		else: _up(e.index)
		get_viewport().set_input_as_handled()
	elif e is InputEventScreenDrag: _drag(e.index, e.position, e.relative)
	elif e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION: pass
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed: _down(-1, e.position)
			else: _up(-1)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP: g.cycle(-1)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN: g.cycle(1)
	elif e is InputEventMouseMotion and _own.has(-1): _drag(-1, e.position, e.relative)
func _down(id: int, p: Vector2) -> void:
	g.sfx.start()
	if _hit(r_snd(), p): toggle_sound(); _own[id] = "ui"; return
	if emo_open:
		for i in 6:
			if _hit(r_emos()[i], p): g.emote(i); emo_open = false; _own[id] = "ui"; return
	if _hit(r_emo(), p): emo_open = not emo_open; _own[id] = "ui"; return
	for s in slots:
		if s[1].has_point(p):
			_own[id] = "ui"
			if s[0] == "totem": note("불사의 토템 — 잡힐 때 자동으로 써요")
			elif s[0] == g.sel: g.use_item(s[0])
			else: g.sel_item(s[0])
			return
	if show_touch:
		if _hit(r_jump(), p): g.jump_q = true; jump_held = true; _own[id] = "jump"; return
		if _hit(r_use(), p):
			_own[id] = "ui"
			if g.sel != "": g.use_item(g.sel)
			return
		if r_stick().grow(26).has_point(p): _own[id] = "stick"; _stick(p); return
	_own[id] = "cam"
func _up(id: int) -> void:
	match _own.get(id, ""):
		"stick": stick = Vector2.ZERO
		"jump": jump_held = false
	_own.erase(id)
func _stick(p: Vector2) -> void: stick = ((p - r_stick().get_center()) / 50.0).limit_length(1)
func _drag(id: int, p: Vector2, rel: Vector2) -> void:
	match _own.get(id, ""):
		"stick": _stick(p)
		"cam": g.man_t = 2.5; g.yaw -= rel.x * 0.006; g.pitch = clampf(g.pitch + rel.y * 0.004, 0.1, 1.2)
func toggle_sound() -> void: g.sfx.start(); g.sfx.set_muted(not g.sfx.muted); Store.write("wtm", "1" if g.sfx.muted else "0")

func tick(dt: float) -> void:
	_tt -= dt; _bt -= dt; _nt -= dt; lbt -= dt; wal += (g.wallet - wal) * minf(1, dt * 8)
	if absf(g.wallet - wal) < 1: wal = g.wallet
	if lbt <= 0: lbt = 0.3; _rank()
	visible = g.mode == "run" or _tt > 0; queue_redraw()
func _rank() -> void:
	lb = [[g.nick, float(g.best), g.mode == "run", true]]
	for k in g.net.peers:
		if k == g.net.me: continue
		var d: Dictionary = g.net.peers[k]
		if D.has_num(d, "x"): lb.append([str(d.get("n", "플레이어")).left(10), clampf(D.num(d, "b"), 0, D.N), D.num(d, "r") == 1, false])
	lb.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
# 그리기 도우미
func box(r: Rect2, c: Color, rad := 14.0, bc := Color(1, 1, 1, 0.14), bw := 1.5) -> void:
	var k := "%s%s%s%s" % [c, rad, bc, bw]
	if not _sb.has(k):
		if _sb.size() > 300: _sb.clear()
		var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(int(rad)); s.border_color = bc; s.set_border_width_all(int(ceilf(bw))); s.anti_aliasing_size = 0.8; s.corner_detail = 8; _sb[k] = s
	draw_style_box(_sb[k], r)
func txt(p: Vector2, t: String, s: int, c := Color.WHITE, al := 0, w := -1.0, ol := 5) -> void: # al 0 왼쪽 1 가운데 2 오른쪽
	var tw := F.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	if w > 0 and tw > w: s = maxi(9, int(s * w / tw)); tw = F.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	var q := p - Vector2([0.0, tw / 2, tw][al], 0)
	if ol: draw_string_outline(F, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, ol, Color(0.03, 0.05, 0.12, 0.75 * c.a))
	draw_string(F, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c)
func ico(n: String, r: Rect2, c := Color.WHITE) -> void: draw_texture_rect(Art.thumb(n) if n.begins_with("it_") or n.begins_with("c_") else Art.icon(n), r, false, c)
func tw(t: String, s: int) -> float: return F.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
const DARK := Color(0.05, 0.08, 0.18, 0.62)
const ZC := [Color(0.42, 0.86, 0.42), Color(0.55, 0.78, 1.0), Color(1.0, 0.55, 0.25), Color(0.35, 0.65, 1.0), Color(1.0, 0.32, 0.55), Color(0.62, 0.92, 1.0), Color(0.35, 0.95, 0.5)]
func _draw() -> void:
	var W := size.x; var H := size.y; var top := 10 + ins.x; var sm := small()
	if g.mode != "run": _toast(W, H); return
	# 높이와 지갑
	var h := "%.1f" % (roundf(g.P.y * 2) / 2); var m := D.money(wal); var s1 := 24 if not sm else 20; var s2 := 17 if not sm else 14
	var bw := 44 + tw(h + "m", s1) + 26 + tw(m, s2) + (60 if g.in_safe() else 0) + 16; var x := (W - bw) / 2; box(Rect2(x, top, bw, 40), DARK, 20)
	ico("up", Rect2(x + 14, top + 11, 18, 18), ZC[D.zone_of(g.step)]); txt(Vector2(x + 38, top + 20 + s1 * 0.36), h + "m", s1, Color.WHITE, 0, -1, 0); var cx := x + 44 + tw(h + "m", s1) + 4; ico("coin", Rect2(cx, top + 10, 20, 20)); txt(Vector2(cx + 25, top + 20 + s2 * 0.36), m, s2, GOLD, 0, -1, 0)
	if g.in_safe(): ico("shield", Rect2(x + bw - 34, top + 8, 24, 24))
	_slots(W, top + 48, sm); _bar(H); _board(W, sm)
	box(r_snd(), DARK, 22); ico("sound_off" if g.sfx.muted else "sound_on", r_snd().grow(-11))
	_effects(W, top + 48 + (44 if sm else 52) + 12)
	# 터치 조작
	if show_touch:
		var r := r_stick(); draw_circle(r.get_center(), 64, Color(1, 1, 1, 0.10)); draw_arc(r.get_center(), 64, 0, TAU, 48, Color(1, 1, 1, 0.35), 2.5, true); var k := r.get_center() + stick * 50; draw_circle(k + Vector2(0, 3), 25, Color(0, 0, 0, 0.25)); draw_circle(k, 25, Color(1, 1, 1, 0.92))
		r = r_jump(); var pr := 0.94 if jump_held else 1.0; draw_circle(r.get_center() + Vector2(0, 5), 46, Color(0.55, 0.12, 0.3, 0.55)); draw_circle(r.get_center() + Vector2(0, 5 * (1 - pr) * 12), 46 * pr, Color(1, 0.42, 0.62, 0.92)); ico("up", Rect2(r.get_center() - Vector2(15, 27), Vector2(30, 30))); txt(r.get_center() + Vector2(0, 24), "점프", 17, Color.WHITE, 1, -1, 0)
		r = r_use(); var has: bool = g.sel != ""; draw_circle(r.get_center() + Vector2(0, 4), 36, Color(0.5, 0.28, 0, 0.5 if has else 0.2)); draw_circle(r.get_center(), 36, Color(1, 0.68, 0.2, 0.92 if has else 0.3))
		if has: ico("it_" + g.sel, Rect2(r.get_center() - Vector2(21, 29), Vector2(42, 42))); txt(r.get_center() + Vector2(0, 26), "사용", 14, Color.WHITE, 1, -1, 3)
	var e := r_emo(); draw_circle(e.get_center(), e.size.x / 2, Color(0.36, 0.44, 0.95, 0.85)); ico("smile", e.grow(-e.size.x * 0.17))
	if emo_open:
		var a := r_emos(); var f: Rect2 = a[0]
		for q in a: f = f.merge(q)
		box(f.grow(8), Color(0.05, 0.08, 0.18, 0.85), 20)
		for i in 6:
			ico("emo%d" % i, a[i].grow(-5))
			if not show_touch: txt(a[i].end - Vector2(6, 2), str(i + 1), 11, Color(1, 1, 1, 0.7), 2)
	if not show_touch and g.T < 90 and g.best < 12: _keys(H)
	if _nt > 0 and _nm != "": var ns := 15 if not sm else 13; var nw := minf(tw(_nm, ns), W * 0.8); var ny := H - ins.z - (236 if show_touch else 60); box(Rect2(W / 2 - nw / 2 - 14, ny, nw + 28, 32), Color(0.05, 0.08, 0.18, 0.8 * minf(1, _nt * 3)), 16); txt(Vector2(W / 2, ny + 21), _nm, ns, Color(1, 1, 1, minf(1, _nt * 3)), 1, nw, 0)
	if _bt > 0:
		var a := minf(1, _bt * 2) * minf(1, (3.2 - _bt) * 5); var y := _by(H); var o := (1 - minf(1, (3.2 - _bt) * 4)) * 30
		draw_set_transform(Vector2.ZERO); var bs := 46 if not sm else 28; var lw := minf(W * 0.8, 520); draw_rect(Rect2(W / 2 - lw / 2, y - bs * 0.95, lw, 2), Color(1, 0.85, 0.45, a * 0.8)); txt(Vector2(W / 2 + o, y + 14), _b1, bs, Color(1, 0.95, 0.8, a), 1, W * 0.9, 12); txt(Vector2(W / 2 - o, y + 48), _b2, 18 if not sm else 14, Color(1, 1, 1, a), 1, W * 0.9, 6); draw_rect(Rect2(W / 2 - lw / 2, y + 64, lw, 2), Color(1, 0.85, 0.45, a * 0.8))
	_toast(W, H)
func _by(H: float) -> float: return H * 0.24 if not small() else maxf(H * 0.3, 300 + ins.x) # 세로 화면은 순위표 아래
func _toast(W: float, H: float) -> void:
	if _tt <= 0: return
	var a := minf(1, _tt * 4); var pop := clampf((2.0 - _tt) * 8, 0, 1); var s := 20 if not small() else 15; var w := minf(tw(_tm, s), W * 0.78); var iw := 38.0 if _ti != "" else 0.0; var tot := w + iw + 36; var y := (_by(H) + 78 if _bt > 0 else H * 0.29) + (1 - pop) * 16
	box(Rect2(W / 2 - tot / 2, y, tot, 50), Color(0.06, 0.09, 0.2, 0.82 * a), 25, Color(1, 0.85, 0.45, 0.55 * a), 2)
	if _ti != "": ico(_ti, Rect2(W / 2 - tot / 2 + 14, y + 8, 34, 34), Color(1, 1, 1, a))
	txt(Vector2(W / 2 - tot / 2 + 18 + iw, y + 25 + s * 0.36), _tm, s, Color(1, 1, 1, a), 0, w, 0)
func _slots(W: float, y: float, sm: bool) -> void:
	slots = []; var ids := D.ITEM_IDS.filter(func(i: String) -> bool: return g.inv.has(i))
	if ids.is_empty(): return
	var s := 52.0 if not sm else 44.0; var av := W - 130 if sm else W - 420; s = minf(s, av / ids.size() - 6); var x := (W - ids.size() * (s + 6) + 6) / 2; var n := 0
	for id in ids:
		var on: bool = id == g.sel; var r := Rect2(x, y + (3 if on else 0), s, s); slots.append([id, r]); box(r, Color(0.42, 0.30, 0.04, 0.85) if on else DARK, 13, GOLD if on else Color(1, 1, 1, 0.18), 3 if on else 1.5); ico("it_" + id, r.grow(-5 if on else -7), Color(1, 1, 1, 0.65 if id == "totem" else 1.0)); txt(r.end - Vector2(5, 5), str(int(g.inv[id])), 14, Color.WHITE, 2)
		if id != "totem" and not show_touch: n += 1; txt(r.position + Vector2(5, 14), str(n), 11, Color(1, 1, 1, 0.75), 0, -1, 3)
		x += s + 6
func _effects(W: float, y: float) -> void:
	var a := []
	if g.speed_t > 0: a.append(["it_speed", g.speed_t / 15.0, Color(0.3, 0.95, 0.5)])
	if g.invis_t > 0: a.append(["it_invis", g.invis_t / 10.0, Color(0.7, 0.5, 1)])
	if g.jet_t > 0: a.append(["it_jet", g.jet_t / 5.0, Color(1, 0.45, 0.35)])
	if g.w_stun > 0 and g.w_delay <= 0: a.append(["it_freeze", minf(1, g.w_stun / 6.0), Color(0.5, 0.85, 1)])
	var x := W / 2 - a.size() * 25 + 25
	for e in a: draw_circle(Vector2(x, y + 20), 19, DARK); draw_arc(Vector2(x, y + 20), 19, -PI / 2, -PI / 2 + TAU * e[1], 32, e[2], 4, true); ico(e[0], Rect2(x - 12, y + 8, 24, 24)); x += 50
func _bar(H: float) -> void:
	var x := 26 + ins.w; var y0 := 104 + ins.x; var y1 := H - ins.z - (190 if show_touch else 40); var L := y1 - y0
	if L < 60: return
	var at := func(s: float) -> float: return y1 - L * clampf(s, 0, D.N) / D.N
	box(Rect2(x - 8, y0 - 8, 16, L + 16), DARK, 8)
	for z in D.ZN: draw_rect(Rect2(x - 4, at.call((z + 1) * 204.0), 8, L / D.ZN - 1.5), Color(ZC[z], 0.35))
	draw_rect(Rect2(x - 4, at.call(g.best), 8, y1 - at.call(g.best)), Color(1, 0.88, 0.45, 0.55))
	for k in range(3, D.KMAX + 1):
		if Tower.sec(k) != "": draw_rect(Rect2(x + 5, at.call(21.0 * k + 15), 3, L * 10 / D.N), Color(1, 0.62, 0.2, 0.9))
	for i in range(60, D.N, 60): draw_rect(Rect2(x - 8, at.call(float(i)) - 1, 16, 2), Color(0.3, 0.95, 0.55, 0.95))
	ico("flag", Rect2(x - 9, y0 - 32, 22, 22))
	for k in g.net.peers:
		if k == g.net.me: continue
		var d: Dictionary = g.net.peers[k]
		if D.num(d, "r") != 1 or not D.has_num(d, "s"): continue
		var l := D.ints(d.get("L"), D.LOOKN); var p := Vector2(x, at.call(D.num(d, "s"))); draw_circle(p, 7, Color.WHITE); draw_circle(p, 5, D.col(D.CLOTH[l[3]]) if l.size() else Color(0.5, 0.8, 1))
	var wy: float = at.call(g.wi); var fk := D.foe_of(g.wi); ico(D.FOE[fk][2], Rect2(x - 12, wy - 12, 24, 24)); txt(Vector2(x + 16, wy + 4), ["", "먹보", "먹보 2단계", "보스"][g._stage()] if fk == 0 else ["", "꽁꽁이", "부우"][fk], 11, Color(1, 0.55, 0.62), 0, -1, 4)
	var me := Vector2(x, at.call(float(g.step))); draw_circle(me, 9, Color.WHITE); draw_circle(me, 6.5, GOLD)
func _board(W: float, sm: bool) -> void:
	var n := mini(6, lb.size()); var w := 190.0 if not sm else 142.0; var s := 14 if not sm else 12; var x := W - ins.y - w - 12; var y := 10 + ins.x if not sm else 108 + ins.x; box(Rect2(x, y, w, 32 + n * 22), DARK, 14); ico("trophy", Rect2(x + 10, y + 7, 18, 18)); txt(Vector2(x + 33, y + 21), "순위", s, Color(1, 1, 1, 0.9), 0, -1, 0); ico("people", Rect2(x + w - 46, y + 8, 16, 16), Color(1, 1, 1, 0.8)); txt(Vector2(x + w - 12, y + 21), str(lb.size()), s, Color(1, 1, 1, 0.9), 2, -1, 0)
	for i in n:
		var r: Array = lb[i]; var yy := y + 32 + i * 22
		if r[3]: box(Rect2(x + 5, yy - 1, w - 10, 21), Color(1, 0.82, 0.3, 0.2), 7, Color.TRANSPARENT, 0)
		var c := GOLD if r[3] else Color.WHITE; txt(Vector2(x + 12, yy + 15), str(i + 1), s, [Color(1, 0.85, 0.3), Color(0.85, 0.9, 1), Color(0.95, 0.65, 0.4)][i] if i < 3 else Color(1, 1, 1, 0.6), 0, -1, 0); ico("run" if r[2] else "cart", Rect2(x + 26, yy + 3, 14, 14), Color(c, 0.85)); var v := "%.1f" % (r[1] * D.SH); txt(Vector2(x + w - 12, yy + 15), v, s, c, 2, -1, 0); txt(Vector2(x + 45, yy + 15), r[0], s, c, 0, w - 62 - tw(v, s), 0)
func _keys(H: float) -> void:
	var y := H - ins.z - 42; var x := 60 + ins.w
	for e in [["WASD", "이동"], ["Space", "점프"], ["Q E", "아이템 고르기"], ["F", "사용"], ["드래그", "시점"], ["Shift+1~6", "이모트"]]: var a := tw(e[0], 13) + 16; box(Rect2(x, y, a, 26), Color(1, 1, 1, 0.9), 7, Color(0.6, 0.65, 0.8), 2); txt(Vector2(x + a / 2, y + 18), e[0], 13, Color(0.12, 0.16, 0.3), 1, -1, 0); txt(Vector2(x + a + 7, y + 18), e[1], 13, Color.WHITE, 0, -1, 4); x += a + 20 + tw(e[1], 13)
