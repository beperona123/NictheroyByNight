# M26 · "Search For Fuses"
Tracker: `Tracker_M26_SearchForFuses` · QuestTrackers[26]
Prev: [M25_find_way_first_floor](M25_find_way_first_floor.md) · Next: [M27_insert_fuses_in_fusebox](M27_insert_fuses_in_fusebox.md)

**Como conclui:** contador, **target 2**. `Btn_M26_CollectFuse1`, `Btn_M26_CollectFuse2` (On Interact → Tracker_M26_SearchForFuses.Increment Progress).

**Passos do jogador:** achar os 2 fusíveis pelo prédio ("Pick Up Fuse", instantâneo).

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M25_CheckFusebox` When Complete | Habilita `Btn_M26_CollectFuse1` e `Fuse2`. |
| 2 | `Btn_M26_CollectFuse1`, `Btn_M26_CollectFuse2` — On Interact | `Increment Progress` · se desliga · `PM_M26_HideFuse1`, `PM_M26_HideFuse2` (Hide Props) · `Trig_M26_UpdateCounterHUD.Trigger` · `Accolades_Sys_XPRewards.Award`. **[V]** CollectButtons do item **[8] Fuse** (empilhável). |
| 3 | `Trig_M26_UpdateCounterHUD` | **[V]** `Verse_Sys_QuestHUDManager` `UpdateQuestCounterTrigger[26]`: atualiza o contador X/2 no HUD. |

**Como os itens somem:** **Prop Manipulator** (`PM_M26_HideFuse1`, `PM_M26_HideFuse2`).
**Ao concluir:** `Tracker_M27_InsertFuses.Assign to All` · `Btn_M27_InsertFusesInBox.Enable`.

