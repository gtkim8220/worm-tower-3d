class_name Pet
extends Node3D
## 펫 6종. 주인 뒤를 따라다님(위치 계산은 기존과 같음)
var k := 1; var b := Node3D.new(); var p := Vector3.INF; var ph := 0.0; var ry := 0.0; var tail: Node3D; var wg := []; var seg := []
func _ready() -> void:
	add_child(b); var m: Material = Art.shader("slime") if k == 4 else Art.skin(Color.WHITE, {"rough": 0.6, "rim": 0.8, "cloth": 0.6 if k < 4 else 0.0}); Art.inst("pet%d" % k, m, b)
	if k == 2 or k == 3: tail = Art.inst("pet%d_tail" % k, m, b, Vector3(0, 0.36, -0.3))
	if k == 5:
		for i in 5: var s := Art.inst("pet5_seg", m, b, Vector3(0, 0.15, -0.16 * (i + 1))); s.scale = Vector3.ONE * (1.0 - i * 0.13); seg.append(s)
	if k == 6:
		for s in [-1.0, 1.0]: var w := Node3D.new(); w.position = Vector3(s * 0.12, 0.1, 0); b.add_child(w); Art.inst("pet6_wing", Art.skin(Color.WHITE, {"rough": 0.5, "rim": 0.6}), w).scale = Vector3(s, 1, 1); wg.append(w)
func tick(o: Vector3, face: float, dt: float, t: float, vis: bool) -> void:
	visible = vis; var f := Vector3(sin(face), 0, cos(face)); var tg := o - f * 1.05 + Vector3(f.z, 0, -f.x) * 0.7
	if k == 6: tg.y = o.y + 1.5 + sin(t * 2.2) * 0.15
	if p == Vector3.INF or Vector2(tg.x - p.x, tg.z - p.z).length() > 9 or absf(tg.y - p.y) > 6: p = tg
	var q := minf(1, dt * 4.5); var mx := (tg.x - p.x) * q; var mz := (tg.z - p.z) * q; p.x += mx; p.z += mz; p.y += (tg.y - p.y) * minf(1, dt * 9)
	var sp := Vector2(mx, mz).length() / maxf(dt, 0.001); ph += dt * (13.0 if sp > 0.4 else 2.0); var want := atan2(mx, mz) if sp > 0.4 else atan2(o.x - p.x, o.z - p.z); ry += wrapf(want - ry, -PI, PI) * minf(1, dt * 8); var hop := 0.0
	if k == 4: var c := absf(sin(t * 4.5)); hop = c * 0.32; var w := 1 - c; b.scale = Vector3(1 + w * 0.2, 1 - w * 0.24, 1 + w * 0.2)
	elif k == 5:
		b.scale.z = 1 + sin(t * 7) * 0.06
		for i in seg.size(): seg[i].position.x = sin(t * 7 - i * 0.9) * 0.07; seg[i].position.y = 0.15 - i * 0.012 + absf(sin(t * 7 - i * 0.9)) * 0.03
	elif k != 6: hop = absf(sin(ph)) * minf(sp, 5) / 5 * 0.22; b.rotation.x = -cos(ph) * 0.16 * minf(sp, 5) / 5; var z := 1 + 0.02 * sin(t * 3); b.scale = Vector3(1, z, 1)
	if tail: tail.rotation = Vector3(0, 0, sin(t * (14.0 if k == 2 else 4.0)) * (0.6 if k == 2 else 0.28))
	for i in wg.size(): wg[i].rotation.z = (1 if i else -1) * (0.15 + sin(t * 14) * 0.65)
	position = Vector3(p.x, p.y + hop, p.z); rotation.y = ry
