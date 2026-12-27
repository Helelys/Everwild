# Praia em pixel fino: decisões

Quinta parte da reforma gráfica (depois de fazenda, floresta, vila e interiores da vila).
Colisões, poças, pesca, saídas, cocos e textos não mudaram; só o desenho.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Chão | Pinturas do mapa inteiro em `art/farm/beach/` (`grass`, `dirt`, `sand`), em meia escala | Mesmo caminho das outras regiões; `farm_ground.mjs` ganhou o lugar `beach` | o mapa mudar de tamanho |
| Ordem das camadas | Areia por baixo da grama (antes era por cima) | As folhas e a sombra da grama caem sobre a areia | - |
| Buracos de terra na grama | Fechados; ficam só as trilhas | Pareciam defeito, como na vila | - |
| Poças | Contorno tirado das antigas | Os encontros usam as mesmas células | as poças mudarem de lugar |
| Reflexo | `Puddle.world_size()` e escala do reflexo dividida pela da poça | A arte tem o dobro de pixels, o tamanho no mundo é o mesmo | - |
| Mar | 8 quadros em ciclo fechado, com cristas que andam até a beira | Rejeitado um shader de água: o resto do jogo é pixel pintado, e a caverna e os lagos já usam quadros | o mar ficar maior que a tela da praia |
| Coqueiros | 10 desenhos; cada um escolhe o seu pelo `palm_id` | Antes os 40 eram iguais e todos mostravam cocos. Agora quem não dá coco aparece sem cocos | - |
| Píer da vila | `village_yard.gd` veste o píer quebrado, em obra e pronto | Era o que faltava dos projetos da vila | - |
| Arte antiga | Continua em `art/beach/` | Serve de molde para o contorno, e a gruta da maré ainda usa parte dela | a gruta for refeita |

## Como refazer

```text
node art_src/scenery/farm_ground.mjs <raiz> - beach
node art_src/scenery/beach_ground.mjs <raiz> [pasta de prévia]
node art_src/scenery/beach_props.mjs <raiz> [prévia.png]
```

Depois `--import` e `tools/generate_world_map.gd -- beach`.

## Provas

`tools/validate_stage58.gd`, `tools/capture_beach_fine.gd` e
`production/qa/evidence/2026-12-26-praia-{dia-1,dia-2,noite}.png`.

## Em aberto

- Gruta da maré: o barco, o pedestal e a água de lá ainda são os antigos.
- Ícone do coco: vai junto com os outros ícones da mochila.
