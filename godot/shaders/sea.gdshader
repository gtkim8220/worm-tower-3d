shader_type spatial;
uniform sampler2D nmap : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
global uniform vec3 g_sun; global uniform vec4 g_sun_col : source_color; global uniform vec4 g_sky_top : source_color; global uniform vec4 g_sky_hor : source_color;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 u = wp.xz; vec3 a = texture(nmap, u * 0.021 + TIME * vec2(0.010, 0.006)).rgb * 2.0 - 1.0, b = texture(nmap, u * 0.0083 - TIME * vec2(0.004, 0.005)).rgb * 2.0 - 1.0, e = texture(nmap, u * 0.07 + TIME * vec2(-0.02, 0.013)).rgb * 2.0 - 1.0;
	vec3 n = normalize(vec3(a.x + b.x + e.x * 0.6, 3.6, a.y + b.y + e.y * 0.6)); vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	float fr = 0.03 + 0.97 * pow(1.0 - max(dot(n, v), 0.0), 5.0); float dist = length(CAMERA_POSITION_WORLD - wp);
	vec3 deep = mix(vec3(0.01, 0.17, 0.33), g_sky_top.rgb * 0.75, 0.5), shal = vec3(0.06, 0.62, 0.62);
	float r = length(wp.xz); vec3 c = mix(deep, shal, exp(-max(r - 9.0, 0.0) * 0.022) * 0.75 + max(a.x + b.y, 0.0) * 0.12);
	c = mix(c, mix(g_sky_hor.rgb, g_sky_top.rgb, 0.3), fr * 0.85);
	vec3 h = normalize(v + normalize(g_sun)); c += g_sun_col.rgb * (pow(max(dot(n, h), 0.0), 420.0) * 1.8 + pow(max(dot(n, h), 0.0), 40.0) * 0.10);
	c = mix(c, g_sky_hor.rgb, smoothstep(60.0, 620.0, dist));
	ALBEDO = vec3(0.0); EMISSION = c; ROUGHNESS = 1.0; SPECULAR = 0.0; FOG = vec4(0.0);
}
