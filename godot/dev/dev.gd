extends Node
## 개발용(디버그 빌드에서만, 내보내기에서는 제외): --shots=폴더 이면 정해진 장면을 찍고 끝냄
var g: Node; var out := ""; var only := ""
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): out = a.substr(8)
		if a.begins_with("--only="): only = a.substr(7)
	if out != "": _run()
func want(n: String) -> bool: return only == "" or n in only.split(",")
func shot(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
func wait(s: float) -> void: await get_tree().create_timer(s).timeout
func at(s: int, yaw_off := PI, pitch := 0.42, wd := 9) -> void:
	var p: Vector3 = g.tower.pos(s); var p2: Vector3 = g.tower.pos(s + 1); g.P = p + Vector3(0, 0.02, 0); g.vy = 0; g.step = s; g.best = maxi(g.best, s); g.tier = D.zone_of(g.best); g.grace = 1e9; g.w_delay = 0; g.w_stun = 0; g.net.url = ""; g.face = atan2(p2.x - p.x, p2.z - p.z); g.yaw = g.face + yaw_off; g.pitch = pitch; g.man_t = 1e9; g.wi = s - wd; g.last_st = g._stage(); g.w_ds = 0; g.w_dst = 1e9; g.hud._tt = 0; g.hud._bt = 0; g.sec_seen[s / 21] = true; g.zone_seen = s; g.invis_t = 0
	for i in 13: g.worm.seg[i] = g.tower.pos(g.wi - i * 0.7) + Vector3(0, 0.7, 0)
	g.inv = {"slap": 2, "speed": 1, "banana": 3, "freeze": 1}; g.sel = "slap"; g.world.z = clampf(p.y / 102.0, 0, 6); g.cpos = g.P + Vector3(sin(g.yaw) * 9, 5, cos(g.yaw) * 9)
func scene(n: String, s: int, y := PI, pi := 0.42, wd := 9, w := 0.9) -> void:
	if not want(n): return
	at(s, y, pi, wd); var t := 0.0
	while t < w: g.wi = s - wd; t += get_process_delta_time(); await get_tree().process_frame
	await shot(n)
func foe(n: String, s: int, ds: int) -> void:
	if not want(n): return
	at(s, 0.45, 0.62, 5); var t := 0.0
	while t < 0.8: g.wi = s - 5; g.w_ds = ds; g.w_dst = 9.0; t += get_process_delta_time(); await get_tree().process_frame
	await shot(n)
func _run() -> void:
	Engine.max_fps = 60; g.nick = "테스터"; g.set_nick("테스터"); g.look = [1, 1, 0, 1, 0, 1]; g.apply_look(); g.sfx.muted = true; g.shop.refresh(); await wait(1.0)
	if want("shop"): await shot("shop")
	for k in 3: if want("shop%d" % (k + 1)): g.wallet = 60000; g.shop.tab = k + 1; g.shop.layout(); g.shop.refresh(); await wait(0.3); await shot("shop%d" % (k + 1))
	g.go(); await wait(1.4); if want("start"): await shot("start")
	await scene("z1", 30); await scene("room", 118); await scene("z2", 300); await scene("z3", 520); await scene("z4", 706); await scene("z5", 926)
	await scene("worm", 110, 0.45, 0.78, 5); await scene("boss", 900, 0.5, 0.80, 6); await scene("van", 72); await scene("lift", 300 + 45); await scene("top", 1420); await scene("z6", 1100); await scene("z7", 1300); await scene("yeti", 1158, 0.45, 0.62, 5); await scene("ghost", 1310, 0.45, 0.62, 5); await foe("roll", 1158, 2); await foe("fade", 1310, 1); await foe("lunge", 1310, 2)
	if want("foes"): # 추격자 셋을 시작 섬에 나란히
		at(0); await wait(0.6); g.set_process(false); g.hud.hide(); g.me.visible = false; var c := Vector3(-1.0, 1.9, -10.5); g.cam.position = c; g.cam.look_at(c + Vector3(0, -0.12, 1)); var tt := 0.0
		for q in 3:
			tt = 0.0
			while tt < 1.0:
				var dl := get_process_delta_time(); tt += dl; g.T += dl; var ds: int = q
				g.worm.visible = true; g.worm.tick(dl, g.T, c + Vector3(3.4, -1.9, 6.2), c, 3, ds, false, false, 0.4)
				for k in [1, 2]: g.foes[k].visible = true; g.foes[k].tick(dl, g.T, c + Vector3(0.2 if k == 1 else -3.0, -1.9, 5.8), c, ds, false, false, 0.5)
				await get_tree().process_frame
			await shot("foes%d" % q)
		g.set_process(true); g.hud.show(); g.me.visible = true
	if want("dragon"): at(260, PI + 0.7, 0.25); g.riding = true; g.P.y += 3; g.vy = 4; await wait(0.8); await shot("dragon"); g.riding = false
	if want("look"): g.look = [0, 3, 4, 7, 5, 0]; g.X = [2, 4, 6]; g.apply_look(); at(60, 0.4, 0.15); g.dist = 5; await wait(0.7); await shot("look")
	if want("perf"):
		at(300); g.dev = self; Engine.max_fps = 0; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		for k in ["all", "tiny", "tiny-nohud", "tiny-notower", "back", "nossao", "noshadow", "nomsaa", "q1", "q0"]:
			match k:
				"tiny": get_viewport().scaling_3d_scale = 0.1
				"tiny-nohud": g.hud.hide(); g.hud.set_process(false)
				"tiny-notower": g.tower.visible = false; g.world.visible = false
				"back": g.tower.visible = true; g.world.visible = true; g.hud.show(); get_viewport().scaling_3d_scale = 1.0
				"nossao": g.world.env.ssao_enabled = false
				"noshadow": g.world.sun.shadow_enabled = false
				"nomsaa": get_viewport().msaa_3d = 0
				"q1": g.world.sun.shadow_enabled = true; g.q = 1; g._apply_q()
				"q0": g.q = 0; g._apply_q()
			await wait(0.3); var n := Engine.get_process_frames(); var t0 := Time.get_ticks_usec(); await wait(1.0); print("[t] ", k, " fps ", (Engine.get_process_frames() - n) * 1e6 / (Time.get_ticks_usec() - t0), " cpu ms ", Performance.get_monitor(Performance.TIME_PROCESS) * 1000)
	print("[t] fps ", Engine.get_frames_per_second(), " draw ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " prim ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)); get_tree().quit()
