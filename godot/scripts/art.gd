class_name Art
## 모델·재질 묶음. 같은 재질은 한 번만 만듭니다.
static var _m := {}
static var _r := {}
static func _res(p: String) -> Resource: # 한 번 읽은 것은 놓지 않음 (그리는 도중 해제되면 흰 네모로 보임)
	if not _r.has(p): _r[p] = load(p)
	return _r[p]
static func mesh(n: String) -> Mesh: return _res("res://art/models/%s.obj" % n)
static func tex(n: String) -> Texture2D: return _res("res://art/tex/%s.png" % n)
static func icon(n: String) -> Texture2D: return _res("res://art/icons/%s.svg" % n)
static func thumb(n: String) -> Texture2D: return _res("res://art/thumbs/%s.png" % n)
static func shader(n: String, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % n)
	for k in p: m.set_shader_parameter(k, p[k])
	return m
static func skin(tint := Color.WHITE, p := {}) -> ShaderMaterial:
	var key := str(tint) + str(p)
	if not _m.has(key):
		var q := {"tint": tint, "detail": tex("detail")}; q.merge(p); _m[key] = shader("skin", q)
	return _m[key]
static func terrain(tint := Color.WHITE, glow := Color.BLACK, tile := 0.25, snow := 0) -> ShaderMaterial:
	var key := "t" + str(tint) + str(glow) + str(tile) + str(snow)
	if not _m.has(key): _m[key] = shader("terrain", {"tint": tint, "glow": glow, "tile": tile, "snow": float(snow), "detail": tex("detail"), "nmap": tex("grain_n")})
	return _m[key]
static func inst(n: String, mat: Material, par: Node3D, pos := Vector3.ZERO, shadow := true, vis := 0.0) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = mesh(n); i.material_override = mat; i.position = pos
	if not shadow: i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if vis > 0.0: i.visibility_range_end = vis
	par.add_child(i); return i
static func multi(m: Mesh, mat: Material, xf: Array, par: Node3D, cols := [], cust := [], shadow := true, vis := 0.0) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = cols.size() > 0; mm.use_custom_data = cust.size() > 0; mm.mesh = m; mm.instance_count = xf.size()
	var c := Vector3.ZERO
	for t in xf: c += t.origin
	c /= maxf(1.0, xf.size())
	for i in xf.size():
		var t: Transform3D = xf[i]; t.origin -= c; mm.set_instance_transform(i, t)
		if cols.size(): mm.set_instance_color(i, cols[i])
		if cust.size(): mm.set_instance_custom_data(i, cust[i])
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = mat; o.position = c
	if not shadow: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if vis > 0.0: o.visibility_range_end = vis
	par.add_child(o); return o
static func label(t: String, c: Color, size := 0.0052) -> Label3D:
	var l := Label3D.new(); l.text = t; l.modulate = c; l.font_size = 72; l.outline_size = 22; l.outline_modulate = Color(0.04, 0.05, 0.12, 0.95); l.pixel_size = size
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return l
