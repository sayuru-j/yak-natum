float random_value(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(.1031, .1030, .0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0*f);
	return mix(mix(random_value(i),random_value(i+vec2(1,0)),f.x),
		mix(random_value(i+vec2(0,1)),random_value(i+vec2(1)),f.x),f.y);
}

