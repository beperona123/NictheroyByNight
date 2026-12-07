# M35 · "Gather the elixir ingredients"
Tracker: `Tracker_M35_GatherElixirIngredients` · QuestTrackers[35]
Prev: [M34_find_way_clear_vines](M34_find_way_clear_vines.md) · Next: [M36_craft_elixir_at_bar](M36_craft_elixir_at_bar.md)

**Como conclui:** contador atingindo **Target 5** (3 rosas vermelhas + 1 pena de fênix + 1 essência vital). Cada botão de ingrediente executa `Tracker_M35_GatherElixirIngredients.Increment Progress` e aciona `Trig_M35_UpdateCounterHUD`.

**Passos do jogador** (em qualquer ordem):
1. **3 rosas vermelhas:**
   - Coletadas no lounge do terraço via `Btn_M34_CollectRedRose1`, `Btn_M34_CollectRedRose2`, `Btn_M34_CollectRedRose3` (habilitados).
   - Ao interagir: incrementa progresso, dispara `Trig_M35_UpdateCounterHUD`, oculta os props via `PM_M34_HideRedRose1`, `PM_M34_HideRedRose2`, `PM_M34_HideRedRose3`. **[V]** item **[10] Rose** (empilhável).
2. **Pena de fênix:**
   - `Btn_M34_InspectLockedBirdCage` → `HUDMsg_M34_BirdCageLocked` (dica).
   - `Btn_M34_CollectAncientCageKey` → item **[11] Ancient Key** + `PM_M34_HideAncientCageKey.Hide Props`; habilita `Btn_M34_UnlockBirdCage` e desliga o ExamineCage.
   - `Btn_M34_UnlockBirdCage` (usa Ancient Key) → `CSD OpenBirdCage`, que no fim habilita `Btn_M34_CollectPhoenixFeather`.
   - `Btn_M34_CollectPhoenixFeather` → incrementa progresso, dispara `Trig_M35_UpdateCounterHUD`, item **[12] Phoenix Feather** + `PM_M34_HidePhoenixFeather.Hide Props`.
3. **Essência vital:**
   - `Btn_M34_InteractSafeDial` → **[V]** `safe dial lock Nocturne` (cofre de disco, combinação **1845**).
   - No acerto, `Trig_M34_SafeDialUnlocked` → `CSD OpenSafe`, que habilita `Btn_M34_CollectVitalEssence`.
   - `Btn_M34_CollectVitalEssence` → incrementa progresso, dispara `Trig_M35_UpdateCounterHUD`, item **[13] Vital Essence** + `PM_M34_HideVitalEssence.Hide Props`.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M34_CollectRedRose1`, `Btn_M34_CollectRedRose2`, `Btn_M34_CollectRedRose3` | Increment Progress (1 a cada rosa) · dispara `Trig_M35_UpdateCounterHUD` · oculta via Prop Manipulator. |
| 2 | `Btn_M34_CollectPhoenixFeather` | Increment Progress (1 pena) · dispara `Trig_M35_UpdateCounterHUD` · oculta via Prop Manipulator. |
| 3 | `Btn_M34_CollectVitalEssence` | Increment Progress (1 essência) · dispara `Trig_M35_UpdateCounterHUD` · oculta via Prop Manipulator. |
| 4 | `Trig_M35_UpdateCounterHUD` | **[V]** `Verse_Sys_QuestHUDManager` `UpdateQuestCounterTrigger[35]`: atualiza contador `X/5` em tempo real no HUD. |

**Como os itens somem:** rosas, chave da gaiola, pena e essência via **Prop Manipulator**.
**Ao concluir:** `Tracker_M36_CraftElixirAtBar.Assign to All`.
