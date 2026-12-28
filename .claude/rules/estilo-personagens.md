---
paths:
  - "art_src/characters/**"
  - "art_src/portraits/**"
  - "art/characters/**"
  - "scripts/player/player_look.gd"
  - "scripts/ui/character_creator.gd"
---

# Estilo dos personagens (aprovado em 2026-12-27)

Vale para protagonista, moradores e qualquer pessoa nova. Substitui o pixel fino
de 57 px de `docs/decisions/2026-12-26-pixel-fino-e-retratos.md` desde 2026-12-27 (ver `docs/decisions/2026-12-27-personagens-76px.md`).

**Modelo aprovado:** `art_src/characters/estilo_novo.px.js` (imagem: `estilo_novo.png`).
Abra a imagem antes de desenhar. Na dúvida entre este texto e o modelo, vale o modelo.
`teo_conceito.px.js` e `art_src/personagens_antigos/` NÃO são referência de estilo.

## Medidas do adulto (px de arte, de frente)

| Parte | Medida |
|---|---|
| Altura total | 76, da ponta do cabelo à sola |
| Cabeça com cabelo | 23 de altura; cerca de 21 de largura, até 23 com as pontas |
| Rosto | 12 de largura; laterais retas até as orelhas; queixo largo, nunca em ponta |
| Pescoço | 2 a 3 linhas visíveis, 4 de largura |
| Ombros / punhos | cerca de 20 / 25 |
| Tronco com casaco | do queixo à cintura, cerca de 26 linhas |
| Pernas | cerca de 24 linhas; 6 de largura cada; vão de 3 a 4 entre elas |
| Calçado | 5 linhas; 7 a 8 de largura |

- Corpo magro, em pé, braços soltos, mãos na altura do quadril.
- Idade e porte mudam altura e largura do corpo, não o tamanho do rosto nem dos olhos.
- Erros já recusados: cabeça oval ou grande, cabelo volumoso para os lados, corpo largo.

## Desenho

- **Contorno parcial.** Roupa sem linha em volta: a borda é o próprio tom da peça.
  Escuro só no cabelo, no maxilar, entre as pernas, na barra do casaco e nos punhos.
  Nunca preto puro: ameixa/azul-noite `#1f1a2e`; no cabelo, o tom mais escuro dele.
- **Luz da esquerda.** Lado esquerdo com luz fria azulada; lado direito em sombra.
- **Blocos grandes.** 3 a 5 tons por material, em manchas de 2 px ou mais. Sem
  pontilhado, textura, degradê ou pixel solto. Dobra é uma faixa escura, não um risco.
- **Cores apagadas e frias na roupa,** pele quente. No máximo uma peça de destaque
  (ex.: camisa mostarda), também dessaturada.
- **Olhos:** 3 x 3, cílio escuro em cima, branco à esquerda, pupila no meio, íris à
  direita. **Boca:** 3 px, uma linha. **Nariz:** 1 ou 2 px de sombra. Expressão neutra.
- **Cabelo:** mechas em diagonal, brilho em um bloco à esquerda, franja até perto das
  sobrancelhas, laterais retas, poucas pontas de 1 a 2 px.
- A linha de chão do modelo é só apresentação; não vai para a folha do jogo.

## Protagonista e criação de personagem

Mantém o que o criador já oferece (`PlayerLook`): 4 penteados (espetado, longo, coque,
rabo de cavalo), 2 corpos, e as cores de pele, cabelo, camiseta e calça/saia. Ordem e
ids não mudam, porque os saves guardam os índices.

- **Uma base só.** Rosto, corpo e pose são iguais em todas as combinações; penteado e
  roupa são camadas por cima. Nenhum penteado muda a largura do rosto ou a altura dos
  olhos. Coque e rabo de cavalo podem passar da largura do cabelo; o topo cabe no quadro.
- **Troca de cor exata.** Cada grupo usa 5 tons, listados em `OPCOES` de
  `art_src/characters/novo/protagonista.mjs`, e o shader troca essas cores exatas (20 trocas).
  Os tons de um grupo não podem aparecer em outro grupo nem em partes fixas (olhos,
  contorno, bota, ferramenta). Exceção aprovada: esses tons novos entram na paleta do jogo.
- **O contorno do cabelo é um tom do próprio cabelo,** para mudar junto com a cor.
- **Toda combinação precisa ler bem:** conferir pele retinta com cabelo preto e pele
  clara com cabelo loiro. O rosto não pode sumir no cabelo.
- As opções de cor devem seguir a linha apagada do estilo, sem cores de néon.
- O protagonista tem o mesmo nível de detalhe dos moradores: ele se destaca pela
  silhueta e pela peça de destaque, não por mais contorno ou saturação.

## Animação

- Frente, costas e lados, parado e andando; depois os golpes das ferramentas.
- O volume não muda entre quadros: cabeça, rosto e largura do corpo ficam iguais.
- O lado é desenhado de perfil, não é a frente estreitada. A direita pode ser o espelho
  da esquerda, com a luz refeita para continuar vindo da esquerda.

## Processo

1. Desenhar do zero na pxl-pixel-art. Referência de terceiros serve só para estilo e
   proporção: nunca decalcar, usar `trace` nem importar imagem com marca d'água.
2. Desenhar a frente, comparar lado a lado com o modelo e corrigir.
3. Mostrar ao usuário e esperar aprovação antes de animar ou colocar no jogo.
4. Antes de trocar qualquer arte, guardar a antiga numa pasta (como `art_src/lumons_antigos`).

## Decidido (2026-12-27)

- **Altura no mundo:** 38 px (escala 0,5). As portas crescem para acompanhar.
- **Quadros:** andar 64x88; golpes 144x152. Do centro do quadro aos pés: 41 px nos dois.
- **Troca no jogo:** moradores e protagonista entraram juntos. As cores do criador são os tokens
  `HERO_*` da paleta; mudar `OPCOES` exige mudar os tokens também.

- **Retratos de diálogo:** pixel art de 120x144, um pixel de arte por pixel da interface, sem
  suavização. Modelo: `art_src/portraits/novo/anselmo.mjs`; partes comuns em `pessoa.mjs`.
  Mesmas cores do personagem no mundo (ver `docs/decisions/2026-12-27-retratos-pixel-art.md`).

## A decidir com o usuário

- **Cenário e Lumons:** se acompanham o estilo novo, e em que ordem.
