# scare_cinematic_manager.verse
Classe: `scare_cinematic_manager` · Instância: `—`
Usado em: systems/shop_accolades_analytics

## Faz
- `PlayRandomScare()` sorteia **uma** CSD de `CinematicSequences` (`CSD_Sys_GuardJumpscare`, `CSD_Sys_VillainJumpscare`) e dá um único `Play()`: as CSDs têm Visibility = Everyone, então tocam para a sessão toda (um `Play(jogador)` por jogador reiniciava o susto N vezes).
- `UseZoneLoop = false` desliga o modo antigo (loop por `TriggerZone` / `StopCinematicLoopTrigger`).
## Chamado por
vbucks_shop (`ScareManager`)
