extends RefCounted
## Geometria compartilhada da tela inicial: a linha do chao em primeiro plano.
## A arte (art_src/scenery/title.mjs) pinta a grama a partir desta linha e o cenario
## animado (scripts/ui/menu_backdrop.gd) apoia os Lumons nela, entao os pes
## deles sempre tocam o chao desenhado.

## Comeco e fim da subida do morrinho onde os Lumons ficam (px de tela).
const MOUND_START := 330.0
const MOUND_END := 430.0
## Altura do topo do morrinho (y em px de tela; a campina fica por volta de 316).
const MOUND_TOP := 305.0


## y do primeiro pixel de grama na coluna x: a campina ondulada a esquerda sobe
## suavemente, sem degrau, ate o topo quase plano do morrinho a direita.
static func ground_top(x: float) -> float:
	var meadow := 316.0 + 3.0 * sin(x / 13.0) + 2.0 * sin(x / 5.0)
	var mound := MOUND_TOP + 1.5 * sin(x / 19.0)
	return lerpf(meadow, mound, smoothstep(MOUND_START, MOUND_END, x))
