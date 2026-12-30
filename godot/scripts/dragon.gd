class_name Dragon
extends Node3D
var tilt := Node3D.new(); var w := []; var body: MeshInstance3D
func _ready() -> void:
	add_child(tilt); var m := Art.skin(Color.WHITE, {"rough": 0.4, "rim": 0.8, "cloth": 0.6}); body = Art.inst("dragon", Art.shader("dragon", {"detail": Art.tex("detail")}), tilt, Vector3(0, 0.1, 0))
	for s in [-1.0, 1.0]: var q := Node3D.new(); q.position = Vector3(s * 0.38, 0.52, 0.15); tilt.add_child(q); Art.inst("dragon_wing", m, q).scale = Vector3(s, 1, 1); w.append(q)
func tick(t: float, p: Vector3, face: float, vy: float) -> void:
	position = p; rotation.y = face; tilt.rotation.x = clampf(-vy * 0.03, -0.4, 0.4); var f := sin(t * (13.0 if vy > 2 else 7.0)); tilt.position.y = -f * 0.08
	for i in 2: w[i].rotation.z = (1 if i else -1) * (0.22 + f * 0.62); w[i].rotation.y = (1 if i else -1) * cos(t * (13.0 if vy > 2 else 7.0)) * 0.15
