class_name Shop
extends Control
## 시작 화면 겸 상점: 왼쪽(세로 화면은 위)에 캐릭터, 오른쪽에 탭 4개
var g: Node; var portrait := false; var shift := 0.5; var tab := 0; var cos_tab := "p"; var msg := ""; var panel := PanelContainer.new(); var body := VBoxContainer.new(); var scroll := ScrollContainer.new(); var tabs := HBoxContainer.new(); var left := VBoxContainer.new(); var title := Label.new(); var sub := Label.new(); var wal := Label.new(); var nameb := Button.new(); var go := Button.new(); var tools := HBoxContainer.new(); var snd := Button.new(); var qb := Button.new(); var shade := TextureRect.new(); var drag := false; var _cb: Variant; var ned: LineEdit
const TABS := [["shirt", "캐릭터"], ["sparkle", "꾸미기 상점"], ["potion", "아이템"], ["question", "숨겨진 상점"]]
const CTAB := [["p", "paw", "펫"], ["a", "hat", "머리"], ["b", "wing", "등"], ["t", "sparkle", "발자국"]]
func sbx(c: Color, r := 14, bc := Color(1, 1, 1, 0.1), bw := 1, px := 12, py := 8, sh := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.border_color = bc; s.set_border_width_all(bw); s.content_margin_left = px; s.content_margin_right = px; s.content_margin_top = py; s.content_margin_bottom = py; s.corner_detail = 8
	if sh: s.shadow_color = Color(0, 0, 0, 0.3); s.shadow_size = sh; s.shadow_offset = Vector2(0, 4)
	return s
func btn(b: Button, c: Color, fs := 15, r := 12, px := 14, py := 7) -> Button:
	b.add_theme_stylebox_override("normal", sbx(c, r, Color(1, 1, 1, 0.16), 1, px, py)); b.add_theme_stylebox_override("hover", sbx(c.lightened(0.12), r, Color(1, 1, 1, 0.35), 1, px, py)); b.add_theme_stylebox_override("pressed", sbx(c.darkened(0.15), r, Color(1, 1, 1, 0.2), 1, px, py)); b.add_theme_stylebox_override("disabled", sbx(Color(0.35, 0.38, 0.48, 0.45), r, Color(1, 1, 1, 0.06), 1, px, py)); b.add_theme_stylebox_override("focus", sbx(Color.TRANSPARENT, r, Color(1, 0.88, 0.4), 2, px, py))
	b.add_theme_font_size_override("font_size", fs); b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.45)); b.mouse_filter = MOUSE_FILTER_PASS; b.expand_icon = false; return b
func lab(t: String, fs := 15, c := Color.WHITE) -> Label: var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", fs); l.add_theme_color_override("font_color", c); l.mouse_filter = MOUSE_FILTER_PASS; return l
func pic(tx: Texture2D, s: float) -> TextureRect: var r := TextureRect.new(); r.texture = tx; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; r.custom_minimum_size = Vector2(s, s); r.size_flags_vertical = SIZE_SHRINK_CENTER; r.mouse_filter = MOUSE_FILTER_PASS; return r
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP
	var gr := Gradient.new(); gr.set_color(0, Color(0.03, 0.05, 0.14, 0.0)); gr.set_color(1, Color(0.03, 0.05, 0.14, 0.55)); var gt := GradientTexture2D.new(); gt.gradient = gr; gt.width = 64; gt.height = 4; shade.texture = gt; shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT); shade.mouse_filter = MOUSE_FILTER_IGNORE; add_child(shade)
	add_child(left); left.mouse_filter = MOUSE_FILTER_IGNORE; left.add_theme_constant_override("separation", 6)
	title.text = "지렁이 타워 3D"; title.add_theme_constant_override("outline_size", 14); title.add_theme_color_override("font_outline_color", Color(0.10, 0.14, 0.36)); title.add_theme_color_override("font_color", Color(1, 0.86, 0.35)); left.add_child(title)
	sub.add_theme_constant_override("outline_size", 8); sub.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.2, 0.9)); sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; left.add_child(sub)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 8); left.add_child(row); row.mouse_filter = MOUSE_FILTER_IGNORE
	var wp := PanelContainer.new(); wp.add_theme_stylebox_override("panel", sbx(Color(0.05, 0.08, 0.2, 0.75), 18, Color(1, 0.85, 0.4, 0.5), 1, 12, 5)); var wr := HBoxContainer.new(); wr.add_child(pic(Art.icon("coin"), 22)); wal = lab("", 18, Color(1, 0.86, 0.4)); wr.add_child(wal); wp.add_child(wr); row.add_child(wp)
	btn(nameb, Color(0.05, 0.08, 0.2, 0.75), 16, 18, 14, 6); nameb.icon = Art.icon("pencil"); nameb.expand_icon = false; nameb.add_theme_constant_override("icon_max_width", 18); nameb.pressed.connect(_name); row.add_child(nameb)
	add_child(tools); tools.add_theme_constant_override("separation", 8)
	for b in [snd, qb]: btn(b, Color(0.05, 0.08, 0.2, 0.7), 14, 18, 12, 6); b.expand_icon = false; b.add_theme_constant_override("icon_max_width", 20); tools.add_child(b)
	snd.pressed.connect(func() -> void: g.hud.toggle_sound(); _tools()); qb.icon = Art.icon("gear"); qb.pressed.connect(func() -> void: g.set_quality(-1 if g.q_set == 0 else (2 if g.q_set == -1 else g.q_set - 1)); _tools())
	panel.add_theme_stylebox_override("panel", sbx(Color(0.07, 0.10, 0.24, 0.88), 22, Color(1, 1, 1, 0.14), 1, 14, 14, 14)); add_child(panel); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); panel.add_child(v); tabs.add_theme_constant_override("separation", 6); v.add_child(tabs)
	scroll.size_flags_vertical = SIZE_EXPAND_FILL; scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(scroll); body.size_flags_horizontal = SIZE_EXPAND_FILL; body.add_theme_constant_override("separation", 7); scroll.add_child(body); scroll.scroll_deadzone = 8
	btn(go, Color(1.0, 0.36, 0.55), 26, 24, 20, 12); go.text = "출발!"; go.pressed.connect(func() -> void: g.go()); add_child(go); resized.connect(layout)
