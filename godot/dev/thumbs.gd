extends Node3D
## 상점 아이콘을 게임 모델로 직접 렌더링 (개발용): godot --path godot res://dev/thumbs.tscn
func _ready() -> void:
	RenderingServer.global_shader_parameter_set("g_sun", Vector3(0.4, 0.7, 0.5)); var l := []
	for i in ["slap", "speed", "banana", "totem", "freeze", "boots", "grapple", "invis", "jet", "box"]: l.append(["it_" + i, "it_" + i])
	l.append(["it_dragon", "dragon"]); for k in range(6, 10): l.append(["c_a%d" % k, "ac%d" % k])
	l.append(["c_b1", "cape"]); l.append(["c_b2", "wing_butterfly"]); l.append(["c_b3", "wing_angel"]); l.append(["c_t1", "it_star"]); l.append(["c_t2", "it_heart"]); l.append(["c_t3", "it_flame"]); l.append(["c_t4", "it_rainbow"])
	for k in range(1, 7): l.append(["c_p%d" % k, "PET%d" % k])
	for e in l: await shoot(e[0], e[1])
	get_tree().quit()
func shoot(n: String, m: String) -> void:
	var v := SubViewport.new(); v.size = Vector2i(384, 384); v.transparent_bg = true; v.own_world_3d = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v); var r := Node3D.new(); v.add_child(r)
	var en := Environment.new(); en.background_mode = Environment.BG_COLOR; en.background_color = Color(0, 0, 0, 0); en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; en.ambient_light_color = Color(0.75, 0.8, 1); en.ambient_light_energy = 0.75; en.tonemap_mode = Environment.TONE_MAPPER_FILMIC; en.tonemap_white = 1.5; var we := WorldEnvironment.new(); we.environment = en; v.add_child(we)
	for d in [[Vector3(-0.5, -0.8, -0.7), 1.5, Color(1, 0.95, 0.85)], [Vector3(0.8, -0.1, 0.5), 0.8, Color(0.6, 0.75, 1)]]: var s := DirectionalLight3D.new(); s.light_energy = d[1]; s.light_color = d[2]; v.add_child(s); s.look_at_from_position(Vector3.ZERO, d[0])
	var p := {"rough": 0.3, "rim": 0.8}; var o := Node3D.new(); r.add_child(o); var ry := 0.45
	if m.begins_with("PET"): var q := Pet.new(); q.k = int(m[3]); o.add_child(q); ry = 0.55
	elif m == "cape": var c := Char.new(); o.add_child(c); c.build([1, 0, 0, 0, 0, 0], 1); ry = PI - 0.5; c.animate(0.01, 0, 0, true, 0)
	elif m.begins_with("wing"):
		for s in [-1.0, 1.0]: Art.inst(m, Art.skin(Color.WHITE, {"rough": 0.4, "rim": 1.0}), o, Vector3(s * 0.04, 0, 0)).scale = Vector3(s, 1, 1)
		ry = 0.0
	elif m == "it_freeze": Art.inst(m, Art.shader("crystal", {"col": Color(0.35, 0.8, 1), "power": 1.0}), o)
	elif m == "dragon": var g := Dragon.new(); o.add_child(g); g.tick(0.25, Vector3.ZERO, 0, 0); ry = 0.7
	else:
		if m == "it_star": p["em"] = Color(1, 0.8, 0.3); p["em_v"] = 0.4
		var tn := Color(1, 0.8, 0.25) if m == "it_star" else Color(1, 0.2, 0.42) if m == "it_heart" else D.col(D.HAIRC[1]) if m == "ac7" else Color.WHITE; Art.inst(m, Art.skin(tn, p), o)
	r.rotation = Vector3(0.18, ry, 0); await get_tree().process_frame; var bb := AABB(); var first := true
	for i in o.find_children("*", "MeshInstance3D", true, false): var b: AABB = i.global_transform * i.get_aabb(); bb = b if first else bb.merge(b); first = false
	var cm := Camera3D.new(); cm.projection = Camera3D.PROJECTION_ORTHOGONAL; cm.size = maxf(bb.size.x, bb.size.y) * 1.06; if m == "dragon": cm.size *= 0.72
	v.add_child(cm); cm.position = bb.get_center() + Vector3(0, 0, 12); cm.far = 40; cm.current = true
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw; var im := v.get_texture().get_image(); im.resize(160, 160, Image.INTERPOLATE_LANCZOS); im.save_png(ProjectSettings.globalize_path("res://art/thumbs/%s.png" % n)); v.queue_free()
