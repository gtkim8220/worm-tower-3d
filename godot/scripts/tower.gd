class_name Tower
extends Node3D
## 나선 계단 배치(기존과 같은 계산)와 오비 장치, 세이프존, 상자, 랜덤 블록
class St:
	var x := 0.0; var y := 0.0; var z := 0.0; var ax := 0.0; var az := 0.0; var ha := 0.0; var hp := 0.0; var n := 0
	var safe := false; var off := false; var van := 0; var vt := 0.0; var isvan := false; var pad := false; var m: MeshInstance3D; var mat: ShaderMaterial
class Bar:
	var x := 0.0; var y := 0.0; var z := 0.0; var dx := 0.0; var dz := 0.0; var w := 0.0; var i := 0; var a := 0.0; var m: Node3D
class Lift:
	var s: St; var m: Node3D; var y0 := 0.0; var y1 := 0.0; var t := 0.0; var ph := 0.0
class Chest:
	var x := 0.0; var y := 0.0; var z := 0.0; var k := 0.0; var tr := 0; var lid: Node3D; var gem: Node3D; var open := false; var oa := 0.0; var beam: Node3D
class Lucky:
	var i := 0; var x := 0.0; var y := 0.0; var z := 0.0; var m: Node3D; var got := false; var t := 0.0
var pts := PackedVector3Array([Vector3(6, 0, 0)])
var rows: Array = []  # 높이 칸마다 디딜 수 있는 판
var vans: Array[St] = []; var bars: Array[Bar] = []; var lifts: Array[Lift] = []; var pads: Array[Vector3] = []; var chests: Array[Chest] = []; var luckies: Array[Lucky] = []
var bad := {}; var goal: Node3D; var center := Vector3(-4.2, 0, 8.4)
var _cap := {}; var _body := {}

static func near_room(k: int) -> bool:
	for i in range(21 * k + 3, 21 * k + 18):
		var r := i % 60
		if r >= 58 or r <= 2: return true
	return false
static func sec(k: int) -> String: return "" if k < 3 or 21 * k + 16 > D.N or near_room(k) else D.OBT[(k - 3) % 4]
static func ob_at(i: int) -> String:
	var k := i / 21; var j := i % 21; var t := sec(k)
	if t == "" or j == 0: return ""
	match t:
		"van": return "van" if j >= 5 and j <= 14 else ""
		"bar": return "bar" if j == 6 or j == 10 or j == 14 else ""
		"lift": return "gap" if j >= 7 and j <= 12 else ""
	return "pad" if j == 7 else ("gap" if j >= 8 and j <= 14 else "")
func safe_step(s: int) -> int:
	while s > 0 and (bad.has(s) or ob_at(s) == "bar"): s -= 1 # 막대 칸에 내려놓으면 바로 또 맞고 떨어짐
	return s
func pos(f: float) -> Vector3:
	if f <= 0.0: return Vector3(6, 0, f * 0.8)
	if f >= D.N: return pts[D.N]
	var i := floori(f); return pts[i].lerp(pts[i + 1], f - i)

func _add(kind: String, i: int, x: float, y: float, z: float, dx: float, dz: float, ha: float, hp: float) -> St:
	var s := St.new(); s.x = x; s.y = y; s.z = z; s.ax = dx; s.az = dz; s.ha = ha; s.hp = hp; s.n = i; rows[i].append(s)
	if kind == "": return s
	var key := "%s|%d" % [kind, i / 42]
	if not _cap.has(key): _cap[key] = [[], [], []]
	var e: Array = _cap[key]; e[0].append(Transform3D(Basis(Vector3.UP, atan2(dx, dz)), Vector3(x, y, z)))
	e[1].append(Color.from_ok_hsl(fmod(i / 40.0 + 0.02, 1.0), 0.72, 0.70)); e[2].append(Color(D.zone_of(i), 0, 0, 0)); return s

