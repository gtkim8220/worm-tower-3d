class_name Char
extends Node3D
## 사람 캐릭터: 부위별 모델을 관절로 이어 달리기/점프/착지/대기 동작을 계산
var look: Array = []; var back := 0; var body := Node3D.new(); var hips := Node3D.new(); var torso := Node3D.new(); var head := Node3D.new()
var ua := []; var fa := []; var th := []; var sh := []; var eyes := []; var wings := []; var cape: Node3D; var name_l: Label3D; var bub: Sprite3D; var bt := 0.0; var shadow: MeshInstance3D
var ph := 0.0; var blink := 2.0; var sq := 0.0; var was_air := false; var run := 0.0; var air := 0.0; var td := 0.0; var pet: Pet; var pet_k := 0; var ghost := 0.0; var _mats: Array = []; var lean := 0.0; var last_f := 0.0; var foot := 0.0
signal stepped
func _m(h: int, p := {}) -> ShaderMaterial:
	var q := {"tint": D.col(h), "detail": Art.tex("detail")}; q.merge(p); var m := Art.shader("skin", q); _mats.append(m); return m
func build(l: Array, bk: int) -> void:
	look = l.duplicate(); back = bk; _mats.clear(); wings.clear(); eyes.clear(); ua.clear(); fa.clear(); th.clear(); sh.clear(); cape = null
	if body.get_parent(): remove_child(body); body.queue_free()
	body = Node3D.new(); hips = Node3D.new(); torso = Node3D.new(); head = Node3D.new(); add_child(body); body.add_child(hips); hips.position.y = 0.78; hips.add_child(torso); torso.add_child(head); head.position.y = 0.60
	var skin := _m(D.SKIN[l[0]], {"rough": 0.6, "rim": 0.5}); var hair := _m(D.HAIRC[l[2]], {"rough": 0.42, "rim": 0.7}); var cl := _m(D.CLOTH[l[3]], {"rough": 0.85, "cloth": 0.7}); var pa := _m(D.PANTS[l[4]], {"rough": 0.9, "cloth": 0.8}); var wh := _m(0xffffff, {"rough": 0.4}); var gl := _m(0xffffff, {"rough": 0.08, "rim": 0.0})
	Art.inst("ch_hips", pa, hips); Art.inst("ch_torso", cl, torso); Art.inst("ch_head", skin, head)
	for s in [-1.0, 1.0]:
		var t := Node3D.new(); t.position = Vector3(s * 0.112, 0.0, 0); hips.add_child(t); Art.inst("ch_thigh", pa, t); var k := Node3D.new(); k.position.y = -0.355; t.add_child(k); Art.inst("ch_shin", pa, k); Art.inst("ch_shoe", wh, k); th.append(t); sh.append(k)
		var a := Node3D.new(); a.position = Vector3(s * 0.262, 0.455, 0); torso.add_child(a); Art.inst("ch_uarm", cl, a); var f := Node3D.new(); f.position.y = -0.215; a.add_child(f); Art.inst("ch_farm", skin, f); ua.append(a); fa.append(f)
		var e := Art.inst("ch_eye", gl, head, Vector3(s * 0.135, 0.315, 0.325), false); e.rotation.y = s * 0.3; eyes.append(e)
		var b := Art.inst("ch_mouth", hair, head, Vector3(s * 0.135, 0.405, 0.325), false); b.scale = Vector3(0.85, -0.45, 1.2); b.rotation = Vector3(0, s * 0.3, -s * 0.1)
		var bl := SphereMesh.new(); bl.radius = 0.05; bl.height = 0.1; bl.radial_segments = 12; bl.rings = 6; var bi := MeshInstance3D.new(); bi.mesh = bl; bi.scale = Vector3(1, 0.62, 0.3); bi.position = Vector3(s * 0.225, 0.225, 0.285); bi.rotation.y = s * 0.65; bi.material_override = _m(0xff8f9f, {"rough": 0.9}); bi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; head.add_child(bi)
	Art.inst("ch_mouth", _m(0xffffff), head, Vector3(0, 0.222, 0.342), false)
	if l[1] != 5: Art.inst("hair%d" % (0 if l[1] == 1 and l[5] in [1, 8] else l[1]), hair, head) # 모자 밖으로 뻗치는 머리는 눌러 줌
	if l[5] > 0:
		var am := hair if l[5] == 7 and l[1] != 5 else skin if l[5] == 7 else _m(0xffffff, {"rough": 0.22 if l[5] in [2, 4, 6] else 0.55, "metal": 0.5 if l[5] == 2 else 0.0, "rim": 0.7, "em": Color(1, 0.85, 0.35), "em_v": 2.4 if l[5] == 9 else 0.25 if l[5] == 2 else 0.0})
		Art.inst("ac%d" % l[5], am, head)
	if bk == 1:
		cape = Node3D.new(); cape.position = Vector3(0, 0.52, -0.17); torso.add_child(cape); var m := PlaneMesh.new(); m.size = Vector2(0.66, 0.92); m.subdivide_width = 8; m.subdivide_depth = 10; m.orientation = PlaneMesh.FACE_Z
		var i := MeshInstance3D.new(); i.mesh = m; i.position = Vector3(0, -0.46, -0.05); i.material_override = Art.shader("cape"); cape.add_child(i)
		var c := CapsuleMesh.new(); c.radius = 0.05; c.height = 0.5; var ci := MeshInstance3D.new(); ci.mesh = c; ci.rotation.z = PI / 2; ci.material_override = _m(0xffc933, {"rough": 0.25, "metal": 0.6}); cape.add_child(ci)
	if bk >= 2:
		for s in [-1.0, 1.0]:
			var w := Node3D.new(); w.position = Vector3(s * 0.05, 0.38, -0.2); torso.add_child(w); var i := Art.inst("wing_butterfly" if bk == 2 else "wing_angel", _m(0xffffff, {"rough": 0.4, "rim": 1.0, "em": Color(0.8, 0.8, 1.0), "em_v": 0.22}), w); i.scale = Vector3(s, 1, 1) * 1.05; wings.append(w)
