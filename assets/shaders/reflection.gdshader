// Reflexo do jogador na poca (2026-12-24): as mesmas trocas de cor de
// palette_swap.gdshader, uma ondulacao de 1 px por linha e o reflexo sumindo
// com a distancia dos pes. Os uniforms sao preenchidos por puddle.gd.
shader_type canvas_item;

const int MAX_SWAPS = 16;
const float TOLERANCE = 0.0015;

uniform vec4 from_colors[MAX_SWAPS];
uniform vec4 to_colors[MAX_SWAPS];
uniform int swap_count = 0;
// Altura do personagem (px): no fim dela o reflexo tem `far_alpha`.
uniform float height = 26.0;
uniform float far_alpha = 0.45;
uniform float wave_speed = 2.6;
// Pixels da arte por pixel do mundo (2 no pixel fino).
uniform float grain = 1.0;

varying vec4 tint;
varying float depth;

void vertex() {
	tint = COLOR;
	depth = VERTEX.y;
}

void fragment() {
	float row = floor(depth / grain);
	// Perto dos pes a agua quase nao mexe.
	float wave = round(sin(row * 0.8 + TIME * wave_speed) * smoothstep(2.0, 12.0, row) * 0.9);
	vec4 c = texture(TEXTURE, UV + vec2(wave * grain * TEXTURE_PIXEL_SIZE.x, 0.0));
	for (int i = 0; i < swap_count && i < MAX_SWAPS; i++) {
		vec3 d = abs(c.rgb - from_colors[i].rgb);
		if (max(d.r, max(d.g, d.b)) < TOLERANCE) {
			c.rgb = to_colors[i].rgb;
			break;
		}
	}
	c.a *= mix(1.0, far_alpha, clamp(row / height, 0.0, 1.0));
	COLOR = c * tint;
}
