class_name World
extends Node3D
## 하늘, 해, 안개, 바다, 구름, 떠 있는 섬. 높이(구역)에 따라 분위기가 이어서 바뀝니다.
const TH := [
	{"top": Color(0.13, 0.43, 0.93), "hor": Color(0.72, 0.89, 1.0), "sun": Color(1.0, 0.94, 0.80), "e": 1.25, "amb": Color(0.72, 0.83, 1.0), "ae": 0.72, "dir": Vector3(0.50, 0.80, 0.34), "fog": 0.0026},
	{"top": Color(0.20, 0.42, 0.90), "hor": Color(1.0, 0.86, 0.76), "sun": Color(1.0, 0.88, 0.66), "e": 1.25, "amb": Color(0.80, 0.82, 1.0), "ae": 0.72, "dir": Vector3(0.62, 0.60, 0.36), "fog": 0.0030},
	{"top": Color(0.30, 0.16, 0.50), "hor": Color(1.0, 0.52, 0.28), "sun": Color(1.0, 0.70, 0.44), "e": 1.45, "amb": Color(0.90, 0.66, 0.86), "ae": 0.75, "dir": Vector3(0.72, 0.46, 0.40), "fog": 0.0040},
	{"top": Color(0.05, 0.09, 0.28), "hor": Color(0.24, 0.45, 0.80), "sun": Color(0.74, 0.88, 1.0), "e": 1.6, "amb": Color(0.56, 0.70, 1.0), "ae": 0.9, "dir": Vector3(0.44, 0.78, 0.42), "fog": 0.0038},
	{"top": Color(0.05, 0.025, 0.16), "hor": Color(0.34, 0.15, 0.50), "sun": Color(1.0, 0.80, 0.86), "e": 1.6, "amb": Color(0.76, 0.60, 1.0), "ae": 0.9, "dir": Vector3(0.44, 0.74, 0.44), "fog": 0.0036},
	{"top": Color(0.16, 0.40, 0.70), "hor": Color(0.74, 0.91, 0.98), "sun": Color(0.94, 0.98, 1.0), "e": 1.15, "amb": Color(0.68, 0.84, 1.0), "ae": 0.72, "dir": Vector3(0.56, 0.62, 0.40), "fog": 0.0052},
	{"top": Color(0.03, 0.035, 0.09), "hor": Color(0.13, 0.22, 0.27), "sun": Color(0.86, 0.96, 0.98), "e": 1.35, "amb": Color(0.62, 0.72, 0.84), "ae": 0.8, "dir": Vector3(0.40, 0.76, 0.46), "fog": 0.0058}]
var env := Environment.new(); var sun := DirectionalLight3D.new(); var sky: MeshInstance3D; var clouds := Node3D.new(); var sea: MeshInstance3D; var z := 0.0; var flash := 0.0; var ft := 5.0; var grass: Array[Node3D] = []; var amb_fx: MultiMeshInstance3D
var isles: Array = []
func _ready() -> void:
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	env.background_mode = Environment.BG_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	var pm := ProceduralSkyMaterial.new(); pm.sky_top_color = Color(0.25, 0.5, 0.9); pm.sky_horizon_color = Color(0.9, 0.92, 1.0); pm.ground_bottom_color = Color(0.25, 0.3, 0.42); pm.ground_horizon_color = Color(0.6, 0.6, 0.7); var sk := Sky.new(); sk.sky_material = pm; sk.radiance_size = Sky.RADIANCE_SIZE_64; sk.process_mode = Sky.PROCESS_MODE_QUALITY; env.sky = sk
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.glow_enabled = true; env.glow_intensity = 0.55; env.glow_strength = 1.0; env.glow_bloom = 0.04; env.glow_hdr_threshold = 0.92; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_EXPONENTIAL; env.fog_aerial_perspective = 0.0; env.fog_sun_scatter = 0.0
	env.ssao_enabled = true; env.ssao_radius = 0.9; env.ssao_intensity = 1.6
	sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; sun.directional_shadow_max_distance = 52; sun.directional_shadow_split_1 = 0.3; sun.shadow_bias = 0.04; sun.shadow_normal_bias = 1.2; sun.shadow_blur = 1.2; add_child(sun)
	var sm := SphereMesh.new(); sm.radius = 1000; sm.height = 2000; sm.radial_segments = 48; sm.rings = 24; sky = MeshInstance3D.new(); sky.mesh = sm; sky.material_override = Art.shader("sky", {"detail": Art.tex("detail")}); sky.extra_cull_margin = 5000; sky.sorting_offset = -5000; add_child(sky)
	var pl := PlaneMesh.new(); pl.size = Vector2(3200, 3200); sea = MeshInstance3D.new(); sea.mesh = pl; sea.material_override = Art.shader("sea", {"nmap": Art.tex("water_n")}); sea.position.y = -34; sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(sea)
	_clouds(); _island(); _isles(); _ambient()
