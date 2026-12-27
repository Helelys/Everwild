# Missão "O Quinto Guardião" (cemitério)

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Estrutura | O mesmo desenho da missão principal: `FifthQuest` (regras e textos, sem nós), `FifthQuestYard` (objetos no mapa), `FifthCutscene` (cena em passos) e `FifthQuestConfig` + `assets/data/fifth_quest.tres` (dados) | Estende um sistema que já existe. Rejeitados: mais etapas dentro de `MainQuest` (o "fim da história" deixaria de ser o fim) e um motor genérico de missões (só há duas) | houver uma terceira missão longa |
| Etapas | Chamado do Anselmo, lápide, três lampiões, oferenda, chefe, despedida | Proposta aprovada pelo usuário | - |
| Quando abre | Depois de O Coração do Vale, sem prazo | A Aurora só pode se despedir depois que o coração volta a bater | - |
| Jogo salvo | Dentro do estado da missão principal, chave `fifth` | Não muda o formato; quem já terminou a história recebe o chamado | - |
| Oferenda | `QuestOffering` faz as contas para a árvore e para a cripta; o diário usa uma ou outra | Evita repetir as regras de entrega | - |
| Chefe | Umbrax nível 40, vida x2,2, defesa x0,8, quatro golpes próprios, fúria na metade da vida | Simulação com 6 equipes de três, sem poções: 83% de vitórias no nível 40 (8,5 turnos) e 50% no 34. Com vida x2,6 e a mesma defesa caía para 50% no nível 40 | acharem fácil ou difícil |
| Cripta | Região própria (`tools/generate_crypt.gd`), sempre noite, sem encontros | Mesmo caminho das outras regiões; o limite de luzes por objeto do modo Compatibility não é dividido com o cemitério | - |
| Lampiões | Luz e clareira na névoa criadas ao acender | 11 luzes do mapa + 3 lampiões + Lamparina = 15, no limite de 16 | o cemitério ganhar mais luzes |
| Lamparina da Aurora | Acende sozinha à noite ao ar livre, no cemitério e na cripta; a caverna mantém a luz dela | Prêmio que ajuda sem ocupar a mochila | - |
| Aurora | Vai embora com o Umbrax e não volta | Pedido da proposta | - |

Validação: `tools/validate_stage74.gd` (com `-- <pasta>` e janela, tira as fotos).
