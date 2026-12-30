shader_type canvas_item;
// 화면 후처리: 비네트, 위험 경고, 속도선, (높음) 햇살 번짐과 색 보정
uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 sun = vec2(0.5); uniform float rays = 0.0; uniform float danger = 0.0; uniform float speed = 0.0; uniform float freeze = 0.0; uniform vec4 ray_col : source_color = vec4(1.0);
void fragment() {
	vec2 u = SCREEN_UV; vec3 c = texture(scr, u).rgb; vec2 q = u - 0.5;
	if (rays > 0.01) { vec2 st = (sun - u) / 14.0; vec2 p = u; float s = 0.0, w = 1.0; p += st * fract(52.98 * fract(dot(FRAGCOORD.xy, vec2(0.0671, 0.00583))));
		for (int i = 0; i < 14; i++) { p += st; vec3 k = texture(scr, clamp(p, 0.0, 1.0)).rgb; s += smoothstep(0.82, 1.0, dot(k, vec3(0.34))) * w; w *= 0.92; } c += ray_col.rgb * s * 0.032 * rays * (1.0 - smoothstep(0.1, 1.1, length(sun - u))); }
	float l = dot(c, vec3(0.3, 0.59, 0.11)); c = mix(vec3(l), c, 1.08); c = mix(c, c * c * (3.0 - 2.0 * c), 0.12);
	float r = dot(q, q); c *= 1.0 - r * 0.34;
	c = mix(c, vec3(0.95, 0.05, 0.14), smoothstep(0.10, 0.52, r) * danger * 0.8);
	if (speed > 0.0) { float a = atan(q.y, q.x); float n = fract(sin(floor(a * 38.0) * 91.7 + floor(TIME * 18.0) * 7.3) * 4375.5); c += step(0.86, n) * smoothstep(0.13, 0.4, r) * speed * 0.22; }
	c = mix(c, vec3(0.75, 0.92, 1.0), smoothstep(0.12, 0.5, r) * freeze * 0.5);
	COLOR = vec4(c, 1.0);
}