func _clouds() -> void:
	add_child(clouds); var rng := RandomNumberGenerator.new(); rng.seed = 5; var mat := Art.shader("cloud"); var buckets := {}
	for k in 165:
		var a := rng.randf() * TAU; var y := -16 + 560.0 * k / 120; var near := k % 5 == 0; var r := rng.randf_range(34, 48) if near else rng.randf_range(60, 170); var s := rng.randf_range(0.5, 0.85) if near else rng.randf_range(1.2, 3.0)
		# 1→2구역 경계에는 구름바다
		if y > 78 and y < 118: s *= 1.5
		var key := "%d|%d" % [k % 3, k / 24]
		if not buckets.has(key): buckets[key] = []
		buckets[key].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.75, 1.1), s)), Vector3(cos(a) * r, y + rng.randf_range(-3, 3), sin(a) * r)))
	for key in buckets: Art.multi(Art.mesh("cloud" + key[0]), mat, buckets[key], clouds, [], [], false)
	var low := []
	for k in 26: var a := rng.randf() * TAU; var r := rng.randf_range(40, 190); var s := rng.randf_range(1.6, 3.6); low.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * 0.6, s)), Vector3(cos(a) * r, rng.randf_range(-26, -18), sin(a) * r)))
	Art.multi(Art.mesh("cloud0"), mat, low, clouds, [], [], false)
func _scatter(rng: RandomNumberGenerator, n: int, r0: float, r1: float, s0: float, s1: float, av := 3.0) -> Array:
	var o := []; var tries := 0
	while o.size() < n and tries < n * 30:
		tries += 1; var a := rng.randf() * TAU; var r := sqrt(lerpf(r0 * r0, r1 * r1, rng.randf())); var p := Vector3(cos(a) * r, 0, sin(a) * r)
		if p.x > 2.4 and p.x < 10.6 and p.z > -11.5: continue # 시작 자리와 첫 계단
		if Vector2(p.x + 4.2, p.z - 8.4).length() < av: continue
		var s := rng.randf_range(s0, s1); o.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), p))
	return o
