shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 col : source_color = vec4(0.2, 1.0, 0.55, 1.0); uniform sampler2D detail : repeat_enable;
void fragment() { float n = texture(detail, vec2(UV.x * 2.0, UV.y * 0.8 + TIME * 0.12)).b; float f = pow(abs(dot(NORMAL, VIEW)), 1.5); ALBEDO = col.rgb; ALPHA = pow(UV.y, 1.6) * f * (0.35 + n * 0.75) * 0.75; }
