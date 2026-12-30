class_name Foe
extends Node3D
## 6구역 설인 꽁꽁이(1)와 7구역 유령왕 부우(2). 판정과 속도는 먹보와 같은 규칙을 쓰고 생김새·움직임만 다름
var k := 1; var rig := Node3D.new(); var mat: ShaderMaterial; var arms := []; var legs := []; var eyes := []; var ball: MeshInstance3D; var bm: ShaderMaterial; var crown: MeshInstance3D; var ice: MeshInstance3D; var label: Label3D; var light := OmniLight3D.new()
var ry := 0.0; var ph := 0.0; var fade := 0.0; var roll := 0.0; var lean := 0.0; var lp := Vector3.ZERO; var spd := 0.0; var parts := []
func _init(kind := 1) -> void: k = kind
func _ready() -> void:
	add_child(rig); mat = Art.shader("skin", {"detail": Art.tex("detail"), "rough": 0.8 if k == 1 else 0.35, "rim": 0.7, "cloth": 0.9 if k == 1 else 0.2}); var em := Art.skin(Color.WHITE, {"rough": 0.08, "em": Color(1, 0.9, 0.3), "em_v": 0.0 if k == 1 else 0.9})
	if k == 1:
		Art.inst("yeti_body", mat, rig)
		for s in [-1.0, 1.0]:
			var a := Node3D.new(); a.position = Vector3(s * 0.52, 1.28, 0.02); rig.add_child(a); Art.inst("yeti_arm", mat, a).scale = Vector3(s, 1, 1); arms.append(a)
			legs.append(Art.inst("yeti_leg", mat, rig, Vector3(s * 0.27, 0, 0))); eyes.append(Art.inst("yeti_eye", em, rig, Vector3(s * 0.14, 1.63, 0.50), false))
		bm = Art.shader("skin", {"detail": Art.tex("detail"), "rough": 0.6, "rim": 0.8, "cloth": 0.8}); ball = Art.inst("yeti_ball", bm, self, Vector3(0, 1.0, 0)); ball.visible = false
	else:
		Art.inst("ghost_body", mat, rig); mat.set_shader_parameter("em", Color(0.2, 1.0, 0.5)); mat.set_shader_parameter("em_v", 0.22)
		for s in [-1.0, 1.0]: eyes.append(Art.inst("ghost_eye", em, rig, Vector3(s * 0.20, 0.28, 0.52), false))
		crown = Art.inst("ghost_crown", Art.skin(Color.WHITE, {"rough": 0.22, "metal": 0.4, "rim": 0.8, "em": Color(1, 0.7, 0.2), "em_v": 0.25}), rig, Vector3(0, 0.62, 0)); light.light_color = Color(0.3, 1, 0.5); light.omni_range = 6; light.light_energy = 1.3; add_child(light); light.position.y = 1.2
	label = Art.label(D.FOE[k][0], Color(0.72, 0.93, 1) if k == 1 else Color(0.5, 1, 0.65), 0.0078); label.position.y = 2.75; add_child(label)
	var sm := BoxMesh.new(); sm.size = Vector3(2.0, 2.5, 1.8); ice = MeshInstance3D.new(); ice.mesh = sm; ice.position.y = 1.15; ice.rotation = Vector3(0.05, 0.4, 0.04); var im := StandardMaterial3D.new(); im.albedo_color = Color(0.55, 0.85, 1.0, 0.42); im.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; im.roughness = 0.05; im.rim_enabled = true; im.rim = 1.0; im.emission_enabled = true; im.emission = Color(0.15, 0.4, 0.7); ice.material_override = im; ice.visible = false; ice.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(ice)
	scale = Vector3.ONE * 1.12
## w: 발밑, tgt: 바라볼 곳, ds: 1 돌진 준비, 2 돌진
func tick(dt: float, t: float, w: Vector3, tgt: Vector3, ds: int, stun: bool, frz: bool, near: float) -> void:
	var v := Vector2(w.x - lp.x, w.z - lp.z).length() / maxf(dt, 1e-3) if lp.distance_to(w) < 4 else 0.0; lp = w; spd += (minf(v, 16) - spd) * minf(1, dt * 8); position = w
	if not stun: ry = lerp_angle(ry, atan2(tgt.x - w.x, tgt.z - w.z), minf(1, dt * 12))
	rig.rotation.y = ry; mat.set_shader_parameter("tint", Color(0.6, 0.85, 1.1) if frz else Color.WHITE); ice.visible = frz; ph += dt * (2.0 + spd * 1.1) * (0.0 if stun else 1.0)
	if k == 1:
		var m := clampf(spd / 5, 0.0, 1.0); var hop := absf(sin(ph)) * 0.10 * m; lean += ((0.16 * m if ds != 1 else -0.22) - lean) * minf(1, dt * 8); rig.position.y = hop; rig.rotation.x = lean; rig.rotation.z = sin(ph) * 0.06 * m
		for i in 2:
			var s := -1.0 if i == 0 else 1.0; var sw := sin(ph + i * PI)
			legs[i].position = Vector3(s * 0.27, maxf(0, sw) * 0.16 * m, -cos(ph + i * PI) * 0.26 * m); legs[i].rotation.x = -sw * 0.25 * m
			# 가까워지면 두 팔을 앞으로 뻗음, 돌진 준비 때는 만세
			var up := 2.7 + sin(t * 30) * 0.12 if ds == 1 else near * 1.25; arms[i].rotation = Vector3(-up + sw * 0.75 * m * (1 - near * 0.7), 0, s * (0.12 + 0.25 * near + (0.35 if ds == 1 else 0.0)))
		var on := ds == 2 and not stun; ball.visible = on; rig.visible = not on; label.position.y = 2.75
		if on: roll += dt * 12; ball.rotation = Vector3(roll, 0, 0); ball.basis = Basis(Vector3.UP, ry) * Basis(Vector3.RIGHT, roll); ball.scale = Vector3.ONE * 1.15; ball.position.y = 1.05 + absf(sin(roll)) * 0.12
	else:
		var hide_to := 0.93 if ds == 1 else 0.12 if ds == 2 else 0.30; fade += (hide_to - fade) * minf(1, dt * 5); mat.set_shader_parameter("ghost", 0.0 if frz else fade)
		var bob := sin(t * 2.2) * 0.12 if not stun else 0.0; rig.position.y = 1.25 + bob; lean += ((0.55 if ds == 2 else 0.12 + clampf(spd / 14, 0, 0.25)) - lean) * minf(1, dt * 6); rig.rotation.x = lean; rig.rotation.z = sin(t * 1.7) * 0.07
		var g := (1.0 + 0.22 * near) * (1.18 if ds == 2 else 1.0); var q := sin(t * 5.0) * 0.03; rig.scale = Vector3(g * (1 + q), g * (1 - q), g * (1 + q)); mat.set_shader_parameter("em_v", 0.6 if ds == 2 else 0.22)
		light.light_energy = (0.3 if ds == 1 else 2.6 if ds == 2 else 1.3); crown.position = Vector3(0, 0.62 + absf(sin(t * 4.4)) * 0.03, -0.02); crown.rotation.y = t * 0.6; crown.visible = ds != 1; label.visible = ds != 1
	for i in 2: eyes[i].rotation.z = t * 8 * (1 if i else -1) if stun and not frz else 0.0; eyes[i].scale.y = 0.12 if fmod(t, 3.1) < 0.12 and not stun else 1.0
