shader_type spatial;
#include "stone.gdshaderinc"
// 섬, 바위, 관문: 정점 색 + 결 텍스처
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
uniform sampler2D nmap : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 glow : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float tile = 0.25;
uniform float snow = 0.0; // 1 = 풀 대신 눈, 2 = 시든 풀
varying vec3 wp; varying vec3 wn; varying vec3 vc;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); vc = to_lin(COLOR.rgb); }
void fragment() {
	vec3 t, b; vec3 n = normalize(wn); vec2 uv = face_uv(wp, n, t, b);
	vec3 d = texture(detail, uv * tile).rgb; vec3 d2 = texture(detail, uv * tile * 0.17).rgb;
	vec3 nt = texture(nmap, uv * tile).rgb * 2.0 - 1.0; nt.xy *= 0.7;
	n = normalize(t * nt.x + b * nt.y + n * nt.z);
	float grassy = smoothstep(0.0, 0.05, vc.g - vc.r) * smoothstep(0.6, 0.9, wn.y);
	ALBEDO = mix(vc, vec3(dot(vc, vec3(0.33))), 0.12) * tint.rgb * (0.62 + 0.75 * d.g) * (0.75 + 0.5 * d2.b);
	ALBEDO = mix(ALBEDO, ALBEDO * mix(vec3(0.8, 0.95, 0.7), vec3(1.25, 1.12, 0.7), d2.g), grassy);
	if (snow > 0.5) ALBEDO = mix(ALBEDO, (snow < 1.5 ? vec3(0.86, 0.93, 1.0) : vec3(0.13, 0.17, 0.15)) * (0.75 + 0.4 * d.g), max(grassy, snow < 1.5 ? smoothstep(0.45, 0.75, n.y) : 0.0));
	EMISSION = glow.rgb * smoothstep(0.62, 0.75, d2.b + d.g * 0.2) * (1.0 - smoothstep(0.5, 0.8, wn.y));
	ROUGHNESS = 0.95; SPECULAR = 0.2; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
