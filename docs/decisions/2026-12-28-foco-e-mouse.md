# Mouse preso na janela e pausa ao sair do foco

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Mouse | Preso na janela em foco (`MOUSE_MODE_CONFINED`), no menu e no jogo | Pedido do usuário | — |
| Opção | "Prender o mouse na janela", em Opções > Jogo, ligada (**assumido**) | Quem joga em janela com dois monitores pode querer soltar | — |
| Pausa | Alt+Tab congela tudo (mundo, relógio, batalha, conversa) e cala o som | Pedido do usuário | — |
| Voltar | Precisa de um clique ou tecla, que não vale como comando (**assumido**) | Dá tempo de se situar, sobretudo em batalha e pesca | — |
| Como congela | `Engine.time_scale = 0` (`FocusPause`). Rejeitado: `SceneTree.paused`, que já para só o mundo quando uma tela abre; a batalha roda mesmo com ele | Um só lugar para tudo | — |
| Testes | Com `--script` a janela não prende o mouse nem pausa | O computador continua livre durante os testes | — |
