# Lumons em pixel fino (2026-12-27)

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| De onde sai a arte | Poses de referência que o usuário já aprovou, repintadas por `art_src/lumons/pintor.mjs` | Mantém o personagem; as referências são pixel grosso ampliado, então só aumentar não traz detalhe | Um Lumon ganhar desenho novo |
| Rosto e patas | Desenhados à mão em `art_src/lumons/<id>.mjs` | É onde a expressão se perde na conversão | — |
| Troca | Um por um, pela lista `LumonArt.FINE` | O jogo funciona inteiro com antigos e novos misturados | Todos prontos: a lista pode sair |
| Tamanho | Quadro no dobro, mostrado pela metade | Posições e alvos da batalha não mudam | — |

## Voltar atrás
A arte antiga dos 23 está em `art_src/lumons_antigos/<id>/`. Para trocar (um, vários ou `todos`):

    node art_src/lumons/trocar.mjs antigo varkhan nerith
    node art_src/lumons/trocar.mjs novo todos

Depois, `--import` no Godot. O comando troca os arquivos de `art/` e a lista `LumonArt.FINE`. Testado com os 23, ida e volta: a arte nova volta idêntica.

## Como mexer num Lumon
1. Editar `art_src/lumons/<id>.mjs` (materiais, rosto, o que ondula). As texturas estão em `materiais.mjs`.
2. `node art_src/lumons/trocar.mjs novo <id>` e `--import`.
3. Conferir com `tools/capture_lumon.gd` e `tools/validate_stage68.gd`.

Haxe e Terrabell também andam no mapa: a folha sai de `art_src/pxl/<id>_walk_fino.px.js` e fica em `art_src/lumons/mundo/`.

## Regras que mudaram
- Cores por Lumon: 16 na arte antiga, até 128 no pixel fino (teste 47).
- Rosto redondo da batalha: cada Lumon tem o ponto do rosto anotado em `PORTRAIT_FOCUS`.

## Feitos
Os 23: os 21 do Lumonário, o Haxe e a Terrabell.
