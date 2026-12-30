class_name Worm
extends Node3D
## 먹보: 부드럽게 휘는 한 덩어리 몸통 + 입 벌린 머리. 단계가 오르면 가시, 보스는 뿔과 붉은 눈
var seg := PackedVector3Array(); var head := Node3D.new(); var body := MeshInstance3D.new(); var mat: ShaderMaterial; var hm: ShaderMaterial; var spikes := []; var horns := []; var pup := []; var eyes := []; var eyem: ShaderMaterial; var label: Label3D; var vs := 1.0; var ice: MeshInstance3D; var chomp := 0.0; var light := OmniLight3D.new(); var ry := 0.0
func _ready() -> void:
	for i in 13: seg.append(Vector3(6, 0.7, -10 - i * 0.42))
	mat = Art.shader("worm", {"detail": Art.tex("detail"), "nmap": Art.tex("grain_n")}); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var R := 96; var S := 18
	for r in R + 1:
		for s in S + 1: st.set_uv(Vector2(s / float(S), r / float(R))); st.set_normal(Vector3.UP); st.set_tangent(Plane(1, 0, 0, 1)); st.add_vertex(Vector3(s, r, 0) * 0.01)
	for r in R:
		for s in S: var a := r * (S + 1) + s; var c := a + S + 1; st.add_index(a); st.add_index(c); st.add_index(a + 1); st.add_index(a + 1); st.add_index(c); st.add_index(c + 1)
	body.mesh = st.commit(); body.material_override = mat; body.custom_aabb = AABB(Vector3(-12, -12, -12), Vector3(24, 24, 24)); add_child(body); add_child(head)
	hm = Art.shader("skin", {"detail": Art.tex("detail"), "rough": 0.38, "rim": 0.7, "cloth": 0.5}); Art.inst("worm_head", hm, head); eyem = Art.shader("skin", {"rough": 0.08, "rim": 0.3})
	for s in [-1.0, 1.0]:
		var e := Node3D.new(); e.position = Vector3(s * 0.29, 0.42, 0.44); head.add_child(e); Art.inst("worm_eye", eyem, e); var p := Art.inst("worm_pupil", Art.skin(Color.WHITE, {"rough": 0.08}), e, Vector3.ZERO, false); eyes.append(e); pup.append(p)
		var h := Art.inst("worm_horn", Art.skin(Color.WHITE, {"rough": 0.35, "rim": 0.7}), head, Vector3(s * 0.40, 0.46, 0.05)); h.scale = Vector3(s, 1, 1) * 1.15; h.visible = false; horns.append(h)
	for i in range(1, 12): var c := Art.inst("worm_spike", Art.skin(Color.WHITE, {"rough": 0.4, "rim": 0.6}), self); c.visible = false; spikes.append(c)
	label = Art.label("먹보", Color(1, 0.42, 0.42), 0.0062); label.position.y = 1.5; head.add_child(label); light.light_color = Color(1, 0.15, 0.1); light.omni_range = 7; light.light_energy = 0; head.add_child(light)
	var sm := BoxMesh.new(); sm.size = Vector3(1.9, 1.8, 1.9); ice = MeshInstance3D.new(); ice.mesh = sm; ice.rotation = Vector3(0.1, 0.5, 0.06); var im := StandardMaterial3D.new(); im.albedo_color = Color(0.55, 0.85, 1.0, 0.42); im.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; im.roughness = 0.05; im.rim_enabled = true; im.rim = 1.0; im.emission_enabled = true; im.emission = Color(0.15, 0.4, 0.7); ice.material_override = im; ice.visible = false; ice.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; head.add_child(ice)