func set_name_label(t: String, c: Color) -> void:
	if not name_l: name_l = Art.label(t, c); name_l.position.y = 2.62; name_l.no_depth_test = false; add_child(name_l)
	name_l.text = t; name_l.modulate = c
func set_pet(k: int, par: Node3D) -> void:
	if k == pet_k: return
	if pet: pet.queue_free(); pet = null
	pet_k = k
	if k: pet = Pet.new(); pet.k = k; par.add_child(pet)
func bubble(k: int) -> void:
	if not bub: bub = Sprite3D.new(); bub.billboard = BaseMaterial3D.BILLBOARD_ENABLED; bub.no_depth_test = true; bub.render_priority = 5; bub.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; add_child(bub)
	bub.texture = Art.icon("emo%d" % k); bub.visible = true; bt = 0.0; bub.pixel_size = 0.0075
func set_ghost(g: float) -> void:
	if absf(g - ghost) < 0.01: return
	ghost = g
	for m in _mats: m.set_shader_parameter("ghost", g)
func blob(y: float, show_it: bool) -> void: # 발밑 그림자: 착지할 곳을 알려 줌
	if not shadow:
		var q := QuadMesh.new(); q.size = Vector2(1.1, 1.1); q.orientation = PlaneMesh.FACE_Y; shadow = MeshInstance3D.new(); shadow.mesh = q; var m := StandardMaterial3D.new(); m.albedo_texture = Art.tex("p_glow"); m.albedo_color = Color(0, 0, 0.04, 0.55); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; shadow.material_override = m; shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; shadow.top_level = true; add_child(shadow)
	shadow.visible = show_it and is_visible_in_tree()
	if show_it: shadow.global_position = Vector3(global_position.x, y + 0.03, global_position.z)
