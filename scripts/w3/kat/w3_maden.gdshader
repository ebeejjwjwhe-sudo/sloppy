// Devin eti: maske neresi doluysa orayı katmanın deseniyle boyar, boşluğa derinlik verir. Kesilen parça da aynı gölgelendiriciyle çizilir (piece = 1).
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D mass : filter_linear, repeat_disable;
uniform vec2 extent = vec2(640.0, 338.0);
uniform vec2 origin;
uniform vec2 mass_from;
uniform vec2 mass_size = vec2(1200.0, 2500.0);
uniform float layer = 440.0;
// Katman başına beş renk: gölge, et, ışık, vurgu, boşluk.
uniform vec3 pal[25] : source_color;
uniform vec2 lamp;
uniform float glow = 200.0;
uniform float tick;
uniform float piece = 0.0;
uniform float flash = 0.0;
uniform float quake = 0.0;
uniform float alarm = 0.0;

const vec3 INK = vec3(0.075, 0.05, 0.13);

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float body(vec2 w) {
	vec2 q = (w - mass_from) / mass_size;
	if (piece > 0.5) {
		return q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0 ? 0.0 : texture(mass, q).r;
	}
	if (w.y < 0.0) {
		return 0.0;
	}
	return q.x < 0.0 || q.x > 1.0 || q.y > 1.0 ? 1.0 : texture(mass, q).r;
}

vec3 flesh(int l, vec2 w, vec3 dark, vec3 base, vec3 light, vec3 accent) {
	vec3 c = base;
	if (l == 0) { // diş eti: yumuşak lekeler, ıslak parıltı
		float n = noise(w * 0.022) * 0.65 + noise(w * 0.07) * 0.35;
		c = n > 0.62 ? mix(base, light, 0.45) : (n < 0.36 ? mix(base, dark, 0.45) : base);
		if (hash(floor(w / vec2(5.0, 2.0))) > 0.985) { c = accent; }
	} else if (l == 1) { // şekerli boğaz: kıvrılan şerit
		float s = sin((w.x + w.y * 0.8) * 0.055 + noise(w * 0.018) * 5.0);
		c = s > 0.45 ? mix(base, light, 0.6) : (s < -0.5 ? mix(base, dark, 0.5) : base);
		if (hash(floor(w / 3.0)) > 0.988) { c = accent; }
	} else if (l == 2) { // mide jölesi: yükselen kabarcık
		float n = noise(w * 0.03 + vec2(0.0, tick * 0.12));
		c = mix(base, dark, step(n, 0.38) * 0.45);
		vec2 g = vec2(w.x, w.y + floor(tick * 9.0));
		vec2 id = floor(g / 26.0);
		vec2 q = fract(g / 26.0) - 0.5 - (vec2(hash(id), hash(id + 7.0)) - 0.5) * 0.5;
		float r = 0.06 + 0.15 * hash(id + 3.0);
		float d = length(q);
		if (d < r) { c = mix(base, light, 0.35); }
		if (abs(d - r) < 0.03) { c = light; }
		if (length(q + vec2(r * 0.4)) < 0.035) { c = accent; }
	} else if (l == 3) { // sinir ağı: atan damarlar
		float n = abs(noise(w * 0.016) - 0.5) * 2.0;
		float m = abs(noise(w * 0.028 + 31.0) - 0.5) * 2.0;
		c = noise(w * 0.05) > 0.6 ? mix(base, dark, 0.5) : base;
		float beat = 0.5 + 0.5 * sin(tick * 3.0 - w.y * 0.03 + w.x * 0.015);
		if (n < 0.055) { c = mix(light, accent, beat); } else if (n < 0.11) { c = mix(base, light, 0.4); }
		if (m < 0.035) { c = mix(base, light, 0.65); }
	} else { // taş kalp: çatlak ve altın damar
		float n = abs(noise(w * 0.03) - 0.5) * 2.0;
		float b = noise(floor(w / 9.0) * 0.6);
		c = b > 0.6 ? mix(base, light, 0.35) : (b < 0.35 ? mix(base, dark, 0.5) : base);
		if (n < 0.05) { c = dark; }
		if (abs(noise(w * 0.011 + 9.0) - 0.5) < 0.012) { c = accent; }
	}
	return c;
}

void fragment() {
	vec2 w = floor(UV * extent + origin) + 0.5;
	if (piece < 0.5 && w.y < 0.0) { discard; }
	w.x += floor(sin(w.y * 0.045 + tick * 14.0) * quake + 0.5);
	float d = body(w);
	float rough = w.y + sin(w.x * 0.021) * 14.0 + sin(w.x * 0.057 + 1.7) * 7.0;
	int l = clamp(int(floor(rough / layer)), 0, 4);
	vec3 dark = pal[l * 5];
	vec3 base = pal[l * 5 + 1];
	vec3 light = pal[l * 5 + 2];
	vec3 accent = pal[l * 5 + 3];
	vec3 c;
	if (d > 0.5) {
		c = flesh(l, w, dark, base, light, accent);
		float a = min(min(body(w + vec2(0.0, -2.0)), body(w + vec2(0.0, 2.0))), min(body(w + vec2(-2.0, 0.0)), body(w + vec2(2.0, 0.0))));
		float b = min(min(body(w + vec2(0.0, -5.0)), body(w + vec2(0.0, 5.0))), min(body(w + vec2(-5.0, 0.0)), body(w + vec2(5.0, 0.0))));
		if (a < 0.5) { c = INK; }
		else if (b < 0.5) { c = body(w + vec2(-3.0, -5.0)) < 0.5 ? mix(light, vec3(1.0), 0.45) : light; }
		else if (body(w + vec2(0.0, 11.0)) < 0.5) { c = mix(c, dark, 0.7); }
		else if (body(w + vec2(0.0, -9.0)) < 0.5) { c = mix(c, light, 0.45); }
	} else {
		if (piece > 0.5) { discard; }
		vec2 far = floor(w * 0.6 + origin * 0.25);
		c = pal[l * 5 + 4];
		float n = noise(far * 0.03) * 0.6 + noise(far * 0.09) * 0.4;
		c *= n > 0.58 ? 1.25 : (n < 0.4 ? 0.78 : 1.0);
		if (body(w + vec2(-4.0, -10.0)) > 0.5) { c *= 0.55; }
		else if (body(w + vec2(-7.0, -18.0)) > 0.5) { c *= 0.78; }
	}
	float far_off = distance(w, lamp) / glow + (hash(floor(w / 2.0)) - 0.5) * 0.12;
	float lit = floor(clamp(1.12 - far_off * 0.34, 0.66, 1.08) * 14.0) / 14.0;
	c *= piece > 0.5 ? 1.1 : lit;
	c = mix(c, vec3(1.0, 0.25, 0.3) * (0.4 + dot(c, vec3(0.4))), alarm * 0.45);
	c = mix(c, vec3(1.0), flash);
	COLOR = vec4(c, COLOR.a);
}