func open(t: String) -> void: msg = t; visible = true; scroll.scroll_vertical = 0; layout(); refresh(); go.grab_focus.call_deferred()
func hide_shop() -> void: visible = false; go.release_focus()
func layout() -> void:
	var W := size.x; var H := size.y
	if W < 10 or not is_inside_tree(): return
	portrait = W < H * 1.05; var i: Vector4 = g.hud.ins; var m := 12.0 if portrait else 20.0; var sm := W < 620 or H < 480; title.add_theme_font_size_override("font_size", 30 if sm else 46); sub.add_theme_font_size_override("font_size", 14 if sm else 18); left.position = Vector2(m + i.w, m + i.x - 6); var gh := 54.0 if sm else 70.0; go.add_theme_font_size_override("font_size", 20 if sm else 28); shade.visible = not portrait
	for k in tabs.get_children(): tabs.remove_child(k); k.queue_free()
	if portrait:
		go.size = Vector2(W - m * 2, gh); go.position = Vector2(m, H - m - gh - i.z); var ph := H * 0.50; panel.position = Vector2(m, H - m * 2 - gh - ph - i.z); panel.size = Vector2(W - m * 2, ph); left.size = Vector2(W - m * 2, 0); tools.position = Vector2(m, panel.position.y - 46)
	else:
		var pw := clampf(W * 0.50, 380, 660); panel.position = Vector2(W - pw - m - i.y, m + i.x); panel.size = Vector2(pw, H - m * 2 - i.x - i.z); left.size = Vector2(W - pw - m * 3 - i.w, 0); var gw := minf(left.size.x, 380); go.size = Vector2(gw, gh); go.position = Vector2(m + i.w + (left.size.x - gw) / 2, H - m - gh - i.z); tools.position = Vector2(m + i.w, go.position.y - 48); shift = (pw + m) / W
	var short := panel.size.x < 480
	for k in 4:
		var b := btn(Button.new(), Color(1.0, 0.40, 0.60) if k == tab else Color(1, 1, 1, 0.07), 14 if not short else 12, 12, 8, 7); b.text = TABS[k][1] if not short else ["캐릭터", "꾸미기", "아이템", "숨김"][k]; if not short: b.icon = Art.icon(TABS[k][0]); b.add_theme_constant_override("icon_max_width", 20)
		b.expand_icon = false; b.size_flags_horizontal = SIZE_EXPAND_FILL; b.clip_text = false; b.pressed.connect(func() -> void: g.sfx.start(); g.sfx.play("emote"); tab = k; scroll.scroll_vertical = 0; layout(); refresh()); tabs.add_child(b)
	_fit.call_deferred(panel.size)