## mode: 0 보통, 1 드래곤 타기, 2 상점 대기
func animate(dt: float, t: float, sp: float, grounded: bool, vy: float, mode := 0) -> void:
	run += (clampf(sp / 5.2, 0, 1.7) - run) * minf(1, dt * 12); air += ((0.0 if grounded or mode else 1.0) - air) * minf(1, dt * 14)
	if grounded and was_air: sq = 1.0
	was_air = not grounded; sq = maxf(0, sq - dt * 5.5); var old := ph; ph += dt * (4.0 + sp * 1.75 if sp > 0.4 else 0.0)
	if run > 0.3 and air < 0.2 and floorf(ph / PI) != floorf(old / PI): stepped.emit()
	var r := clampf(run, 0, 1.25); var s := sin(ph); var idle := 1.0 - clampf(r * 1.6, 0, 1); var br := sin(t * 2.4)
	var df := wrapf(rotation.y - last_f, -PI, PI); last_f = rotation.y; lean += (clampf(df / maxf(dt, 0.001) * 0.045, -0.35, 0.35) * r - lean) * minf(1, dt * 8)
	var L := []; var K := []; var A := []; var E := []
	for i in 2:
		var g := 1.0 if i else -1.0; var c := sin(ph + (0.0 if i else PI)); var c2 := cos(ph + (0.0 if i else PI))
		var l := -c * 0.95 * r; var k := (0.25 + maxf(0, c2) * 1.35) * r; var a := c * 1.0 * r + idle * br * 0.04; var e := -(0.35 + 0.85 * r)
		# 공중: 올라갈 때 팔을 들고 다리를 모음, 떨어질 때 허우적
		var up := clampf(vy / 10.0, -1, 1); var la := (-1.15 if i else 0.25) if up > -0.2 else (-0.5 + sin(t * 16 + i * PI) * 0.35); var ka := 1.35 if up > -0.2 else 0.7; var aa := lerpf(-2.5, -2.1, 0.5 - up * 0.5) + (sin(t * 18 + i * 2) * 0.3 if up < -0.2 else 0.0)
		L.append(lerpf(l, la, air)); K.append(lerpf(k, ka, air)); A.append(lerpf(a, aa, air)); E.append(lerpf(e, -0.4, air))
		var out := g * (0.10 + 0.06 * idle * (1 + br * 0.3) + air * 0.35)
		if mode == 1: L[i] = -1.35; K[i] = 1.3; A[i] = -1.05; E[i] = -0.45; out = g * 0.12
		if mode == 2 and i == 0: A[i] = -2.75 + sin(t * 5.5) * 0.18 if fmod(t, 7.0) < 2.2 else A[i]; out = -0.45 + sin(t * 9) * 0.22 if fmod(t, 7.0) < 2.2 else out
		th[i].rotation = Vector3(L[i], 0, g * (0.55 if mode == 1 else 0.02 + air * 0.12)); sh[i].rotation.x = K[i]; ua[i].rotation = Vector3(A[i], 0, out); fa[i].rotation.x = E[i]
	hips.position.y = 0.78 + absf(cos(ph)) * 0.075 * r - 0.055 * r - sq * 0.13; hips.rotation = Vector3(0, s * 0.16 * r, cos(ph) * 0.05 * r)
	torso.rotation = Vector3(0.20 * r * (1 - air) + sq * 0.25 + (0.1 if mode == 1 else 0.0) + idle * br * 0.012, -s * 0.30 * r, 0); torso.scale = Vector3(1, 1 + br * 0.010 * idle, 1 + br * 0.018 * idle)
	head.rotation = Vector3(-0.15 * r * (1 - air) - air * clampf(vy * 0.025, -0.3, 0.3) - sq * 0.1, s * 0.12 * r + idle * sin(t * 0.7) * 0.16, idle * sin(t * 0.9) * 0.03); body.rotation.z = -lean
	var st := clampf(absf(vy) * 0.008, 0, 0.10) * air - sq * 0.10; body.scale = Vector3(1 - st * 0.6, 1 + st, 1 - st * 0.6)
	blink -= dt
	if blink < 0: blink = randf_range(1.6, 4.5)
	var ey := 0.08 if blink < 0.11 else 1.0 + 0.12 * air
	for e in eyes: e.scale.y = ey
	for i in wings.size(): var g := 1.0 if i else -1.0; wings[i].rotation = Vector3(0, g * (0.42 + (sin(t * 22) * 0.6 if air > 0.4 else sin(t * 2.6) * 0.16)), 0)
	if cape: cape.rotation.x = minf(1.15, 0.10 + minf(sp, 10) * 0.10 + air * 0.35 + sin(t * 9) * 0.05 * minf(sp, 6) * 0.3)
	if bub and bub.visible:
		bt += dt; var q := bt / 0.15 * 1.2 if bt < 0.15 else 1.2 - (bt - 0.15) * 2 if bt < 0.25 else 1.0; bub.scale = Vector3.ONE * maxf(q, 0.01); bub.position.y = 3.35 + sin(bt * 4) * 0.05
		if bt > 3: bub.visible = false
