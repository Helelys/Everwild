# Culturas e estações — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Duração da estação | 30 dias (`season_length` em `assets/data/day_cycle.tres`); o dia 1 é Primavera 1; ano de 120 dias | Escolha do usuário | — |
| Relógio | "Primavera 3"; do 2º ano em diante "Primavera 3, ano 2" | Mostra a estação sem ocupar mais espaço | — |
| Culturas | 12, 3 por estação, inverno incluído (dados em `scripts/farming/crop_data.gd`) | Escolha do usuário | o número de culturas passar de ~30 (aí vale um `.tres` por cultura) |
| Primavera | Cenoura (3 dias), Batata (6), Morango (8, dá de novo a cada 4) | **assumido** | balanceamento |
| Verão | Tomate (8, de novo a cada 4), Milho (10), Melão (12) | **assumido** | balanceamento |
| Outono | Abóbora (13), Berinjela (5, de novo a cada 5), Uva (10, de novo a cada 3) | **assumido** | balanceamento |
| Inverno | Nabo (4), Couve (6), Repolho-roxo (9) | **assumido** | balanceamento |
| Preços | Semente de 10 a 70 moedas; colheita de 20 a 150 | **assumido**: as caras e demoradas pagam mais por lote | a caixa de venda e a economia forem revistas |
| Troca de estação | Na 1ª manhã da estação nova, o que não cresce nela murcha (planta seca); E limpa o lote | Escolha do usuário | — |
| Plantar com E | Usa as sementes escolhidas na barra; sem sementes na mão, as primeiras da mochila que crescem na estação | **assumido**: deixa escolher sem menu novo | — |
| Fora de época | Não planta e não gasta a semente ("Tomate não cresce na primavera.") | Evita perder semente sem querer | — |
| Loja de sementes | Vende só as sementes da estação atual (a cenoura sai no verão) | **assumido**, padrão do gênero | — |
| Totem | Planta a cultura das sementes postas, só na estação dela; a criatura limpa plantas secas; guarda um tipo de semente e um de colheita por vez | **assumido** | o totem ganhar menu de cultura |
| Árvores | Os carvalhos verdes da fazenda, floresta, vila e montanha trocam pela árvore da estação (cerejeira, jacarandá e bétula; carvalho escuro e salgueiro; bordo; geada); pinheiros não mudam | Escolha do usuário; a arte já existia | — |
| Arte | Novas em `res://art/crops/` (fonte `art_src/crops/crops.px.js`); a cenoura mantém a dela | Mesmo estilo da cenoura | — |

## Em aberto / adiado
- **assumido:** o chão continua verde no inverno (só as árvores mudam).
- Plantas que murcham não devolvem nada; não há estufa nem cultura de duas estações.
- Os moradores ainda não falam da estação.
