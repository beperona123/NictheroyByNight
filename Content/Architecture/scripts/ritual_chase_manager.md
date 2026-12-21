# ritual_chase_manager.verse
Classe: `ritual_chase_manager` · Instância: `Ending Villain Chase Manager`
Usado em: M51–M53

## Faz
- **Começa** no `StartChaseTrigger` (`StartChaseTrigger`, ao libertar o pai): registra os jogadores em `EndPlayerRef` (`End Player Reference`), ativa e aguarda breve buffer cosmético antes de tocar `RescueCutscene` (`LS_FreeFather`, 9,13 s) com todos em stasis e invisíveis. Em paralelo: teleporte ao checkpoint `TeleportLeadTime` s antes do fim, e spawn do vilão + música de perseguição (em loop) + velocidade `MonsterSpawnLeadTime` s antes do fim.
- **Velocidade do vilão:** `MonsterRunSpeedMultiplier` = 0,7.
- **Game over:** some com o vilão e para a música, toca o susto. `JumpscareTeleportLead` s antes do fim, teleporta. `GameOverSpawnLeadTime` s antes do fim, respawna o vilão e a música volta. Os dois valores são 0,5.
- **Game over → cruzes:** antes do teleporte chama `CrossRitual.ResetCrosses()` (`CrossRitual` = `cross ritual device`); as cruzes voltam à posição inicial e o contador ao valor real.
- **Para** no `StopChaseTrigger` (o `SolvedTrigger` das cruzes): some com o vilão, registra os jogadores em `EndPlayerRef`, toca `FinalCutscene` (`CSD RitualComplete` = `LS_EndGame`) com todos em stasis e invisíveis, teleporta todos para `FinalAreaCheckpoint` (só aí voltam a se mexer), e mostra o HUD. Não chama mais o `EndGameDevice` (a partida não termina; `EndGameDevice` e `FinalAreaHoldTime` ficaram sem uso).
- O `End Player Reference` (cópia do jogador em `LS_FreeFather` e `LS_EndGame`) possui Visible in Game = ON e é ativado programaticamente pelo manager antes das sequências.
## Refs
| Campo | Label |
|---|---|
| RescueCutscene | `CSD FreeFather` |
| FinalCutscene | `CSD RitualComplete` |
| EndPlayerRef | `End Player Reference` |
| EndGameDevice | `EndGame_M47_Victory` |
| FinalAreaCheckpoint | `Chkpt_M47_FinalAreaEndGame` |
- **Atores do susto:** o `LS_VillainJumpscare` usa o ator dedicado `JumpscareVillain`, e o `LS_GuardJumpscare` usa o `JumpscareVampire`. Os dois ficam no set do susto, com Is Spatially Loaded = false. Regra: um susto nunca compartilha ator com outra cutscene. O `CinematicVillain` é usado por PreChase, EndChase, EndGame, FreeFather e TeaserScare, e EndChase/FreeFather terminam em ForceKeepState.
## Chama
player_speed_manager_device.SetChaseActive · torch_manager (CancelStun, suppress) · modal_ui_coordinator · cross_ritual_device.ResetCrosses

## Controle de navegação
Ordens de perseguição mantêm o alvo móvel enquanto pendentes; nova tentativa após término tem intervalo mínimo de 0,5 s. Tarefas de navegação são canceladas ao trocar ordem, geração do monstro ou encerrar perseguição. Watchdog e recuperação de quedas existentes permanecem ativos. Validação física de rotas pendente.

## Validação de navegação
Diagnóstico de rotas: DiagNavigationRoutes, DiagRoutePoints e DiagRouteRepeats, desligado por padrão. Veja [validação](../systems/npc_navigation_validation.md).
