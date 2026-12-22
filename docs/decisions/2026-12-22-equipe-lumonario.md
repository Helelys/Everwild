# Equipe, despertar e Lumonário (fase 1 do roteiro) — decisões

Roteiro: `docs/decisions/2026-12-22-roteiro-fazenda-lumons.md`, fase 1.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Tamanho da equipe | Até 6; o 1º é o parceiro | Pedido do usuário | — |
| Lumons a mais | Reserva na aba Lumons | Antes do santuário (fase 2) | a fase 2 transforma a reserva no santuário |
| Como ganhar um Lumon | A Iara desperta um rubi; o Lumon vem no nível 1 e o rubi é gasto | Pedido do usuário | — |
| Troca na batalha | Por escolha gasta a vez; depois de um desmaio a escolha é grátis; derrota só com todos desmaiados | Pedido do usuário | — |
| XP | Dividida (arredondada para cima) entre quem entrou em campo e terminou de pé | "Quem lutou divide" | a divisão parecer lenta para subir a equipe |
| Lumonário | Aba nova: silhueta (nunca visto), visto (enfrentado), despertado (ficha com descrição e onde vive) e o total | Pedido do usuário | — |
| Dados de cada Lumon | `LumonInstance` (RefCounted) com espécie, nível, XP, vida e ataques; `GameState` guarda a equipe, a reserva, os vistos e os despertados | As funções antigas do parceiro passam a valer para o 1º da equipe, então hospital, poção, totem e os testes antigos continuam iguais | — |
| Alternativa descartada | Um gerenciador global novo, ou um `.tres` por Lumon | Mais uma peça global sem ganho; `.tres` com dados do jogador no salvamento pode carregar código | — |
| Salvamento | Chaves `equipe`, `reserva`, `vistos`, `despertados`; um jogo salvo antigo vira uma equipe de 1 | Compatível com os espaços já salvos | — |

## Assumido (o usuário pode mudar)
- **assumido:** quem desmaiou na batalha não ganha XP.
- **assumido:** o hospital cura a equipe e a reserva.
- **assumido:** a poção da aba Lumons vai para o Lumon selecionado (ou o parceiro, se um rubi estiver selecionado).
- **assumido:** a equipe nunca fica vazia (não dá para mandar o último para a reserva).
- **assumido:** Lumons selvagens contam como "vistos" assim que a batalha começa; os da caverna e do vulcão também.
- **assumido:** o painel de despertar abre sozinho sempre que se conversa com a Iara depois de escolher o inicial (Esc fecha).
- **assumido:** "onde vive" vem das tabelas de encontro das regiões; Rokthar, Veydrak, Draknid e Thalassor têm o texto fixo no painel.
