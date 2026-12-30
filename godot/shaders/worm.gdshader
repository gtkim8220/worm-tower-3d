shader_type spatial;
// 먹보 몸통: 마디 위치를 곡선으로 이은 하나의 관. UV.y = 몸 길이 방향(0 머리 ~ 1 꼬리), UV.x = 둘레
const int N = 13;
uniform vec3 pts[13];
uniform float size = 1.0; uniform float phase = 0.0; uniform float fast = 0.0;
uniform vec4 em : source_color = vec4(0.0); uniform vec4 tint : source_color = vec4(1.0);
uniform sampler2D detail : filter_linear_mipmap, repeat_enable; uniform sampler2D nmap : hint_normal, filter_linear_mipmap, repeat_enable;
varying float al; varying vec3 ln;
vec3 at(float t) { t = clamp(t, 0.0, 11.999); int i = int(t); float f = t - float(i); vec3 b = pts[i], c = pts[i + 1], a = i > 0 ? pts[i - 1] : 2.0 * b - c, d = i < 11 ? pts[i + 2] : 2.0 * c - b;
	return 0.5 * (2.0 * b + (c - a) * f + (2.0 * a - 5.0 * b + 4.0 * c - d) * f * f + (3.0 * b - a - 3.0 * c + d) * f * f * f); }
float rad(float t) { float r = (0.40 - t * 0.0135) * 1.5; r *= 1.0 + sin(phase - t * 0.8) * 0.075; r *= sqrt(clamp((12.0 - t) / 1.6, 0.0, 1.0)); return r * (1.0 + 0.055 * sin(t * 15.7)); }
void vertex() {
	float t = UV.y * 12.0, a = UV.x * 6.28318; al = t; vec3 p = at(t), g = normalize(at(t + 0.06) - at(t - 0.06) + vec3(1e-5, 0.0, 0.0));
	vec3 s = normalize(cross(vec3(0.0, 1.0, 0.0), g) + vec3(0.0, 0.0, 1e-5)), u = cross(g, s); float r = rad(t), dr = (rad(t + 0.05) - rad(t - 0.05)) / max(length(at(t + 0.05) - at(t - 0.05)), 0.01) ;
	vec3 o = s * cos(a) + u * sin(a); ln = o; VERTEX = p + o * r * size; NORMAL = normalize(o - g * clamp(dr * size, -1.2, 1.2)); TANGENT = g; BINORMAL = s;
}
void fragment() {
	vec2 uv = vec2(UV.x * 3.0, al * 0.45); vec3 d = texture(detail, uv * 0.7).rgb; float ring = 0.5 + 0.5 * sin(al * 15.7);
	vec3 back = vec3(0.215, 0.20, 0.26), belly = vec3(0.60, 0.40, 0.42); vec3 c = mix(back, belly, smoothstep(0.1, -0.75, ln.y));
	c = mix(c * vec3(0.72, 0.62, 0.72), c, ring) * (0.7 + 0.6 * d.g); c = mix(c, vec3(0.52, 0.26, 0.31), smoothstep(0.8, 1.0, sin(al * 1.57 + 0.6)) * 0.35);
	ALBEDO = c * tint.rgb; ROUGHNESS = 0.36 + 0.2 * d.g; SPECULAR = 0.6; RIM = 0.35; RIM_TINT = 0.5; EMISSION = em.rgb * (0.5 + 0.5 * ring);
	NORMAL_MAP = texture(nmap, uv).rgb; NORMAL_MAP_DEPTH = 0.45;
}
