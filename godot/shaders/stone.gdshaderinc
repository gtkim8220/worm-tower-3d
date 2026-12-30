// 상자형 물체용 면 투영: 가장 큰 법선 축으로 UV를 고르고 노멀맵을 적용
vec3 to_lin(vec3 c) { return pow(c, vec3(2.2)); }
vec2 face_uv(vec3 p, vec3 n, out vec3 t, out vec3 b) {
	vec3 a = abs(n);
	if (a.y > a.x && a.y > a.z) { t = vec3(1.0, 0.0, 0.0); b = vec3(0.0, 0.0, -1.0); return p.xz; }
	if (a.x > a.z) { t = vec3(0.0, 0.0, -sign(n.x)); b = vec3(0.0, 1.0, 0.0); return vec2(-p.z * sign(n.x), -p.y); }
	t = vec3(sign(n.z), 0.0, 0.0); b = vec3(0.0, 1.0, 0.0); return vec2(p.x * sign(n.z), -p.y);
}
