# Cemitério (2026-12-27)

Pedido: "algo sombrio, com névoa que dificulte um pouco a visão, o lugar deve ser sempre noite e com
vários arbustos retorcidos de grama morta, onde encontraremos os Lumons".

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Lugar | Fim da trilha leste da praia | O jogo já tinha ali a placa "Cemitério - em breve" (decisão da praia, 2026-12-22) | — |
| Acesso | Aberto desde o começo; a placa avisa "nível 30 ou mais" | Não travar a exploração; o aviso basta | houver missão que leve até lá |
| Níveis | 30 a 40 (`progression.tres`, `region_levels`) | Os níveis 30+ estavam reservados para as próximas áreas | a área seguinte existir |
| Encontros | Spectrion 35, Marionyx 25, Noctalis 25, Umbrax 15; mesma lista de dia e de noite | Lá nunca amanhece; o mais forte é o mais raro | — |
| Sempre noite | `RegionCatalog.ALWAYS_NIGHT` + `cemetery_tint`; o relógio continua andando | Rejeitado: parar ou mudar o relógio, que mexeria com sono, loja e plantio | outra região for assim |
| Névoa | Shader no mundo (`cemetery_fog.gdshader`), com clareira no jogador e nos lampiões | Rejeitado: partículas (muita folha transparente e sem controle da clareira) e filtro de tela (cobriria a HUD) | — |
| Cena | Um só arquivo de lugares (`cemetery.json`) lido pela arte e pelo montador | O desenho e as colisões não se desencontram | — |
| Cripta | Porta selada com luz fria e um texto | Gancho para depois, sem prometer conteúdo | houver algo lá dentro |

Refazer: `node art_src/scenery/cemetery.mjs <raiz>`, `--import`, `tools/generate_cemetery.gd`,
`node art_src/scenery/battle.mjs <raiz> cemetery` e `tools/generate_world_map.gd -- cemetery`.
Ajustes da névoa: `clear_radius`, `clear_soft`, `near_amount` e `strength` no shader.
Teste: `tools/validate_stage72.gd`. Fotos: `tools/capture_cemetery.gd`.