func _island() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 11; var fol := Art.skin(Color.WHITE, {"rough": 0.85, "rim": 0.45, "cloth": 1.0}); var g := Node3D.new(); add_child(g)
	Art.inst("island_main", Art.terrain(), g).extra_cull_margin = 4
	Art.multi(Art.mesh("tree_pine"), fol, _scatter(rng, 9, 11.5, 14.2, 0.75, 1.15), g); Art.multi(Art.mesh("tree_round"), fol, _scatter(rng, 4, 11, 13.6, 0.7, 1.0), g); Art.multi(Art.mesh("tree_blossom"), fol, _scatter(rng, 4, 10.5, 13.6, 0.75, 1.05), g)
	Art.multi(Art.mesh("rock0"), Art.terrain(Color.WHITE, Color.BLACK, 0.6), _scatter(rng, 9, 9, 15, 0.35, 1.0), g); Art.multi(Art.mesh("rock1"), Art.terrain(Color.WHITE, Color.BLACK, 0.6), _scatter(rng, 9, 6, 15, 0.2, 0.7), g)
	Art.multi(Art.mesh("bush"), fol, _scatter(rng, 24, 6, 15, 0.5, 1.2), g); Art.multi(Art.mesh("mushroom"), fol, _scatter(rng, 20, 4, 14.5, 0.6, 1.5), g)
	var fx := _scatter(rng, 170, 2.5, 15.2, 0.8, 1.5, 3.0); var fc := []; for i in fx.size(): fc.append([Color(1, 1, 1), Color(1, 0.85, 0.35), Color(1, 0.6, 0.78), Color(0.72, 0.7, 1)][i % 4])
	Art.multi(Art.mesh("flower"), Art.skin(Color.WHITE, {"rough": 0.7}), fx, g, fc, [], false, 45)
	# 풀: 바람에 흔들리고 밟으면 눕는 잎 다발
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in 5:
		var a := b * 2.4; var o := Vector3(cos(a), 0, sin(a)) * 0.07; var d := Vector3(cos(a + 1.2), 0, sin(a + 1.2)) * 0.022; var h := 0.17 + 0.06 * (b % 3); var lean := Vector3(cos(a), 0, sin(a)) * 0.07
		var q := [[o - d, 0.0], [o + d, 0.0], [o + d * 0.7 + lean * 0.35 + Vector3(0, h * 0.6, 0), 0.6], [o - d * 0.7 + lean * 0.35 + Vector3(0, h * 0.6, 0), 0.6], [o + lean + Vector3(0, h, 0), 1.0]]
		for i in [0, 1, 2, 0, 2, 3, 3, 2, 4]: st.set_uv(Vector2(0, q[i][1])); st.set_normal(Vector3.UP); st.add_vertex(q[i][0])
	var gm := st.commit(); var gx := []; var gc := []
	for i in 2600:
		var a := rng.randf() * TAU; var r := sqrt(rng.randf()) * 15.6; var p := Vector3(cos(a) * r, 0, sin(a) * r)
		if p.x > 4.0 and p.x < 8.0 and p.z > 0.2: continue
		gx.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.5)), p)); gc.append(Color(0.52, 0.74, 0.28).lerp(Color(0.74, 0.86, 0.36), rng.randf()))
	grass.append(Art.multi(gm, Art.shader("grass"), gx, g, gc, [], false, 60))
func _isles() -> void:
	# 탑 둘레에 떠 있는 작은 섬들. 구역마다 나무 → 수정으로 바뀜
	var rng := RandomNumberGenerator.new(); rng.seed = 23
	for k in 64:
		var y := -6 + k * 11.6 + rng.randf_range(-3, 3); var zn := clampi(int(y / 102.0), 0, 6); var a := k * 2.399 + rng.randf(); var r := rng.randf_range(32, 74); var s := rng.randf_range(0.6, 1.5); var g := Node3D.new(); g.position = Vector3(-4 + cos(a) * r, y, 8 + sin(a) * r); g.rotation.y = rng.randf() * TAU; g.scale = Vector3.ONE * s; add_child(g); isles.append([g, y, rng.randf() * 6])
		var tint: Color = [Color.WHITE, Color(1.05, 1.05, 1.1), Color(0.62, 0.40, 0.36), Color(0.48, 0.6, 0.9), Color(0.6, 0.38, 0.72), Color(0.95, 0.98, 1.0), Color(0.40, 0.46, 0.48)][zn]; var glow: Color = [Color.BLACK, Color.BLACK, Color(1, 0.28, 0.04), Color(0.1, 0.55, 1), Color(1, 0.1, 0.35), Color(0.2, 0.7, 1), Color(0.2, 1, 0.4)][zn]
		var big := k % 3 == 0; var R := 7.0 if big else 4.2; var i := Art.inst("island_b" if big else "island_a", Art.terrain(tint, glow, 0.2, [0, 0, 0, 0, 0, 1, 2][zn]), g, Vector3.ZERO, false, 260); i.visibility_range_end_margin = 10
		if zn < 2:
			var fol := Art.skin(Color.WHITE, {"rough": 0.85, "rim": 0.45, "cloth": 1.0})
			for j in (5 if big else 3): var b := rng.randf() * TAU; var q := rng.randf() * R * 0.65; Art.inst(["tree_pine", "tree_round", "tree_blossom"][(j + k) % 3], fol, g, Vector3(cos(b) * q, 0, sin(b) * q), false, 190).scale = Vector3.ONE * rng.randf_range(0.7, 1.2)
			if big:
				var pl := PlaneMesh.new(); pl.size = Vector2(2.2, 26); pl.orientation = PlaneMesh.FACE_Z; var f := MeshInstance3D.new(); f.mesh = pl; f.material_override = Art.shader("fall", {"detail": Art.tex("detail")}); f.position = Vector3(0, -13.1, 8.3); f.visibility_range_end = 200; f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(f)
		else:
			for j in (4 if big else 2): var b := rng.randf() * TAU; var q := rng.randf() * R * 0.6; var c := Art.inst("crystal", Art.shader("crystal", {"col": glow, "power": 1.2}), g, Vector3(cos(b) * q, -0.1, sin(b) * q), false, 230); c.scale = Vector3.ONE * rng.randf_range(0.9, 2.6); c.rotation.y = b
