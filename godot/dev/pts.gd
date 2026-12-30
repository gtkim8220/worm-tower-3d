extends SceneTree
func _init() -> void:
	var t := Tower.new(); root.add_child(t)
	await process_frame
	print("PTS", JSON.stringify(Array(t.pts).map(func(p: Vector3) -> Array: return [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)])), "END"); quit()
