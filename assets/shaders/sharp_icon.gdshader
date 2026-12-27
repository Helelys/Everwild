shader_type canvas_item;
// Icone nitido em qualquer tamanho de janela: pixel inteiro quando a conta e'
// exata (720p, 1440p) e so' a emenda suavizada quando nao e' (1080p). Usar com
// o filtro linear (ItemIcon.dress).

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 size = vec2(textureSize(TEXTURE, 0));
	vec2 at = UV * size;
	vec2 step_size = max(fwidth(at), vec2(0.0001));
	vec2 seam = floor(at + 0.5);
	at = seam + clamp((at - seam) / step_size, vec2(-0.5), vec2(0.5));
	COLOR = texture(TEXTURE, at / size) * tint;
}
