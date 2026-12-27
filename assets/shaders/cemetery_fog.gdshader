shader_type canvas_item;
render_mode unshaded;
// Nevoa do cemiterio (2026-12-27): duas camadas do mesmo desenho que andam em
// sentidos diferentes, em degraus pontilhados na grade do pixel fino. Abre uma
// clareira em volta do jogador e afina perto dos lampioes. `unshaded`: a noite
// (CanvasModulate) nao escurece a nevoa.

uniform sampler2D clouds : repeat_enable, filter_linear;
uniform vec3 deep_color : source_color = vec3(0.145, 0.165, 0.235);
uniform vec3 pale_color : source_color = vec3(0.40, 0.45, 0.56);
uniform vec3 lamp_color : source_color = vec3(0.82, 0.60, 0.36);
// Onde o jogador esta' (px da regiao), raio limpo e largura da transicao.
uniform vec2 clear_center = vec2(0.0);
uniform float clear_radius = 46.0;
uniform float clear_soft = 104.0;
// Quanto sobra de nevoa em cima do jogador e o maximo longe dele.
uniform float near_amount : hint_range(0.0, 1.0) = 0.12;
uniform float strength : hint_range(0.0, 1.0) = 0.8;
// Lampioes: x, y e alcance (px).
uniform vec3 lamps[16];
uniform int lamp_count = 0;
uniform float speed = 1.0;

const float LEVELS = 9.0;

varying vec2 at;

float bayer2(vec2 v) {
	v = floor(v);
	return fract(v.x * 0.5 + v.y * v.y * 0.75);
}

void vertex() {
	at = VERTEX;
}

void fragment() {
	vec2 art = floor(at * 2.0);
	vec2 p = art * 0.5;
	float t = TIME * speed;
	float a = texture(clouds, (p + vec2(7.0, 1.6) * t) / vec2(300.0, 190.0)).r;
	float b = texture(clouds, (p + vec2(-4.0, 2.4) * t) / vec2(170.0, 118.0) + vec2(0.37, 0.61)).r;
	float cloud = a * 0.62 + b * 0.38;
	float amount = 0.34 + 0.66 * smoothstep(0.3, 0.72, cloud);
	float far = smoothstep(clear_radius, clear_radius + clear_soft, length((p - clear_center) * vec2(1.0, 1.2)));
	amount *= mix(near_amount, 1.0, far);
	float glow = 0.0;
	for (int i = 0; i < lamp_count; i++) {
		glow = max(glow, 1.0 - smoothstep(0.1, 1.0, length((p - lamps[i].xy) * vec2(1.0, 1.15)) / lamps[i].z));
	}
	amount *= 1.0 - glow * 0.6;
	float dots = bayer2(art * 0.5) * 0.25 + bayer2(art);
	float steps = clamp(floor(amount * LEVELS + dots) / LEVELS, 0.0, 1.0);
	float shade = floor(smoothstep(0.25, 0.8, cloud) * 5.0 + dots) / 5.0;
	vec3 color = mix(deep_color, pale_color, clamp(shade, 0.0, 1.0));
	color = mix(color, lamp_color, floor(glow * 5.0 + dots) / 5.0 * 0.45);
	COLOR = vec4(color, steps * strength);
}