func _ready() -> void:
	for i in D.N + 1: rows.append([])
	var cx := 6.0; var cz := 0.0; var dx := 0.0; var dz := 1.0
	for i in range(1, D.N + 1):
		var y := i * D.SH
		if i % (D.L + 1) == 0:
			cx += dx * 2.6; cz += dz * 2.6
			_add("land", i, cx, y, cz, dx, dz, 2.3, 2.3); pts.append(Vector3(cx, y, cz))
			if i >= 60 and i % 60 == 0: _room(i, y, cx, cz, dx, dz, 4.7)
			else: _lantern(Vector3(cx, y, cz) + Vector3(dx, 0, dz) * 1.9 + Vector3(dz, 0, -dx) * 1.9, i)
			var nx := -dz; dz = dx; dx = nx
			cx += dx * 1.8; cz += dz * 1.8
		else:
			cx += dx * 0.8; cz += dz * 0.8
			var ob := ob_at(i); var w := D.step_w(i)
			if ob == "gap": bad[i] = true
			elif ob == "van":
				bad[i] = true; var st := _add("", i, cx, y, cz, dx, dz, 0.42, w / 2 + 0.1); st.isvan = true; vans.append(st)
			else:
				var st := _add("step%d" % D.zone_of(i), i, cx, y, cz, dx, dz, 0.42, w / 2 + 0.1); st.pad = ob == "pad"
				if ob == "pad": pads.append(Vector3(cx, y, cz)); _pad(cx, y, cz, dx, dz)
			if ob == "bar":
				var b := Bar.new(); b.i = i; b.x = cx; b.y = y; b.z = cz; b.dx = dx; b.dz = dz
				b.w = (-1 if bars.size() % 2 else 1) * (1.8 + bars.size() % 3 * 0.25) * (1 + 0.2 * minf(4, D.zone_of(i))); bars.append(b)
			pts.append(Vector3(cx, y, cz))
			if i >= 60 and i % 60 == 0: _room(i, y, cx, cz, dx, dz, 4.6)
			if i in [204, 408, 612, 816, 1020, 1224] or i == 1: _arch(i, Vector3(cx, y, cz), dx, dz)
	_draw_steps(); _obby(); _lucky(); _spire()
	goal = Node3D.new(); goal.position = pts[D.N]; add_child(goal)
	Art.inst("trophy", Art.skin(Color.WHITE, {"rough": 0.22, "metal": 0.55, "rim": 0.9, "em": Color(1, 0.7, 0.2), "em_v": 0.25}), goal, Vector3(0, 0.25, 0)).scale = Vector3.ONE * 1.25
	_beam(goal, Color(1, 0.8, 0.3), 1.5, 26)

func _mat_step(kind: int) -> ShaderMaterial: return Art.shader("step", {"kind": kind, "detail": Art.tex("detail"), "nmap": Art.tex("brick_n" if kind else "grain_n")})
func _draw_steps() -> void:
	var mc := _mat_step(0); var mb := _mat_step(1)
	for key in _cap:
		var kind: String = key.split("|")[0]; var e: Array = _cap[key]
		var a := kind; var b := kind
		if kind.begins_with("step"): a = "step_cap" + kind[4]; b = "step_body" + kind[4]
		else: a = kind + "_cap"; b = kind + "_body"
		Art.multi(Art.mesh(a), mc, e[0], self, e[1], e[2], true, 260); Art.multi(Art.mesh(b), mb, e[0], self, e[1], e[2], true, 260)

func _beam(p: Node3D, c: Color, r: float, h: float) -> MeshInstance3D:
	var m := CylinderMesh.new(); m.top_radius = r; m.bottom_radius = r; m.height = h; m.radial_segments = 20; m.rings = 1; m.cap_top = false; m.cap_bottom = false
	var i := MeshInstance3D.new(); i.mesh = m; i.material_override = Art.shader("beam", {"col": c, "detail": Art.tex("detail")}); i.position.y = h / 2; i.visibility_range_end = 160; p.add_child(i); return i

var _lant: Array = []
func _lantern(p: Vector3, i: int) -> void: _lant.append([Transform3D(Basis(), p), i])
func _arch(i: int, p: Vector3, dx: float, dz: float) -> void:
	var z := D.zone_of(i); var g := Node3D.new(); g.position = p; g.rotation.y = atan2(dx, dz); add_child(g)
	var tint: Color = [Color(1.0, 0.92, 0.78), Color(1.1, 1.08, 1.15), Color(0.5, 0.36, 0.34), Color(0.42, 0.52, 0.78), Color(0.48, 0.3, 0.55), Color(0.92, 1.05, 1.2), Color(0.36, 0.40, 0.42)][z]
	var glow: Color = [Color.BLACK, Color.BLACK, Color(1, 0.3, 0.05), Color(0.1, 0.6, 1), Color(1, 0.1, 0.35), Color(0.25, 0.8, 1), Color(0.25, 1, 0.45)][z]
	Art.inst("arch", Art.terrain(tint, glow, 0.35), g, Vector3(0, -0.5, 0), true, 170)
	var l := Art.label(D.ZONE[z].split(" · ")[1] if i > 1 else "지렁이 타워", Color(1, 0.93, 0.7), 0.009); l.position = Vector3(0, 6.65, -0.75); l.billboard = BaseMaterial3D.BILLBOARD_DISABLED; l.rotation.y = PI; l.visibility_range_end = 60; g.add_child(l)