## w: 머리 발밑, tgt: 바라볼 곳, st: 단계 1~3, ds: 돌진 상태, stun: 기절 중, frz: 얼음
func tick(dt: float, t: float, w: Vector3, tgt: Vector3, st: int, ds: int, stun: bool, frz: bool, near: float) -> void:
	vs += ([0.0, 1.0, 1.25, 1.5][st] - vs) * minf(1, dt * 1.5); var h := w + Vector3(0, 0.7 * vs, 0)
	if ds == 1: h += Vector3(randf() - 0.5, 0, randf() - 0.5) * 0.3
	seg[0] = h
	for i in range(1, 13): var d := seg[i] - seg[i - 1]; var l := d.length(); seg[i] = seg[i - 1] + (d / l * minf(0.42 * vs, l) if l > 1e-4 else Vector3(0, 0, -0.01))
	position = h; var loc := PackedVector3Array(); var ph := t * (25.0 if ds == 2 else 9.0) * (0.15 if stun else 1.0)
	for i in 13: var q := seg[i] - h; q.y += sin(ph - i * 0.8) * 0.06 * vs * minf(1, i * 0.4); loc.append(q)
	mat.set_shader_parameter("pts", loc); mat.set_shader_parameter("size", vs); mat.set_shader_parameter("phase", ph)
	ry = lerp_angle(ry, atan2(tgt.x - w.x, tgt.z - w.z), minf(1, dt * 14)); head.rotation = Vector3(-clampf((tgt.y - w.y) * 0.10, -0.35, 0.35) + sin(ph * 0.5) * 0.05, ry, sin(ph * 0.5 + 1) * 0.07)
	chomp += dt * (3.0 + near * 9.0); var ch := (sin(chomp) * 0.5 + 0.5) * (0.05 + near * 0.10) if not stun else 0.0; var q := 1 + sin(ph) * 0.045; head.scale = Vector3(q - ch * 0.4, 1 / q + ch, q) * vs
	var em := Color(0.05, 0.22, 0.42) if frz else (Color(0.65, 0.02, 0.0) if sin(t * 30) > 0 else Color(0.12, 0, 0)) if ds == 1 else Color(0.42, 0.02, 0.0) if ds == 2 else Color(0.10, 0.0, 0.015) if st == 3 else Color.BLACK
	mat.set_shader_parameter("em", em); hm.set_shader_parameter("em", em); hm.set_shader_parameter("em_v", 1.0); var tn := Color(0.62, 0.42, 0.52) if st == 3 else Color(0.86, 0.74, 0.86) if st == 2 else Color.WHITE
	if frz: tn = Color(0.6, 0.85, 1.1)
	mat.set_shader_parameter("tint", tn); hm.set_shader_parameter("tint", tn); eyem.set_shader_parameter("tint", Color(1, 0.35, 0.25) if st == 3 else Color.WHITE); eyem.set_shader_parameter("em", Color(1, 0.05, 0.03)); eyem.set_shader_parameter("em_v", 1.2 if st == 3 else 0.0)
	light.light_energy = 2.5 if ds == 1 else 3.0 if ds == 2 else 1.2 if st == 3 else 0.0; light.visible = light.light_energy > 0
	for i in spikes.size():
		var c: Node3D = spikes[i]; c.visible = st >= 2
		if c.visible: var j := i + 1; var g := (loc[j - 1] - loc[j]).normalized(); var r := (0.40 - j * 0.0135) * 1.5 * vs * sqrt(clampf((12 - j) / 1.6, 0, 1)); var sd := Vector3.UP.cross(g).normalized(); var u := g.cross(sd); c.transform = Transform3D(Basis(sd, u, g).scaled(Vector3.ONE * vs * (1.15 - j * 0.06)), loc[j] + u * r * 0.93)
	for n in horns: n.visible = st == 3
	for i in 2: pup[i].rotation = Vector3(0.12, (0.12 if i == 0 else -0.12), 0) if not stun else Vector3(sin(t * 9 + i * PI) * 0.7, cos(t * 9 + i * PI) * 0.7, 0)
	ice.visible = frz; label.text = ["", "먹보", "먹보 2단계", "보스 먹보"][st]