func _ambient() -> void:
	var q := QuadMesh.new(); q.size = Vector2(2, 2); var xs := []; var cu := []
	for i in 130: xs.append(Transform3D(Basis(), Vector3(randf() * 26, randf() * 18, randf() * 26))); cu.append(Color(randf(), 0, 0, 0))
	amb_fx = Art.multi(q, Art.shader("ambient", {"tex": Art.tex("p_glow")}), xs, self, [], cu, false); amb_fx.extra_cull_margin = 10000; amb_fx.position = Vector3.ZERO
func tick(dt: float, t: float, p: Vector3, cam: Vector3, snap := false) -> void:
	var f := clampf(p.y / 102.0, 0, 6.999); var i := int(f); var k := smoothstep(0.80, 1.0, f - i); var tz := minf(6, i + k)
	z = tz if snap else z + (tz - z) * minf(1, dt * 1.5); var a: Dictionary = TH[int(z)]; var b: Dictionary = TH[mini(6, int(z) + 1)]; var q := z - int(z)
	var top: Color = a.top.lerp(b.top, q); var hor: Color = a.hor.lerp(b.hor, q); var sc: Color = a.sun.lerp(b.sun, q); var d: Vector3 = a.dir.lerp(b.dir, q).normalized()
	# 4구역 번개
	if z > 2.6 and z < 3.7:
		ft -= dt
		if ft <= 0: ft = randf_range(3.5, 9.0); flash = 1.0
	flash = maxf(0, flash - dt * (6.0 if flash > 0.6 else 1.6))
	var fl := flash * (0.6 + 0.4 * sin(t * 60))
	RenderingServer.global_shader_parameter_set("g_sun", d); RenderingServer.global_shader_parameter_set("g_sun_col", sc); RenderingServer.global_shader_parameter_set("g_sky_top", top); RenderingServer.global_shader_parameter_set("g_sky_hor", hor)
	RenderingServer.global_shader_parameter_set("g_zone", z); RenderingServer.global_shader_parameter_set("g_flash", fl); RenderingServer.global_shader_parameter_set("g_cam", cam); RenderingServer.global_shader_parameter_set("g_player", p)
	env.background_color = hor; env.fog_light_color = hor.lerp(top, 0.18); env.fog_density = lerpf(a.fog, b.fog, q); env.ambient_light_color = a.amb.lerp(b.amb, q); env.ambient_light_energy = lerpf(a.ae, b.ae, q) + fl * 0.5
	sun.light_color = sc; sun.light_energy = lerpf(a.e, b.e, q); sun.basis = Basis.looking_at(-d)
	sky.position = cam; sea.position.x = cam.x; sea.position.z = cam.z; sea.visible = cam.y < 330; clouds.rotation.y += dt * 0.004
	for e in isles: e[0].position.y = e[1] + sin(t * 0.4 + e[2]) * 0.5