func _room(i: int, y: float, x: float, z: float, dx: float, dz: float, off: float) -> void:
	var rx := x + dz * off; var rz := z - dx * off
	var s := _add("safe", i, rx, y, rz, dx, dz, 2.5, 2.5); s.safe = true
	var e: Array = _cap["safe|%d" % (i / 42)]; e[1][-1] = Color(0.28, 0.93, 0.55)
	var r := Node3D.new(); r.position = Vector3(rx, y, rz); r.rotation.y = atan2(dx, dz); add_child(r)
	# 보호막 고리와 빛기둥, 모서리 등불
	var tm := TorusMesh.new(); tm.inner_radius = 2.0; tm.outer_radius = 2.12; tm.rings = 40; tm.ring_segments = 6
	var ti := MeshInstance3D.new(); ti.mesh = tm; ti.position.y = 0.02; ti.scale.y = 0.3; ti.visibility_range_end = 120; ti.material_override = Art.shader("crystal", {"col": Color(0.2, 1, 0.55), "power": 2.2}); ti.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.add_child(ti)
	var c := Chest.new(); c.beam = _beam(r, Color(0.15, 1.0, 0.5), 0.34, 11)
	for q in [Vector3(2.15, 0, 2.15), Vector3(2.15, 0, -2.15)]: _lant.append([Transform3D(Basis(), r.transform * q), i])
	c.x = rx + dz * 1.2; c.z = rz - dx * 1.2; c.y = y; c.k = i / 60.0; c.tr = 0 if i < D.N1 * 0.3 else 1 if i < D.N1 * 0.55 else 2 if i < D.N1 * 0.8 else 3
	var g := Node3D.new(); g.position = Vector3(c.x, y, c.z); g.rotation.y = atan2(dx, dz); add_child(g); g.scale = Vector3.ONE * 1.12
	var metal := Art.skin(D.col(D.CHC[c.tr]), {"rough": 0.25, "metal": 0.6, "rim": 0.8}); var wood := Art.skin(D.col(D.CHW[c.tr]), {"rough": 0.6})
	Art.inst("chest_wood", wood, g, Vector3.ZERO, true, 90); Art.inst("chest_metal", metal, g, Vector3.ZERO, true, 90); Art.inst("coins", Art.skin(Color.WHITE, {"rough": 0.25, "metal": 0.4, "em": Color(1, 0.7, 0.2), "em_v": 0.5}), g, Vector3.ZERO, false, 60)
	c.lid = Node3D.new(); c.lid.position = Vector3(0, 0.6, -0.35); g.add_child(c.lid); Art.inst("lid_wood", wood, c.lid, Vector3.ZERO, true, 90); Art.inst("lid_metal", metal, c.lid, Vector3.ZERO, true, 90)
	c.gem = Art.inst("gem", Art.shader("crystal", {"col": D.col(D.CHC[c.tr]), "power": 1.3}), g, Vector3(0, 1.5, 0), true, 110); c.gem.scale = Vector3.ONE * 1.15
	chests.append(c)

func _pad(x: float, y: float, z: float, dx: float, dz: float) -> void:
	var m := Art.inst("pad", Art.skin(Color.WHITE, {"rough": 0.35, "em": Color(1, 0.55, 0.1), "em_v": 0.35}), self, Vector3(x, y, z), true, 130); m.rotation.y = atan2(dx, dz)
