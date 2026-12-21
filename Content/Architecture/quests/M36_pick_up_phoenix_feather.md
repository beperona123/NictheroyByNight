# M36 · "Pick up a Phoenix Feather in the bird cage"
Tracker: `Tracker_M36_PickUpFeather` · QuestTrackers[36]
Prev: [M35_gather_roses_party_room](M35_gather_roses_party_room.md) · Next: [M37_acquire_vital_essence_safe](M37_acquire_vital_essence_safe.md)

**Como conclui:** `Btn_M34_CollectPhoenixFeather.On Interact → Tracker_M36_PickUpFeather.Complete`.

**Passos do jogador:**
1. Examinar a gaiola trancada: `Btn_M34_InspectLockedBirdCage` mostra a dica `HUDMsg_M34_BirdCageLocked`.
2. Pegar a chave da gaiola: `Btn_M34_CollectAncientCageKey` (item **[11] Ancient Key**).
3. Abrir a gaiola: `Btn_M34_UnlockBirdCage` toca `CSD OpenBirdCage`.
4. Pegar a pena: `Btn_M34_CollectPhoenixFeather` (item **[12] Phoenix Feather**).

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M35_GatherRoses` When Complete | Habilita `Btn_M34_CollectAncientCageKey`. |
| 2 | `Btn_M34_CollectAncientCageKey` | Se desabilita · desabilita `Btn_M34_InspectLockedBirdCage` · habilita `Btn_M34_UnlockBirdCage` · `PM_M34_HideAncientCageKey.Hide Props`. |
| 3 | `Btn_M34_UnlockBirdCage` | Se desabilita · `CSD OpenBirdCage.PlayFunction`. |
| 4 | `CSD OpenBirdCage` OnStopped | Habilita `Btn_M34_CollectPhoenixFeather`. |
| 5 | `Btn_M34_CollectPhoenixFeather` | **Completa M36** · se desabilita · `PM_M34_HidePhoenixFeather.Hide Props`. |

**Como os itens somem:** Prop Manipulator `PM_M34_HideAncientCageKey` e `PM_M34_HidePhoenixFeather`.
**Ao concluir:** `Tracker_M37_FindVitalEssence.Assign to All` · habilita `Btn_M34_InteractSafeDial`.
**Scripts:** [inventory_manager_device](../scripts/inventory_manager_device.md).
