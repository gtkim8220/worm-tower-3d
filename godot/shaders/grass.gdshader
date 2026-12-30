shader_type spatial;
render_mode cull_disabled, shadows_disabled;
global uniform vec3 g_player;
varying float k; varying vec3 tc;
void vertex() {
	k = UV.y; tc = COLOR.rgb; vec3 p = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float w = sin(TIME * 1.7 + p.x * 0.7 + p.z * 0.5) * 0.10 + sin(TIME * 3.9 + p.x * 2.0) * 0.035;
	vec3 wv = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec2 a = p.xz - g_player.xz; float l = length(a);
	vec2 push = l < 0.9 && abs(g_player.y) < 0.6 ? a / max(l, 0.05) * (0.9 - l) * 0.5 : vec2(0.0);
	wv.xz += (vec2(w, w * 0.6) + push) * k * k; VERTEX = (inverse(MODEL_MATRIX) * vec4(wv, 1.0)).xyz; NORMAL = normalize(vec3(0.0, 1.0, 0.0));
}
void fragment() { ALBEDO = tc * tc * mix(0.35, 1.25, k); ROUGHNESS = 0.9; SPECULAR = 0.15; NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); BACKLIGHT = tc * 0.25; }
