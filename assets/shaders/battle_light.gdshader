shader_type canvas_item;
// Luz da batalha: escurece o cenario e deixa um clarao no chao onde lutam.
// O degrade' e' pontilhado (Bayer 4x4) na grade do pixel fino.

uniform vec3 field_light = vec3(1.0);
uniform vec3 arena_light = vec3(1.0);
// 1.0 = as partes incandescentes (lava) nao escurecem.
uniform float lava = 0.0;
// Tela em pixels de arte; centro e raio do clarao na mesma medida.
uniform vec2 art_size = vec2(1280.0, 720.0);
uniform vec2 arena_center = vec2(642.0, 400.0);
uniform vec2 arena_radius = vec2(600.0, 330.0);

const float LEVELS = 6.0;

float bayer2(vec2 at) {
	at = floor(at);
	return fract(at.x * 0.5 + at.y * at.y * 0.75);
}

void fragment() {
	vec2 at = floor(SCREEN_UV * art_size);
	float near = clamp(1.0 - length((at - arena_center) / arena_radius), 0.0, 1.0);
	near = smoothstep(0.0, 0.75, near);
	float dots = bayer2(at * 0.5) * 0.25 + bayer2(at);
	near = clamp(floor(near * LEVELS + dots) / LEVELS, 0.0, 1.0);
	vec3 lit = COLOR.rgb * mix(field_light, arena_light, near);
	float ember = smoothstep(0.35, 0.6, COLOR.r - COLOR.b) * smoothstep(0.55, 0.75, COLOR.r) * lava;
	COLOR.rgb = mix(lit, COLOR.rgb, ember);
}
