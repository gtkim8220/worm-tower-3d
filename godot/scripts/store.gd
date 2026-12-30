class_name Store
## 저장: 웹에서는 기존 게임과 같은 localStorage 열쇠(wt, wtn, wtl, wtc, wtm)를 그대로 써서 지갑과 꾸미기가 이어짐
static var _f: ConfigFile
static func _cfg() -> ConfigFile:
	if not _f: _f = ConfigFile.new(); _f.load("user://save.cfg")
	return _f
static func read(k: String) -> String:
	if OS.has_feature("web"):
		var v: Variant = JavaScriptBridge.eval("(()=>{try{return localStorage.getItem(%s)||''}catch(e){return ''}})()" % JSON.stringify(k)); return v if typeof(v) == TYPE_STRING else ""
	return _cfg().get_value("s", k, "")
static func write(k: String, v: String) -> void:
	if OS.has_feature("web"): JavaScriptBridge.eval("try{localStorage.setItem(%s,%s)}catch(e){}" % [JSON.stringify(k), JSON.stringify(v)]); return
	_cfg().set_value("s", k, v); _cfg().save("user://save.cfg")
static func read_json(k: String) -> Variant: var s := read(k); return JSON.parse_string(s) if s != "" else null