func _obby() -> void:
	for v in vans:
		v.mat = Art.shader("crystal", {"col": Color(1.0, 0.42, 0.78), "power": 0.8}); v.m = Art.inst("van_slab", v.mat, self, Vector3(v.x, v.y, v.z), true, 130); v.m.rotation.y = atan2(v.ax, v.az); v.m.scale.x = D.step_w(v.n)
	var bm := Art.skin(Color.WHITE, {"rough": 0.3, "rim": 0.6})
	for b in bars:
		var g := Node3D.new(); g.position = Vector3(b.x, b.y, b.z); add_child(g); Art.inst("bar_post", bm, g, Vector3.ZERO, true, 130); b.m = Art.inst("bar", bm, g, Vector3.ZERO, true, 150)
	var rail := Art.skin(Color(0.72, 0.78, 0.9), {"rough": 0.25, "metal": 0.5}); var lm := Art.skin(Color.WHITE, {"rough": 0.35, "em": Color(0.3, 0.7, 1), "em_v": 0.18})
	for k in range(3, D.KMAX + 1):
		if sec(k) != "lift": continue
		var a := 21 * k + 7; var c1 := pts[a + 2]; var c2 := pts[a + 3]; var p0 := pts[a - 1]; var p1 := pts[a]; var l := Lift.new(); var s := St.new()
		s.x = (c1.x + c2.x) / 2; s.z = (c1.z + c2.z) / 2; s.ax = roundf((p1.x - p0.x) / 0.8); s.az = roundf((p1.z - p0.z) / 0.8); s.ha = 2.1; s.hp = 1.8; s.n = a - 1
		l.y0 = p0.y; l.y1 = pts[a + 6].y; s.y = l.y0; l.s = s; l.t = maxf(2.8, 5.0 - 0.5 * D.zone_of(a)); l.ph = k * 0.37
		l.m = Art.inst("lift", lm, self, Vector3(s.x, s.y, s.z), true, 150); l.m.rotation.y = atan2(s.ax, s.az)
		for sd in [-1.0, 1.0]:
			var c := CylinderMesh.new(); c.top_radius = 0.075; c.bottom_radius = 0.075; c.height = l.y1 - l.y0 + 1.6; c.radial_segments = 10; var ri := MeshInstance3D.new(); ri.mesh = c; ri.material_override = rail; ri.visibility_range_end = 150
			ri.position = Vector3(s.x + s.az * sd * 2, (l.y0 + l.y1) / 2, s.z - s.ax * sd * 2); add_child(ri)
			for e in [-1.0, 1.0]:
				var b := SphereMesh.new(); b.radius = 0.15; b.height = 0.3; b.radial_segments = 12; b.rings = 6; var bi := MeshInstance3D.new(); bi.mesh = b; bi.material_override = Art.skin(Color(1, 0.65, 0.1), {"rough": 0.3}); bi.visibility_range_end = 100; bi.position = ri.position + Vector3(0, e * c.height / 2, 0); add_child(bi)
		lifts.append(l)
	var xs := []
	for e in _lant: xs.append(e[0])
	for z in D.ZN:
		var x := []
		for e in _lant:
			if D.zone_of(e[1]) == z: x.append(e[0])
		if x.is_empty(): continue
		Art.multi(Art.mesh("lantern"), Art.skin(Color(0.8, 0.8, 0.95), {"rough": 0.4, "metal": 0.4}), x, self, [], [], true, 160)
		Art.multi(Art.mesh("lantern_glow"), Art.shader("crystal", {"col": [Color(1, 0.75, 0.35), Color(1, 0.85, 0.55), Color(1, 0.4, 0.1), Color(0.3, 0.8, 1), Color(1, 0.25, 0.5), Color(0.55, 0.9, 1), Color(0.35, 1, 0.5)][z], "power": 2.6}), x, self, [], [], false, 200)
func _lucky() -> void:
	var mat := Art.skin(Color.WHITE, {"rough": 0.3, "rim": 0.7, "em": Color(1, 0.65, 0.15), "em_v": 0.28}); var k := 1
	while 21 * k + 3 < D.N - 5:
		var i := 21 * k + 3; k += 2
		if bad.has(i) or i % (D.L + 1) == 0: continue
		var q := Lucky.new(); q.i = i; q.x = pts[i].x; q.y = pts[i].y + 1.3; q.z = pts[i].z; q.m = Art.inst("lucky", mat, self, Vector3(q.x, q.y, q.z), true, 120); luckies.append(q)
