# Inicio do jogo (criacao de personagem e abertura) — decisions

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Aparencia | Cores (pele, cabelo, camiseta, calca/saia) + 4 penteados + 2 corpos | Identidade do jogador | houver mais roupas para comprar |
| Corpos | Macacao (atual) e saia-jardineira, mesma altura | Golpes das ferramentas reaproveitam as poses | quiserem silhuetas diferentes |
| Cores a escolher | So' tokens da paleta que ja' existem em PNGs | Teto de 271 cores | o teto for revisto |
| Genero nas falas | Pronome escolhido (ele / ela / neutro) ajusta as falas | "demitido/demitida" | houver mais idiomas |
| Perfil | Arquivo user://profile.cfg; Novo Jogo abre a criacao ja' preenchida | Ainda nao ha' save | o save do jogo existir (ele le' o perfil) |
| Nome da fazenda | So' nas falas (cutscene e moradores) | Escolha do usuario | quiserem placa ou HUD |
| Cutscene | Lista de passos em dados (andar, falar, esperar, fade, trocar mapa) tocada por um CutscenePlayer | Personagem e falas mudam por jogador; facil de ajustar | uma cena precisar de animacao fina (AnimationPlayer) |
| Abertura | Cidade grande cinzenta (parada, onibus) -> desce na cidade, praca, Lauro e Iara cumprimentam (Iara cita os Lumons) -> estrada -> casa -> acorda de manha | Escolha do usuario | — |
| Pular | Segurar Esc 1 s pula para dentro da casa; E avanca a fala | Quem rejoga nao precisa rever | — |

## Open / deferred
- Missao inicial (falar com a Iara no Centro de Pesquisa para o Lumon inicial) — **assumed** mantida; o cumprimento da Iara na abertura so' a apresenta.
- Nomes — **assumed** até 16 letras; desde 2026-12-22 os acentos ficam no nome (o texto do jogo passou a usar acentos).
