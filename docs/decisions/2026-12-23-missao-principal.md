# Missao principal: O Coracao do Vale — decisions

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Historia | Arvore de pedra na fazenda; diario da Aurora; quatro Guardioes; final com a despedida dela | Escolha do usuario | — |
| Ritmo | Sem prazo; os meses seguem com 30 dias | Escolha do usuario | — |
| Capitulo | Oferenda na arvore -> pagina do diario -> Guardiao -> galho floresce e a fazenda ganha algo | Usa plantar, cozinhar, pescar, minerar e lutar | algum pedido travar o jogador |
| Padrao | Dados em `assets/data/main_quest.tres` + regras estaticas (`MainQuest`) + etapa em `GameState` + pecas colocadas em jogo (`MainQuestYard`) | Mesmo molde dos projetos da vila | houver missoes paralelas |
| Rejeitado | Sistema generico de missoes ou addon de dialogo | Custo alto para uma missao linear | houver varias missoes |
| Chefes | Verdaryn 12, Thalassor 20, Rokthar 32, Draeven 46; golpes proprios, furia com meia vida, 1 cura por luta | Escolha do usuario | — |
| Forca dos chefes | `stat_mult` (ataque) separado de `def_mult` (defesa); a furia sobe so' o ataque. Vale tambem para o Thalassor | O dano e' ataque menos defesa: com defesa extra os golpes tiravam 1 a 3 e nenhuma equipe do mesmo nivel vencia | a formula de dano mudar |
| Rubi | Guardiao vencido sempre deixa o rubi; com o bau cheio, a arvore guarda e entrega de manha | Nao perder a recompensa | — |
| Barco | O "Sim" do Anselmo agora leva 'a gruta do Thalassor | O capitulo 2 precisa da viagem | — |

> Niveis e forca dos chefes trocados em 2026-12-24: ver `2026-12-24-niveis-das-areas.md`.

## Simulacao dos chefes (60 lutas; sempre o golpe mais forte, sem itens nem trocas)

| Chefe | 1 Lumon no nivel | 3 no nivel | 3 com +3 niveis |
|---|---|---|---|
| Verdaryn | 25% | 76% | 100% |
| Thalassor | 25% | 75% | 96% |
| Rokthar | 0% | 83% | 95% |
| Draeven | 0% | 66% | 78% |

## Ajudas de teste desligadas
- Moedas iniciais 10000 -> 100 (**assumido**: dez sementes de cenoura).
- Inicial volta ao nivel 1; sem rubi nem totem de brinde; bau so' com as ferramentas; sem elevador do vulcao na fazenda.
- Primeira reforma da casa: gratis -> 2000 moedas (**assumido**).

## Open / deferred
- Desenho exclusivo dos Guardioes: hoje sao os Lumons existentes, maiores.
- Pedidos das oferendas e recompensas (+50% de crescimento, raio de 7 lotes, 2 pedras por dia ate' 6) — **assumed**.
- Ritmo dos primeiros 30 dias: medir jogando.

Testes: `tools/validate_stage49.gd`. Capturas: `production/qa/evidence/quest_*.png`.
