# Caverna em pixel fino — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Sorteio dos andares | `CaveLayout` não muda e continua medindo as peças antigas; o desenho novo tem o dobro de pixels e o mesmo tamanho no mundo | A mesma semente dá o mesmo andar, com as mesmas colisões, chave e pedras | as peças mudarem de tamanho |
| Chão | Nó `CaveGround` (só desenho): piso de 512 px sem emenda, rocha maciça, sombra no pé das paredes e detalhes. Rejeitado: refazer o TileSet, que repetiria o mesmo quadradinho | `Ground` e `Walls` ficam invisíveis, só com o tamanho do mapa e a colisão | — |
| Paredes | Um desenho por lado (cima, `south`, `right`, `tip`) em vez de espelhar | A luz vem sempre da esquerda, e a pedra some na rocha para o lado certo | — |
| Peças cortadas | Montadas com a ponta esquerda e a direita do desenho; a emenda é uma fresta escura | Acaba com o corte reto no fim da parede | — |
| Detalhes | Cogumelos, ossos, musgo, poças e lascas do minério do andar, com semente própria | Dão variedade sem mexer no sorteio; não têm colisão nem dão item | virarem itens de coleta |
| Escada de subida | Arco de pedra com degraus; trancada = portão de ferro e cadeado | Lê-se de longe se o andar já foi aberto | — |

Pedras e minérios usam os desenhos feitos na fazenda (`FineNature`).
O elevador de teste da fazenda usa a mesma escada nova.

## Verificação

- `tools/validate_stage60.gd`; fotos de `tools/capture_cave_fine.gd` em
  `production/qa/evidence/2026-12-26-caverna-*.png`.
- Sem limite de quadros, na máquina de desenvolvimento: 768 a 933 FPS.

## Em aberto

- A gruta das marés e o vulcão ainda usam a arte antiga; as paredes da gruta são as mesmas peças.
- O cenário das batalhas na caverna ainda é o antigo (será refeito com as batalhas).
