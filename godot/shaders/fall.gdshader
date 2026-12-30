shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform sampler2D detail : repeat_enable, filter_linear_mipmap;
void fragment() { float a = texture(detail, vec2(UV.x * 0.9, UV.y * 0.7 - TIME * 0.35)).b, b = texture(detail, vec2(UV.x * 2.3 + 0.3, UV.y * 1.1 - TIME * 0.6)).b; float n = a * 0.6 + b * 0.5; ALBEDO = mix(vec3(0.25, 0.62, 0.85), vec3(1.0), smoothstep(0.45, 0.68, n)); EMISSION = ALBEDO * 0.25; ROUGHNESS = 0.2; ALPHA = smoothstep(0.0, 0.16, UV.x) * smoothstep(1.0, 0.84, UV.x) * (1.0 - UV.y * UV.y) * (0.55 + 0.45 * n); }
