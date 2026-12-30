shader_type spatial;
// 캐릭터·펫·소품 공용: 정점 색(그늘 포함) × 물들임, 부드러운 테두리 빛
uniform vec4 tint : source_color = vec4(1.0); uniform vec4 em : source_color = vec4(0.0); uniform float em_v = 0.0;
uniform float rough = 0.55; uniform float metal = 0.0; uniform float rim = 0.35; uniform float ghost = 0.0;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable; uniform float cloth = 0.0;
varying vec3 op;
void vertex() { op = VERTEX; }
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2)); vec3 t = texture(detail, op.xy * 3.0 + op.zz).rgb;
	ALBEDO = c * tint.rgb * mix(1.0, 0.74 + 0.5 * t.g, cloth); ROUGHNESS = rough; METALLIC = metal; RIM = rim; RIM_TINT = 0.55;
	float f = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 3.0); EMISSION = em.rgb * em_v * (0.35 + 0.65 * c) + ALBEDO * f * 0.35 * rim
		+ ALBEDO * vec3(1.0, 0.80, 0.62) * 0.42 * max(dot(NORMAL, VIEW), 0.0); // 그늘에서도 얼굴이 잿빛이 되지 않게 약한 따뜻한 빛
	if (ghost > 0.0) { float d = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))); if (d < ghost * (1.0 - f)) discard; EMISSION += vec3(0.3, 0.7, 1.0) * f * ghost; }
}
