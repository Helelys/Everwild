# Fazenda, fase 4: qualidade, caixa de vendas, adubo e ração

Aprovado em 2026-12-23 ("Pode começar", com as escolhas sugeridas).

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Qualidade | Item próprio por qualidade (`carrot_silver`, `carrot_gold`), resolvido por `CropQuality` | Mochila, baús, barra e jogo salvo continuam só com id e quantidade | houver qualidade em peixes ou produtos de animais |
| Rejeitado | Campo "qualidade" em cada espaço da mochila | Mudaria pilhas, arrastar, baús, salvar e todas as consultas de quantidade | itens precisarem de vários atributos |
| Chances | Sem adubo 15% prata e 5% ouro; simples 35/15; forte 40/40 | Valores assumidos, em `assets/data/farming.tres` | depois de jogar alguns dias |
| Valor | Prata +25%, ouro +50% (venda e comer cru) | Pedido na proposta | — |
| Panela | Qualquer qualidade, a mais baixa primeiro; prato igual | Não gasta ouro sem querer | pratos tiverem qualidade |
| Caixa de vendas | `Economy` guarda (`ship`, `take_back`) e paga ao dormir (`settle`) | As contas ficam num lugar só; o painel só pede | — |
| Desmaio | A multa é cobrada antes do pagamento da caixa | As vendas do dia não são punidas | — |
| Adubo | F na terra arada e vazia; vale até a planta sair (no morango, todas as colheitas) | "Dura um plantio" | — |
| Adubo simples | Bancada: 1 semente de árvore + 3 madeiras = 3 | Valores assumidos | — |
| Adubo forte | Lauro, 40 moedas | Valor assumido | — |
| Ração | Craft à mão: 1 colheita qualquer (a mais barata primeiro) = 3; Tião: 5 por 50 | Valores assumidos | — |
| Cocho | 9 rações, uma por animal por noite | Três dias com o prédio cheio | houver prédio maior |
| Sem ração | Só não produz naquele dia, com aviso de manhã | Pedido na proposta | — |

Limites conhecidos: num campo de totem com rubi e sementes, a criatura replanta
assim que colhe, então não sobra terra vazia para adubar. A colheita do totem
tem qualidade, com as chances da terra sem adubo.

Teste: `tools/validate_stage43.gd`. Imagens: `production/qa/evidence/farm4_*.png`.
