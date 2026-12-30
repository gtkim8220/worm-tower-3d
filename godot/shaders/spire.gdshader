shader_type spatial;
#include "stone.gdshaderinc"
// 탑 한가운데 기둥: 원통 벽돌, 불 켜진 창문, 카메라 앞에서는 점점이 사라짐
uniform sampler2D detail : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nmap : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
global uniform vec3 g_cam; global uniform vec3 g_player;
varying vec3 wp; varying vec3 vc;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vc = COLOR.rgb; }
vec3 zc(float y) {
	float z = y / 102.0; vec3 a = vec3(0.66, 0.58, 0.47), b = vec3(0.80, 0.78, 0.82), c = vec3(0.27, 0.20, 0.20), d = vec3(0.23, 0.29, 0.44), e = vec3(0.23, 0.14, 0.27);
	return z < 1.0 ? mix(a, b, smoothstep(0.85, 1.0, z)) : z < 2.0 ? mix(b, c, smoothstep(1.85, 2.0, z)) : z < 3.0 ? mix(c, d, smoothstep(2.85, 3.0, z)) : z < 4.5 ? mix(d, e, smoothstep(3.85, 4.0, z)) : z < 5.5 ? mix(e, vec3(0.62, 0.78, 0.92), smoothstep(4.85, 5.0, z)) : mix(vec3(0.62, 0.78, 0.92), vec3(0.17, 0.23, 0.20), smoothstep(5.85, 6.0, z));
}
void fragment() {
	vec2 uv = vec2(UV.x * 5.0, -wp.y * 0.33);
	vec3 d = texture(detail, uv).rgb; vec3 d2 = texture(detail, uv * 0.23).rgb;
	vec3 c = zc(wp.y) * d.r * (0.7 + 0.6 * d2.b) * vc;
	float z = wp.y / 102.0;
	if (z < 1.0) c = mix(c, vec3(0.12, 0.27, 0.06) * (0.5 + d.g), smoothstep(0.62, 0.75, d2.b * 0.75 + d.g * 0.3 - z * 0.12) * 0.85);
	// 창문
	vec2 g = vec2(UV.x * 4.0, wp.y / 9.0); vec2 id = floor(g); vec2 f = (fract(g) - 0.5) * vec2(3.9, 9.0);
	f.x += 0.0; float arch = f.y > 0.6 ? length(vec2(f.x, f.y - 0.6)) : max(abs(f.x), -(f.y + 0.9) + 0.42);
	float win = smoothstep(0.44, 0.40, arch); float frame = smoothstep(0.62, 0.58, arch) - win;
	float bars = step(0.045, abs(f.x)) * step(0.045, abs(fract(f.y * 1.6) - 0.5));
	vec3 wc = z < 2.0 ? vec3(1.0, 0.70, 0.28) : z < 3.0 ? vec3(1.0, 0.36, 0.08) : z < 4.0 ? vec3(0.25, 0.75, 1.0) : z < 5.0 ? vec3(1.0, 0.12, 0.35) : z < 6.0 ? vec3(0.45, 0.85, 1.0) : vec3(0.3, 1.0, 0.45);
	if (z > 4.9 && z < 6.0) c = mix(c, vec3(0.9, 0.96, 1.0), smoothstep(0.55, 0.72, d2.b * 0.75 + d.g * 0.3) * smoothstep(4.9, 5.1, z) * 0.85); // 눈
	c = mix(c, c * 1.5 + 0.05, frame);
	ALBEDO = mix(c, vec3(0.03), win);
	EMISSION = wc * win * bars * 1.5;
	if (z > 2.0) EMISSION += wc * smoothstep(0.5, 0.36, d.r) * smoothstep(0.5, 0.68, d2.b) * 0.8 * (1.0 - win);
	NORMAL_MAP = texture(nmap, uv).rgb; NORMAL_MAP_DEPTH = 0.9; ROUGHNESS = 0.85;
	// 카메라와 플레이어 사이를 가리면 디더로 사라짐
	float cd = distance(wp, g_cam); float a = smoothstep(2.5, 9.5, cd);
	float dith = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
	if (a < dith) discard;
}
