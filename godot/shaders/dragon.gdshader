shader_type spatial;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
varying vec3 op;
void vertex() { float k = max(-VERTEX.z - 0.6, 0.0); VERTEX.x += sin(TIME * 5.0 + VERTEX.z * 1.6) * 0.13 * k; VERTEX.y += sin(TIME * 3.2 + VERTEX.z * 1.3) * 0.07 * k; float h = max(VERTEX.z - 0.8, 0.0); VERTEX.x += sin(TIME * 1.6) * 0.10 * h; op = VERTEX; }
void fragment() { vec3 c = pow(COLOR.rgb, vec3(2.2)); vec2 u = vec2(op.z * 5.0, op.y * 5.0 + op.x * 3.0); vec2 g = fract(vec2(u.x + 0.5 * mod(floor(u.y), 2.0), u.y)) - 0.5; float s = smoothstep(0.6, 0.2, length(g)); ALBEDO = c * mix(0.72, 1.12, s); ROUGHNESS = mix(0.55, 0.3, s); RIM = 0.8; RIM_TINT = 0.4; float f = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 3.0); EMISSION = c * f * 0.35; }
