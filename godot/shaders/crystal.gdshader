shader_type spatial;
uniform vec4 col : source_color = vec4(0.3, 0.8, 1.0, 1.0); uniform float power = 0.9;
void fragment() { float f = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 2.0); vec3 n = NORMAL; float s = COLOR.r; ALBEDO = col.rgb * 0.45 * s; METALLIC = 0.1; ROUGHNESS = 0.08; EMISSION = col.rgb * power * (0.18 + f * 0.9 + 0.35 * pow(max(n.y * 0.5 + n.x * 0.4 + 0.3, 0.0), 3.0)) * s; }
