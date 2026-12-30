class_name Net
extends Node
## 멀티플레이: 서버 /ws 와 기존과 같은 메시지로 상태를 주고받음
var ws: WebSocketPeer; var me := ""; var peers := {}; var mine := {}; var url := ""; var wait := 0.0; var up := false; var hid_at := 0; var _cb: Variant
func start(u: String) -> void:
	url = u
	if url == "": return
	_open()
	if OS.has_feature("web"): _cb = JavaScriptBridge.create_callback(_vis); JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", _cb)
func _open() -> void:
	ws = WebSocketPeer.new(); ws.inbound_buffer_size = 1 << 20; ws.outbound_buffer_size = 1 << 18; ws.max_queued_packets = 8192; up = false; me = ""; peers = {}
	if ws.connect_to_url(url) != OK: ws = null; wait = 2.0
func _vis(_a: Array) -> void: # 탭이 가려지면 게임이 멈추므로, 방장을 넘길 수 있게 바로 알림
	var h: bool = JavaScriptBridge.get_interface("document").hidden
	mine["v"] = 0 if h else 1; send({})
	if h: hid_at = Time.get_ticks_msec()
	elif hid_at and Time.get_ticks_msec() - hid_at > 5000 and ws: ws.close(); ws = null; peers = {}; me = ""; up = false; wait = 0.05 # 밀린 메시지를 버리고 새로 접속
	if not h: hid_at = 0
func send(p: Dictionary) -> void:
	for k in p:
		if p[k] == null: mine.erase(k)
		else: mine[k] = p[k]
	if ws and ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		var d := mine.duplicate()
		if p.has("hw") and p.hw == null: d["hw"] = null
		ws.send_text(JSON.stringify({"t": "p", "d": d}))
func _process(dt: float) -> void:
	if url == "": return
	if ws == null:
		wait -= dt
		if wait <= 0: _open()
		return
	ws.poll(); var s := ws.get_ready_state()
	if s == WebSocketPeer.STATE_CLOSED: ws = null; me = ""; peers = {}; up = false; wait = 2.0; return
	while ws.get_available_packet_count() > 0:
		var m: Variant = JSON.parse_string(ws.get_packet().get_string_from_utf8())
		if typeof(m) != TYPE_DICTIONARY: continue
		match m.get("t"):
			"hello":
				me = str(m.get("me", "")); up = true; peers = {}
				if typeof(m.get("peers")) == TYPE_DICTIONARY:
					for k in m.peers:
						if typeof(m.peers[k]) == TYPE_DICTIONARY: peers[k] = m.peers[k]
				send({})
			"p":
				if typeof(m.get("id")) == TYPE_STRING: peers[m.id] = m.d if typeof(m.get("d")) == TYPE_DICTIONARY else {}
			"leave": peers.erase(m.get("id"))