func _fit(s: Vector2) -> void: panel.size = s # 탭을 바꿔 낀 뒤 넓어진 칸을 되돌림
func _tools() -> void: snd.icon = Art.icon("sound_off" if g.sfx.muted else "sound_on"); snd.text = "소리"; qb.text = "그래픽: " + (["낮음", "보통", "높음"][g.q_set] if g.q_set >= 0 else "자동")
func _name() -> void:
	if OS.has_feature("web"): # 한글 조합과 모바일 자판이 확실하도록 웹 입력창을 씀
		_cb = JavaScriptBridge.create_callback(func(a: Array) -> void: g.set_nick(str(a[0])); refresh()); JavaScriptBridge.get_interface("window").wtAskName(g.nick, _cb); return
	if ned: return
	ned = LineEdit.new(); ned.text = g.nick; ned.max_length = 10; ned.position = nameb.global_position; ned.size = Vector2(200, 40); add_child(ned); ned.grab_focus(); ned.text_submitted.connect(func(t: String) -> void: g.set_nick(t); ned.queue_free(); ned = null; refresh())
func _gui_input(e: InputEvent) -> void: # 빈 곳을 끌면 캐릭터가 돌아감
	if e is InputEventMouseButton: drag = e.pressed
	elif e is InputEventMouseMotion and drag: g.spin += e.relative.x * 0.012
func _process(dt: float) -> void:
	if visible and not drag: g.spin = lerp_angle(g.spin, sin(g.T * 0.5) * 0.45, minf(1, dt * 1.2))
func refresh() -> void:
	if not g.hid and g.wallet >= D.HIDP: g.hid = true; g.save(); msg = "숨겨진 상점이 열렸어요!"
	sub.text = msg if msg != "" else "추격자를 피해 %d칸 꼭대기까지!" % D.N; wal.text = "$" + D.money(g.wallet); nameb.text = g.nick; _tools()
	var sv := scroll.scroll_vertical
	for c in body.get_children(): body.remove_child(c); c.queue_free()
	[_look, _cos, _items, _hidden][tab].call(); scroll.set_deferred("scroll_vertical", sv)
func _row(tx: Texture2D, nm: String, ds: String, b: Button, badge := "") -> void:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", sbx(Color(1, 1, 1, 0.07), 16, Color(1, 1, 1, 0.09), 1, 10, 6)); p.mouse_filter = MOUSE_FILTER_PASS; var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); h.mouse_filter = MOUSE_FILTER_PASS; p.add_child(h); h.add_child(pic(tx, 56))
	var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 0); v.mouse_filter = MOUSE_FILTER_PASS; var t := HBoxContainer.new(); t.mouse_filter = MOUSE_FILTER_PASS; t.add_child(lab(nm, 16))
	if badge != "": var bl := lab(badge, 12, Color(0.25, 0.17, 0)); bl.add_theme_stylebox_override("normal", sbx(Color(1, 0.82, 0.3), 8, Color.TRANSPARENT, 0, 7, 1)); bl.size_flags_vertical = SIZE_SHRINK_CENTER; t.add_child(bl)
	v.add_child(t); var d := lab(ds, 12, Color(0.78, 0.84, 1)); d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(d); h.add_child(v)
	if b: b.size_flags_vertical = SIZE_SHRINK_CENTER; b.custom_minimum_size.x = 92; h.add_child(b)
	body.add_child(p)
func _price(pr: int, f: Callable, off := false, t := "") -> Button:
	var b := btn(Button.new(), Color(1.0, 0.40, 0.60)); b.text = t if t != "" else "$" + D.money(pr); b.disabled = off or g.wallet < pr; b.pressed.connect(func() -> void: if g.buy(pr): f.call(); refresh()); return b
func _look() -> void:
	var op := [["피부", 0, D.SKIN], ["머리 모양", 1, D.HAIRS], ["머리 색", 2, D.HAIRC], ["상의", 3, D.CLOTH], ["하의", 4, D.PANTS], ["액세서리", 5, D.ACCS]]
	for o in op:
		body.add_child(lab(o[0], 13, Color(0.72, 0.8, 1))); var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 7); f.add_theme_constant_override("v_separation", 7); f.mouse_filter = MOUSE_FILTER_PASS; body.add_child(f)
		for k in o[2].size():
			var b := Button.new(); var on: bool = g.look[o[1]] == k
			if typeof(o[2][k]) == TYPE_INT:
				b.custom_minimum_size = Vector2(38, 38); b.mouse_filter = MOUSE_FILTER_PASS; var c := D.col(o[2][k])
				for st in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(st, sbx(c if st != "hover" else c.lightened(0.1), 19, Color.WHITE if on else (Color(1, 0.88, 0.4) if st == "focus" else Color(0, 0, 0, 0.3)), 4 if on else 2, 4, 4))
			else:
				var lock: bool = o[1] == 5 and not g.owns("a", k); btn(b, Color(1.0, 0.40, 0.60) if on else Color(1, 1, 1, 0.1), 14, 14, 12, 6); b.text = o[2][k]; b.disabled = lock
				if lock: b.icon = Art.icon("lock"); b.expand_icon = false; b.add_theme_constant_override("icon_max_width", 15); b.tooltip_text = "꾸미기 상점에서 살 수 있어요"
			b.pressed.connect(func() -> void: g.sfx.start(); g.sfx.play("emote"); var l: Array = g.look.duplicate(); l[o[1]] = k; g.set_look(l); refresh()); f.add_child(b)
	var r := btn(Button.new(), Color(0.36, 0.44, 0.95), 15, 14, 16, 8); r.text = "랜덤"; r.icon = Art.icon("dice"); r.expand_icon = false; r.add_theme_constant_override("icon_max_width", 20); r.size_flags_horizontal = SIZE_SHRINK_BEGIN; body.add_child(r)
	r.pressed.connect(_random)
