# Interiores da vila em pixel fino — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Desenho das salas | Fundo pintado único por sala (`RoomArt`, escala 0,5), de dia e de noite | Mesmo padrão da casa do jogador. Rejeitado: tiles novos, que não dão rodapé, sol e quadros próprios | alguma sala puder ser reformada pelo jogador |
| Casas da Rosa e do Tito | Passaram a ter `RoomArt` próprio; o `Ground` de tiles fica por baixo e só define o tamanho do mapa | Eram as únicas de tiles; agora cada casa tem as cores dela | — |
| Janelas à noite | `NightRooms` só troca o fundo pelo de mesmo nome; o remendo das janelas de tiles saiu | Nenhuma sala da vila usa mais tiles | — |
| Medidas | Paredes, móveis, colisões, saídas e lugares das pessoas iguais aos de antes | Só a arte muda | — |
| Estufa | Também mostra o céu escuro à noite | Antes não tinha versão noturna | — |

- Salas: `art_src/scenery/town_rooms.mjs` (partes comuns em `room_parts.mjs`, usado também por `rooms.mjs`).
- Móveis e aparelhos: `art_src/scenery/town_furniture.mjs` → `art/farm/home/`.
- `tools/generate_night_rooms.gd` e `window_tile.png` foram removidos: as salas de noite vêm do mesmo desenho das de dia.
- Teste: `tools/validate_stage57.gd`. Fotos: `tools/capture_town_interiors.gd`.
