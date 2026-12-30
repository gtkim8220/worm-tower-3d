shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
global uniform vec3 g_sun; global uniform vec4 g_sun_col : source_color; global uniform vec4 g_sky_top : source_color; global uniform vec4 g_sky_hor : source_color; global uniform float g_zone; global uniform float g_flash;
varying vec3 v;
void vertex() { v = VERTEX; }
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void fragment() {
	vec3 d = normalize(v); float h = d.y; vec3 top = g_sky_top.rgb, hor = g_sky_hor.rgb;
	vec3 c = h > 0.0 ? mix(hor, top, pow(h, 0.52)) : mix(hor, mix(hor, top, 0.5), smoothstep(0.35, 1.0, -h));
	float s = max(dot(d, normalize(g_sun)), 0.0);
	c += g_sun_col.rgb * (pow(s, 6.0) * 0.16 + pow(s, 48.0) * 0.30 + smoothstep(0.9991, 0.9996, s) * 1.6 + pow(s, 900.0) * 0.6);
	vec2 q = d.xz / (abs(h) + 0.22);
	// 높은 구름 결
	float ci = texture(detail, q * vec2(0.035, 0.11) + TIME * 0.0006).b * 0.6 + texture(detail, q * vec2(0.09, 0.23) - TIME * 0.0009).b * 0.4;
	c = mix(c, mix(hor, vec3(1.0), 0.45) + g_sun_col.rgb * 0.12, smoothstep(0.52, 0.80, ci) * smoothstep(0.02, 0.3, h) * 0.5 * (1.0 - smoothstep(2.6, 3.6, g_zone) * 0.8));
	float ice = smoothstep(4.0, 5.0, g_zone) * (1.0 - smoothstep(5.0, 6.0, g_zone)), boo = smoothstep(5.0, 6.0, g_zone);
	float night = smoothstep(2.4, 3.6, g_zone) * (1.0 - ice * 0.72);
	if (night > 0.0) {
		vec3 a = abs(d); vec2 su = a.x > a.y && a.x > a.z ? d.yz / d.x : a.y > a.z ? d.xz / d.y : d.xy / d.z;
		float st = 0.0; for (int i = 0; i < 2; i++) { float k = i == 0 ? 42.0 : 90.0; vec2 g = su * k; vec2 id = floor(g); float r = h21(id + float(i) * 17.0); vec2 o = vec2(h21(id + 3.0), h21(id + 7.0)) * 0.7 + 0.15; st += smoothstep(0.10, 0.0, length(fract(g) - o)) * step(0.86, r) * (0.5 + 0.5 * sin(TIME * (1.0 + r * 3.0) + r * 90.0)) * (i == 0 ? 1.3 : 0.7); }
		c += st * night * smoothstep(-0.3, 0.2, h);
		vec3 w3 = pow(a, vec3(4.0)); w3 /= w3.x + w3.y + w3.z; float n1 = dot(w3, vec3(texture(detail, d.yz * 0.17 + 0.1).b, texture(detail, d.xz * 0.17 + 0.1).b, texture(detail, d.xy * 0.17 + 0.1).b)); float n2 = dot(w3, vec3(texture(detail, d.yz * 0.43).b, texture(detail, d.xz * 0.43).b, texture(detail, d.xy * 0.43).b)); float nb = n1 * n2;
		c += mix(vec3(0.10, 0.35, 0.8), mix(vec3(0.35, 0.16, 0.95), vec3(1.0, 0.25, 0.45), smoothstep(0.35, 0.62, n1)), smoothstep(3.2, 4.0, g_zone)) * mix(vec3(1.0), vec3(0.25, 1.5, 0.8), boo) * (1.0 - ice) * smoothstep(0.20, 0.50, nb) * night * 0.42;
		// 오로라
		float au = texture(detail, vec2(atan(d.x, d.z) * 0.9 + TIME * 0.004, h * 0.12 + TIME * 0.003)).b;
		c += mix(vec3(0.1, 0.9, 0.7), mix(vec3(0.8, 0.2, 1.0), vec3(0.2, 0.8, 0.9), max(ice, boo)), h * 1.6) * smoothstep(0.05, 0.25, h) * smoothstep(0.75, 0.3, h) * pow(smoothstep(0.40, 0.75, au), 1.5) * night * (0.55 + ice * 2.2);
	}
	c += vec3(0.55, 0.65, 1.0) * g_flash * (0.35 + 0.65 * smoothstep(0.6, -0.1, abs(h)));
	ALBEDO = c;
}
