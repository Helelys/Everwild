# Salvamento automático — decisions

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Espaços | 3 espaços de salvamento | Pedido do usuário | — |
| Novo jogo | Antes da criação de personagem, a lista dos 3 espaços; um espaço ocupado pede confirmação para ser apagado | Pedido (recomendado) | — |
| Apagar | Botão Apagar em cada jogo da lista, com confirmação | Pedido (recomendado) | — |
| Continuar | A mesma lista; mostra nome, fazenda, dia e dinheiro de cada espaço | Precisa diferenciar os 3 jogos | — |
| Quando salva | Só no fim do dia (dormir ou desmaiar às 2h); fechar no meio do dia perde aquele dia | Pedido (recomendado) | o usuário quiser salvar ao sair |
| O que salva | Tudo: perfil e aparência, dia, dinheiro, mochila, baús, fazenda e plantações, móveis, casa, ferramentas, Lumons e almas, missões, cavernas e conquistas | Pedido (recomendado) | — |
| Ao continuar | Acorda na cama no dia seguinte (o estado do fim do dia salvo) | Salvar só ao dormir | — |
| Aviso | "Jogo salvo" no aviso do topo ao acordar | Pedido (recomendado) | — |
| Formato | JSON em `user://saves/slot_N.json`, com número de versão; cada sistema sabe se converter em dicionário e voltar (`to_save`/`load_save`) | Leve, legível, sem carregar código de fora | o arquivo ficar grande ou lento |
| Rejeitado | Salvar Resources (`.tres` com ResourceSaver) | Um `.tres` pode carregar scripts (risco num arquivo editável) e boa parte do estado está em variáveis estáticas, não em Resources | — |
| Rejeitado | ConfigFile | Ruim para dados aninhados (fazenda, baús, Lumons) | — |
| Escrita segura | Grava em `slot_N.tmp` e troca pelo arquivo no fim | Um travamento no meio não corrompe o jogo salvo | — |

## Open / deferred
- As opções temporárias de teste (10.000 moedas, inicial no nível 20, rubi do Myrthalis, reforma grátis) valem só para jogos novos (assumed).
- Itens soltos no chão (madeira ou pedra que ninguém pegou antes de dormir) não vão para o arquivo e somem ao continuar (assumed).
- O retrato das regiões cobre a fazenda e a cabana (onde dá para plantar, cortar, colocar baús, mudas, totens e móveis); as outras regiões voltam como são (cocos, caverna e missões ficam no estado geral).
- Os antigos testes rodam sem espaço escolhido (`SaveGame.current_slot = -1`): nada é gravado no disco do jogador.

## Cama: descansar até a noite (2026-12-22)
| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Pergunta | Antes das 20:00 a cama pergunta "Até amanhã" / "Até a noite"; Esc ou o X desistem; de noite dorme direto | Pedido do usuário | — |
| Descansar | Tela escurece e o relógio pula para as 20:00 do mesmo dia | Pedido | — |
| Efeitos | Não passa o dia, não salva e não repõe energia (assumed) | Salvar só no fim do dia; evita energia de graça | o usuário quiser energia ao descansar |
