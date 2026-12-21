// Troca de cores exata (2026-12-21): cada cor de `from_colors` vira a de
// `to_colors` no mesmo indice. Usado pela aparencia do protagonista
// (scripts/player/player_look.gd): pele, cabelo, camiseta e calca/saia. As cores
// vem de scripts/art/palette.gd; o shader nao tem cores proprias.
shader_type canvas_item;

const int MAX_SWAPS = 16;
// Dois tons de 8 bits vizinhos diferem 1/255 (~0.0039); a tolerancia fica abaixo.
const float TOLERANCE = 0.0015;

uniform vec4 from_colors[MAX_SWAPS];
uniform vec4 to_colors[MAX_SWAPS];
uniform int swap_count = 0;

varying vec4 modulate;

void vertex() {
	modulate = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	for (int i = 0; i < MAX_SWAPS; i++) {
		if (i >= swap_count) {
			break;
		}
		vec3 d = abs(c.rgb - from_colors[i].rgb);
		if (max(d.r, max(d.g, d.b)) < TOLERANCE) {
			c.rgb = to_colors[i].rgb;
			break;
		}
	}
	COLOR = c * modulate;
}