func _spire() -> void:
	# 가운데 기둥: 높이마다 반지름이 다른 원통을 하나의 메시로
	var mat := Art.shader("spire", {"detail": Art.tex("detail"), "nmap": Art.tex("brick_n")}); var H := 9.0; var cnt := 80
	var prof := [[0.0, 2.35, 0.75], [0.5, 2.75, 1.0], [1.0, 2.75, 1.05], [1.25, 2.3, 0.7], [7.9, 2.2, 1.0], [8.3, 2.5, 0.8], [9.0, 2.35, 0.75]]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var seg := 28
	for r in prof.size() - 1:
		var p: Array = prof[r]; var q: Array = prof[r + 1]
		for a in seg:
			for e in [[0, 0], [0, 1], [1, 1], [0, 0], [1, 1], [1, 0]]:
				var u: float = (a + e[0]) / float(seg); var pq: Array = q if e[1] else p; var n := Vector2(q[0] - p[0], p[1] - q[1]).normalized(); var an := u * TAU
				st.set_color(Color(pq[2], pq[2], pq[2])); st.set_uv(Vector2(u, pq[0])); st.set_normal(Vector3(cos(an) * n.x, n.y, sin(an) * n.x)); st.set_tangent(Plane(-sin(an), 0, cos(an), 1)); st.add_vertex(Vector3(cos(an) * pq[1], pq[0], sin(an) * pq[1]))
	var m := st.commit(); var g := 0
	while g < cnt:
		var xf := []
		for j in 4: xf.append(Transform3D(Basis(), center + Vector3(0, (g + j) * H - 0.4, 0)))
		var o := Art.multi(m, mat, xf, self, [], [], true, 300); o.extra_cull_margin = 6; g += 4
	var top := Node3D.new(); top.position = center + Vector3(0, cnt * H, 0); add_child(top); var cm := Art.inst("crystal", Art.shader("crystal", {"col": Color(0.3, 1, 0.5), "power": 1.8}), top); cm.scale = Vector3.ONE * 2.6; _beam(top, Color(0.35, 1, 0.55), 2.0, 70)

func reset() -> void:
	for v in vans: v.van = 0; v.off = false; v.m.visible = true; v.m.position.x = v.x; v.mat.set_shader_parameter("power", 0.8)
	for c in chests: c.open = false; c.gem.visible = true; c.beam.visible = true
	for q in luckies: q.got = false; q.m.visible = true; q.m.scale = Vector3.ONE
func tick(dt: float, t: float, py: float, on_crack: Callable) -> void:
	var now := Time.get_unix_time_from_system()
	for b in bars:
		b.a = fposmod(b.w * now + b.i, TAU)
		if absf(b.y - py) < 90: b.m.rotation.y = b.a
	for l in lifts:
		var k := (1 - cos(fposmod(now / l.t + l.ph, 1.0) * TAU)) / 2; l.s.y = l.y0 + (l.y1 - l.y0) * k; l.m.position.y = l.s.y
	for v in vans:
		if v.van == 1:
			v.vt -= dt; v.m.position.x = v.x + (randf() - 0.5) * 0.1; v.mat.set_shader_parameter("power", 0.5 + 2.4 * absf(sin(v.vt * 22)))
			if v.vt <= 0: v.van = 2; v.vt = 2.4; v.off = true; v.m.visible = false; on_crack.call(v)
		elif v.van == 2:
			v.vt -= dt
			if v.vt <= 0: v.van = 0; v.off = false; v.m.visible = true; v.m.position.x = v.x; v.mat.set_shader_parameter("power", 0.8)
	for c in chests:
		if absf(c.y - py) > 60: continue
		c.oa += ((-1.9 if c.open else 0.0) - c.oa) * minf(1, dt * 6); c.lid.rotation.x = c.oa
		if c.gem.visible: c.gem.rotation.y += dt * 1.8; c.gem.position.y = 1.5 + sin(t * 2 + c.k) * 0.12
	for q in luckies:
		if not q.m.visible or absf(q.y - py) > 70: continue
		if q.got:
			q.t += dt; var s := maxf(0, 1 - q.t * 4); q.m.scale = Vector3.ONE * (s + 0.001); q.m.position.y = q.y + q.t * 2
			if s <= 0: q.m.visible = false
		else: q.m.rotation.y += dt * 1.6; q.m.position.y = q.y + sin(t * 2.5 + q.i) * 0.12
	goal.rotation.y += dt
