# intro_sequence_controller_device.verse
Classe: `intro_sequence_controller_device` · Instância: `intro sequence controller device`
Usado em: P0

## Faz
- `RoundBeginEvent`: o jogador 0 é registrado no `IntroPlayerRef` (`Intro Player Reference Test2`), ativado, entra em stasis após breve buffer de streaming cosmético, fica **escondido** (`Hide`) e é teleportado para a origem (sobe Z de 5 em 5 até achar espaço). Depois toca a intro e move os spawn pads para os `TargetProps`.
- Os outros jogadores, e quem entra durante a intro (`PlayerAddedEvent`), ficam em stasis e escondidos.
- `StoppedEvent` da intro: libera e mostra todos, e teleporta o jogador *i* para `SpawnPads[i]` (+100 no eixo up).
## Refs
| Campo | Label |
|---|---|
| RoundSettings | `Core_RoundSettings` |
| CinematicSequence | `CSD Intro` |
| IntroPlayerRef | `Intro Player Reference Test2` |
| IntroLocationHUD | `HUD Message Device Intro Location` |
| IntroPartnersHUD | `HUD Message Device Intro Partners` |
| SpawnPads | `SpawnPad_P0_Player1` … `SpawnPad_P0_Player4` |
## Escuta
`Core_RoundSettings` RoundBeginEvent · `CSD Intro` StoppedEvent · PlayerAddedEvent
