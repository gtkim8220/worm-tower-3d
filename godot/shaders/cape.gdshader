shader_type spatial;
render_mode cull_disabled;
void vertex() { float k = 1.0 - UV.y; k = 1.0 - k; VERTEX.z += sin(TIME * 7.0 + k * 5.0 + UV.x * 2.0) * 0.045 * k - pow(abs(UV.x - 0.5) * 2.0, 2.0) * -0.10; VERTEX.x *= mix(0.72, 1.15, k); }
void fragment() { float e = step(0.93, UV.y) + step(0.95, abs(UV.x - 0.5) * 2.0); ALBEDO = mix(FRONT_FACING ? vec3(0.55, 0.02, 0.06) : vec3(0.30, 0.01, 0.10), vec3(1.0, 0.55, 0.08), clamp(e, 0.0, 1.0)); ROUGHNESS = 0.7; RIM = 0.4; }
