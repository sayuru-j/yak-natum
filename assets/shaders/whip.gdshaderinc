// Source blade runs along +X. Keep the guard and handle rigid in both passes.
uniform float uncoil : hint_range(0.0, 1.0) = 0.0;
vec3 whip_position(vec3 p) {
	float blade = max(0.0, p.x + 0.00248);
	p.y = mix(p.y, -0.00023, smoothstep(0.0, 0.001, blade) * uncoil * 0.65);
	p.x += blade * uncoil * 1.16;
	return p;
}