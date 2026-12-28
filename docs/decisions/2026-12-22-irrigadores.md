# Irrigadores — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Tipos | Cobre, Esmeralda e Obsidiana (arte do usuário, redesenhada em `art_src/sprinklers/sprinklers.px.js` → `res://art/sprinklers/`) | Pedido do usuário | — |
| Alcance | Cobre: 1 bloco em volta (3x3, 8 lotes); Esmeralda: 2 (5x5, 24); Obsidiana: 3 (7x7, 48). Em `farming.tres` (`sprinkler_reach`). Até 2026-12-28 era 4 em cruz, 8 e 24 | Escolha do usuário | — |
| Receita (bancada de trabalho) | Cobre: 5 cobre + 5 pedra; Esmeralda: 5 esmeraldite + 5 cobre; Obsidiana: 5 obsidianita + 5 esmeraldite | Escolha do usuário | balanceamento |
| Onde fica | Uma casa livre da fazenda, fora dos lotes; colocado e recolhido como o baú (barra + clique, ou F) | Escolha do usuário | — |
| Quando rega | Na hora em que é colocado e toda manhã, depois de a estação virar e antes de os totens trabalharem | Escolha do usuário | — |
| Padrão | Mais um tipo do `PlaceableCatalog` (colocar, recolher, grade e salvamento já existem); rejeitado: mira própria como a do totem, porque ocupa uma casa só | Menos código novo | o irrigador ganhar área visível ao colocar |

## Em aberto / adiado
- **assumido:** só na fazenda (na vila, praia etc. aparece "O irrigador só pode ser colocado na fazenda.").
- **assumido:** a área regada não aparece na hora de colocar.
- **assumido:** planta seca e planta madura não são regadas (mesma regra do regador).
