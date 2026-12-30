shader_type spatial;
#include "stone.gdshaderinc"
// 계단과 층계참. kind 0 = 색 윗판, 1 = 벽돌 몸통. 인스턴스 색 = 무지개 색, INSTANCE_CUSTOM.r = 구역
uniform int kind = 0;
uniform sampler2D detail : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nmap : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
global uniform vec3 g_player;
varying vec3 wp; varying vec3 wn; varying flat vec3 tint; varying flat float zone; varying float shade;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	tint = COLOR.rgb; zone = INSTANCE_CUSTOM.r; shade = INSTANCE_CUSTOM.g > 0.5 ? 1.0 : 1.0;
	shade = clamp(1.0 + VERTEX.y * (kind == 1 ? 0.16 : 0.0), 0.0, 1.0);
}
vec3 stone_col(float z) {
	if (z < 0.5) return vec3(0.80, 0.71, 0.58);
	if (z < 1.5) return vec3(0.90, 0.88, 0.94);
	if (z < 2.5) return vec3(0.40, 0.30, 0.30);
	if (z < 3.5) return vec3(0.36, 0.44, 0.66);
	if (z < 4.5) return vec3(0.38, 0.26, 0.48);
	if (z < 5.5) return vec3(0.80, 0.92, 1.0);
	return vec3(0.27, 0.33, 0.30);
}
vec3 glow_col(float z) {
	if (z < 2.5) return vec3(1.0, 0.33, 0.05);
	if (z < 3.5) return vec3(0.15, 0.7, 1.0);
	if (z < 4.5) return vec3(1.0, 0.1, 0.3);
	if (z < 5.5) return vec3(0.3, 0.8, 1.0);
	return vec3(0.25, 1.0, 0.4);
}
void fragment() {
	vec3 t, b; vec3 n = normalize(wn);
	vec2 uv = face_uv(wp, n, t, b);
	float mt = smoothstep(0.35, 0.75, n.y);
	if (kind == 0) {
		vec3 d = texture(detail, uv * 0.22).rgb; vec3 d2 = texture(detail, uv * 0.07).rgb;
		vec3 c = to_lin(tint);
		// 옆면은 살짝 진하게, 윗면은 결이 있는 매끈한 돌
		c *= mix(0.72, 1.0, mt) * (0.80 + 0.42 * d.g) * (0.88 + 0.26 * d2.b);
		c = mix(c, vec3(dot(c, vec3(0.33))), min(zone, 4.0) * 0.03);
		vec3 nt = texture(nmap, uv * 0.3).rgb * 2.0 - 1.0; nt.xy *= 0.28;
		n = normalize(t * nt.x + b * nt.y + n * nt.z);
		// 1구역 가장자리에 이끼
		float moss = zone < 0.5 ? smoothstep(0.64, 0.74, d2.b * 0.62 + d.g * 0.5) * mt * 0.32 : 0.0;
		c = mix(c, vec3(0.13, 0.27, 0.05) * (0.7 + d.g * 0.7), moss);
		// 6구역은 눈이 덮이고 7구역은 색이 바램
		float snow = zone > 4.5 && zone < 5.5 ? smoothstep(0.50, 0.66, d2.b * 0.62 + d.g * 0.5) * mt * 0.85 : 0.0; c = mix(c, vec3(0.86, 0.93, 1.0), snow);
		if (zone > 5.5) c = mix(c, vec3(dot(c, vec3(0.33))) * vec3(0.8, 1.05, 0.9), 0.35);
		ALBEDO = c; ROUGHNESS = mix(0.42 + d.g * 0.28, 0.95, moss); SPECULAR = 0.45;
		if (zone > 1.5) EMISSION = to_lin(tint) * glow_col(zone) * 0.16 * (1.0 - mt);
	} else {
		vec3 d = texture(detail, uv * 0.33).rgb; vec3 d2 = texture(detail, uv * 0.09).rgb;
		vec3 c = stone_col(zone);
		c = mix(c, c * to_lin(tint) * 2.6, 0.42) * d.r * (0.72 + 0.6 * d2.b);
		vec3 nt = texture(nmap, uv * 0.33).rgb * 2.0 - 1.0; nt.xy *= 0.9;
		vec3 n0 = n; n = normalize(t * nt.x + b * nt.y + n * nt.z);
		if (zone < 0.5) { float m = smoothstep(0.55, 0.7, d2.b * 0.7 + d.g * 0.35 - (1.0 - shade) * 0.35); c = mix(c, vec3(0.10, 0.22, 0.05) * (0.5 + d.g), m * 0.8); }
		if (zone > 1.5) {
			float crack = smoothstep(0.50, 0.36, d.r) * smoothstep(0.50, 0.68, d2.b);
			EMISSION = glow_col(zone) * crack * (1.1 + 0.4 * sin(TIME * 1.7 + wp.y * 0.6 + wp.x));
		}
		ALBEDO = c * mix(0.55, 1.0, shade); ROUGHNESS = zone > 2.5 ? 0.5 : 0.85; SPECULAR = 0.35; AO = mix(0.4, 1.0, shade); AO_LIGHT_AFFECT = 0.4;
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
