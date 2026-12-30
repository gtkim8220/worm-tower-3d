class_name Fx
extends Node3D
## 파티클 묶음: 그림 종류마다 멀티메시 하나로 그림
const KINDS := ["p_soft", "p_star", "p_heart", "p_puff", "p_ring", "p_glow"]
const CAP := 160
class P:
	var p: Vector3; var v: Vector3; var c: Color; var t := 0.0; var life := 1.0; var s := 0.1; var g := 2.5; var r := 0.0; var vr := 0.0; var grav := 0.0
var pools := {}
func _ready() -> void:
	for k in KINDS:
		var q := QuadMesh.new(); q.size = Vector2(2, 2); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = CAP; mm.visible_instance_count = 0; mm.custom_aabb = AABB(Vector3(-3000, -3000, -3000), Vector3(6000, 6000, 6000))
		var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = Art.shader("particle", {"tex": Art.tex(k), "add": 1.2 if k in ["p_star", "p_glow", "p_ring"] else 0.0}); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.sorting_offset = 40; add_child(i); pools[k] = [mm, []]
func add(k: String, p: Vector3, v: Vector3, c: Color, life: float, s: float, grow := 2.5, grav := 0.0) -> void:
	var a: Array = pools[k][1]
	if a.size() >= CAP: a.pop_front()
	var q := P.new(); q.p = p; q.v = v; q.c = c; q.life = life; q.s = s; q.g = grow; q.grav = grav; q.r = randf() * TAU if k in ["p_puff", "p_star"] else 0.0; q.vr = randf_range(-2, 2) if k in ["p_puff", "p_star"] else 0.0; a.append(q)
## 기존 puff()와 같은 인자: 위치, 색, 개수, 퍼지는 속도, 지속 시간, 위로 뜨는 속도
func puff(p: Vector3, c: Color, n: int, sp: float, life: float, up: float, kind := "p_puff", size := 0.17) -> void:
	for i in n: var a := randf() * TAU; var r := sp * randf_range(0.4, 1.2); add(kind, p, Vector3(cos(a) * r, up * randf_range(0.5, 1.5), sin(a) * r), c, life * randf_range(0.7, 1.3), size * randf_range(0.7, 1.35))
func ring(p: Vector3, c: Color, s := 0.4, life := 0.45, grow := 5.0) -> void: add("p_ring", p, Vector3.ZERO, c, life, s, grow)
func tick(dt: float) -> void:
	for k in pools:
		var mm: MultiMesh = pools[k][0]; var a: Array = pools[k][1]; var n := 0; var dead := false
		for q: P in a:
			q.t += dt; var u := q.t / q.life
			if u >= 1: dead = true; continue
			q.p += q.v * dt; q.v *= maxf(0, 1 - dt * 3); q.v.y -= q.grav * dt; q.r += q.vr * dt; var s := q.s * (1 + u * q.g) * (1.0 if u > 0.08 else 0.4 + u * 7.5); mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(s, s, s)), q.p)); var c := q.c; c.a *= (1 - u) * (1 - u * 0.4); mm.set_instance_color(n, c); mm.set_instance_custom_data(n, Color(q.r, 0, 0, 0)); n += 1
		mm.visible_instance_count = n
		if dead: pools[k][1] = a.filter(func(q: P) -> bool: return q.t < q.life)
func clear() -> void:
	for k in pools: pools[k][1] = []; pools[k][0].visible_instance_count = 0
