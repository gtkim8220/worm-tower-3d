shader_type spatial;
render_mode depth_draw_always;
void fragment() { vec3 c = pow(COLOR.rgb, vec3(2.2)); float f = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 2.0); ALBEDO = c; ROUGHNESS = 0.08; EMISSION = c * (0.18 + f * 0.5); ALPHA = min(c.g < 0.1 || c.b > 0.8 ? 1.0 : 0.72 + f * 0.3, 1.0); }
