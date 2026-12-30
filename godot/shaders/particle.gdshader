shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D tex : filter_linear_mipmap; uniform float add = 0.0;
varying float r;
void vertex() { vec3 s = vec3(length(MODEL_MATRIX[0].xyz)); r = INSTANCE_CUSTOM.r; float c = cos(r), n = sin(r); vec2 q = vec2(VERTEX.x * c - VERTEX.y * n, VERTEX.x * n + VERTEX.y * c) * s.x; vec4 p = VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0); p.xy += q; POSITION = PROJECTION_MATRIX * p; }
void fragment() { vec4 t = texture(tex, UV); ALBEDO = COLOR.rgb * COLOR.rgb * (1.0 + add * t.a); ALPHA = t.a * COLOR.a; }
