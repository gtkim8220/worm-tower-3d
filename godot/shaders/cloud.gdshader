shader_type spatial;
render_mode unshaded, shadows_disabled;
global uniform vec3 g_sun; global uniform vec4 g_sun_col : source_color; global uniform vec4 g_sky_top : source_color; global uniform vec4 g_sky_hor : source_color; global uniform float g_flash;
varying vec3 wn; varying vec3 wv; varying float ao;
void vertex() { vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); wv = normalize(CAMERA_POSITION_WORLD - p); ao = COLOR.r; }
void fragment() {
	vec3 n = normalize(wn), e = normalize(wv), s = normalize(g_sun); float ao_ = ao; float d = clamp(dot(n, s) * 0.55 + 0.45, 0.0, 1.0);
	vec3 dark = mix(g_sky_hor.rgb, g_sky_top.rgb, 0.45) * 0.92, lit = mix(vec3(1.0), g_sun_col.rgb, 0.55) * mix(0.74, 1.06, clamp(dot(g_sky_hor.rgb, vec3(0.4)), 0.0, 1.0));
	float day = smoothstep(0.4, 1.0, dot(g_sky_hor.rgb, vec3(0.4))); lit = mix(dark * 1.35 + g_sun_col.rgb * 0.08, lit, day); ao_ = mix(0.8 + ao * 0.2, ao, day); // 밤 구름은 하늘빛에 묻히게
	vec3 c = mix(dark, lit, smoothstep(0.1, 0.85, d) * mix(0.55, 1.0, ao_));
	float f = pow(1.0 - max(dot(n, e), 0.0), 2.5);
	c = mix(c, g_sky_hor.rgb, f * 0.85) + g_sun_col.rgb * pow(max(dot(-e, s), 0.0), 6.0) * f * 0.7;
	ALBEDO = c + g_flash * 0.35;
}
