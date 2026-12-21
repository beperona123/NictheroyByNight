# guard_area_device.verse
Classe: `guard_area_device` · Instância: `Verse_M40_MACGuardAreaController`
Usado em: M46–M51, systems/checkpoints_guards

## Faz
- Ativa quando alguém entra na `ActivationZone` (`Zone_M40_EnterMACTerritory`). Nesse momento faz o snapshot do inventário e spawna os `Guards`.
- `ResetArea` (um guarda pegou alguém): volta **tudo** ao estado da entrada do MAC (início da M47). A lista completa está em systems/checkpoints_guards.
- Stand down no `StandDownTrigger` (`Trig_M45_StartFinalRitualChase`).
## Campos de reset
`ButtonsToReEnable` · `ButtonsToDisable` · `PropsToShow` / `PropsToHide` · `SequencesToRewind` · `ResetTriggers` · `BarriersToReEnable` · `CraftingStationsToReset` (`ResetCraft`) · `TrackersToReset` (Reset + Remove) · `RestoreMainQuestIndex` (= 45) + `QuestHud` (AssignToAll + `RestoreMainQuest`).
## Chama
crafting_station_device.ResetCraft · quests_hud_device.RestoreMainQuest · inventory restore · guard_device
