class_name GlowLight
extends RefCounted
## Luz redonda que some na beira (2026-12-27): o halo do jogador na caverna, a
## Lamparina da Aurora e os lampioes da vigilia.

## Onde fica o meio-tom do degrade e quanto ele vale.
const MIDDLE := 0.55


static func make(light_name: String, size: int, color: Color, energy: float) -> PointLight2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color.TRANSPARENT)
	gradient.add_point(MIDDLE, Color(Color.WHITE, MIDDLE))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = size
	texture.height = size
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	var light := PointLight2D.new()
	light.name = light_name
	light.texture = texture
	light.color = color
	light.energy = energy
	return light
