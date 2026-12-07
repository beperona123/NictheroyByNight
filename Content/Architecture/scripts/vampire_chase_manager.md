# vampire_chase_manager.verse
Classe: `vampire_chase_manager` · Instância: `—`
Usado em: quests/M23_M24

## Faz
Perseguição pós-praia. O nome é legado: o nome didático ficou para depois.
- `StartChaseMutator` → `PreChaseCutscene` → spawn do monstro (`MonsterSpawner`, `MonsterSpawnLeadTime` s antes do fim, já invisível) → o monstro aparece `MonsterShowLeadTime` (0,2 s) antes do fim da cutscene → fuga → todos precisam chegar ao `EndChaseMutator` → `EndChaseCutscene`.
- Tentativas infinitas: na captura toca `JumpscareSequence` + grito e volta ao `StartCheckpointDevice`.
- Completa a M23 no início da fuga e a M24 no fim, via `QuestHUDDevice`. Troca a música de perseguição/ambiente e o HUD.
- **Atores do susto:** o `LS_VillainJumpscare` usa o ator dedicado `JumpscareVillain`, e o `LS_GuardJumpscare` usa o `JumpscareVampire`. Os dois ficam no set do susto, com Is Spatially Loaded = false. Regra: um susto nunca compartilha ator com outra cutscene. O `CinematicVillain` é usado por PreChase, EndChase, EndGame, FreeFather e TeaserScare, e EndChase/FreeFather terminam em ForceKeepState.
## Chama
player_speed_manager_device.SetChaseActive · torch_manager.CancelStun · quests_hud_device

## Controle de navega??o
Ordens de persegui??o mant?m o alvo m?vel enquanto pendentes; nova tentativa ap?s t?rmino tem intervalo m?nimo de 0,5 s. Tarefas de navega??o s?o canceladas ao trocar ordem, gera??o do monstro ou encerrar persegui??o. Watchdog e recupera??o de quedas existentes permanecem ativos. Valida??o f?sica de rotas pendente.

## Valida??o de navega??o
Diagn?stico de rotas: DiagNavigationRoutes, DiagRoutePoints e DiagRouteRepeats, desligado por padr?o. Veja [valida??o](../systems/npc_navigation_validation.md).
