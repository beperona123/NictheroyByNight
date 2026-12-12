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

## Controle de navegação
Ordens de perseguição mantêm o alvo móvel enquanto pendentes; nova tentativa após término tem intervalo mínimo de 0,5 s. Tarefas de navegação são canceladas ao trocar ordem, geração do monstro ou encerrar perseguição. Watchdog e recuperação de quedas existentes permanecem ativos. Validação física de rotas pendente.

## Validação de navegação
Diagnóstico de rotas: DiagNavigationRoutes, DiagRoutePoints e DiagRouteRepeats, desligado por padrão. Veja [validação](../systems/npc_navigation_validation.md).