func _random() -> void:
	var l := []
	for n in D.LOOKN: l.append(randi() % n)
	if not g.owns("a", l[5]): l[5] = randi() % D.FREEACC
	g.sfx.start(); g.set_look(l); refresh()
func _cos() -> void:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 6); body.add_child(h)
	for c in CTAB: var b := btn(Button.new(), Color(0.36, 0.44, 0.95) if cos_tab == c[0] else Color(1, 1, 1, 0.08), 14, 14, 10, 6); b.text = c[2]; b.icon = Art.icon(c[1]); b.expand_icon = false; b.add_theme_constant_override("icon_max_width", 18); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.pressed.connect(func() -> void: cos_tab = c[0]; refresh()); h.add_child(b)
	for e in D.COS:
		if e[0] != cos_tab: continue
		var c: String = e[0]; var v: int = e[1]; var b: Button
		if not g.owns(c, v): b = _price(e[3], func() -> void: g.own[c + str(v)] = true; g.save_cos(); g.sfx.play("chest"); g.wear(c, v))
		elif g.worn(c, v): b = btn(Button.new(), Color(0.42, 0.45, 0.55)); b.text = "벗기"; b.pressed.connect(func() -> void: g.wear(c, 0); refresh())
		else: b = btn(Button.new(), Color(0.18, 0.68, 0.42)); b.text = "착용"; b.pressed.connect(func() -> void: g.sfx.start(); g.sfx.play("item"); g.wear(c, v); refresh())
		_row(Art.thumb("c_%s%d" % [c, v]), e[2], e[4], b, "착용 중" if g.worn(c, v) else "")
func _items() -> void:
	_row(Art.thumb("it_box"), "랜덤 상자", "아이템 하나가 랜덤으로! 제트팩이 나올 수도?", _price(D.BOXP, func() -> void: var it := D.roll_item(); g.give(it); g.sfx.play("chest"); msg = D.ITEMS[it][0] + " 당첨!"))
	for id in D.ITEM_IDS:
		if id == "dragon": continue
		var it: Array = D.ITEMS[id]; var n: int = g.inv.get(id, 0)
		if id == "boots":
			var l: int = g.boot_lv(); var mx := l >= D.JMAX; var hp := roundi((pow(g.jump_v / D.JB, 2) - 1) * 100)
			_row(Art.thumb("it_boots"), it[0], ("최고 단계예요! " if mx else "살수록 점프가 더 높아져요. ") + "지금 점프 높이 +%d%%" % hp, _price(D.boot_price(l), func() -> void: g.jump_v = D.JB + (g.boot_lv() + 1) * D.JS; g.save(); g.sfx.play("item"); msg = "점프 부츠 Lv %d!" % g.boot_lv(), mx, "최대" if mx else ""), "Lv %d/%d" % [l, D.JMAX]); continue
		_row(Art.thumb("it_" + id), it[0], it[2], _price(it[1], func() -> void: g.give(id); g.sfx.play("item")), "%d개" % n if n else "")
func _hidden() -> void:
	if not g.hid: _row(Art.icon("lock"), "잠겨 있어요", "지갑에 $%s을 모으면 열려요 (지금 $%s)" % [D.money(D.HIDP), D.money(g.wallet)], null); return
	var it: Array = D.ITEMS["dragon"]; var n: int = g.inv.get("dragon", 0); _row(Art.thumb("it_dragon"), it[0], it[2], _price(it[1], func() -> void: g.give("dragon"); g.sfx.play("chest"); msg = "드래곤 구입! 출발한 뒤 '사용'으로 타요"), "%d개" % n if n else "")
