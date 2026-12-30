shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// 공중에 떠다니는 꽃가루/불씨/전기/별가루: 카메라 주변 상자를 돌며 반복
uniform sampler2D tex : filter_linear_mipmap;
global uniform vec3 g_cam; global uniform float g_zone;
varying float a; varying vec3 c;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float k = INSTANCE_CUSTOM.r, z = g_zone; vec3 B = vec3(26.0, 18.0, 26.0);
	float rise = mix(0.25, 1.7, smoothstep(1.4, 2.0, z)) * mix(1.0, 0.4, smoothstep(2.7, 3.3, z)); bool snow = z > 4.5 && z < 5.5; if (snow) rise = -1.9;
	vec3 p = o + vec3(sin(TIME * 0.35 + k * 40.0) * 1.2, TIME * rise * (0.5 + k), cos(TIME * 0.3 + k * 70.0) * 1.2);
	p = mod(p - g_cam + B * 0.5, B) - B * 0.5 + g_cam; float d = length(p - g_cam);
	a = smoothstep(13.0, 7.0, d) * smoothstep(1.2, 3.0, d) * (0.45 + 0.55 * sin(TIME * (1.0 + 2.0 * k) + k * 50.0));
	a *= z > 4.0 ? smoothstep(0.0, 0.25, min(abs(z - 4.5), abs(z - 5.5))) : 1.0; if (snow) a = abs(a) * 1.4;
	c = z < 1.5 ? vec3(1.0, 0.95, 0.65) : z < 2.5 ? vec3(1.0, 0.42, 0.10) : z < 3.5 ? vec3(0.35, 0.8, 1.0) : z < 4.5 ? vec3(1.0, 0.30, 0.65) : snow ? vec3(0.9, 0.97, 1.0) : vec3(0.35, 1.0, 0.5);
	vec4 v = VIEW_MATRIX * vec4(p, 1.0); v.xy += VERTEX.xy * (0.05 + 0.09 * k); POSITION = PROJECTION_MATRIX * v;
}
void fragment() { ALBEDO = c; ALPHA = texture(tex, UV).a * max(a, 0.0) * 0.8; }
