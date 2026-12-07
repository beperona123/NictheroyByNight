# Sistema · Rodada, entrada, câmera e HUD nativo
Quests: [P0](../quests/P0_pregame_intro.md). As regras de entrada (join in progress, Social Joining, matchmaking) estão no P0.

- **`Core_IslandSettings`:** até 4 jogadores, cooperativo, **1 rodada**, spawn em spawn pads.
- **`Core_RoundSettings`** (único): o *On Round Start* reseta o mapa e atribui a Mission0. Recebe *Disable Matchmaking* no fim da `CSD Intro`.
- **Câmera:** `Core_FirstPersonCamera`, adicionada a todos no início (o jogo é em primeira pessoa). Movimento: `Core_PlayerMovementDefault` (preset BR).
- **HUD nativo:** o `Core_NativeHUDController` esconde quase tudo do Fortnite. Fica só o HUD customizado.
- **Ambiente:** o `Core_NightDaySequence` mantém noite fixa (sem sol, neblina azul-escura).
