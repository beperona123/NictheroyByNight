# M37 · "Acquire the Vital Essence from inside the Safe"
Tracker: `Tracker_M37_FindVitalEssence` · QuestTrackers[37]
Prev: [M36_pick_up_phoenix_feather](M36_pick_up_phoenix_feather.md) · Next: [M38_craft_elixir_at_bar](M38_craft_elixir_at_bar.md)

**Como conclui:** `Btn_M34_CollectVitalEssence.On Interact → Tracker_M37_FindVitalEssence.Complete`.

**Passos do jogador:**
1. Abrir o cofre de disco: `Btn_M34_InteractSafeDial` → **[V]** `safe dial lock Nocturne` (combinação **1845**).
2. No acerto, `Trig_M34_SafeDialUnlocked` toca `CSD OpenSafe`.
3. Pegar o frasco: `Btn_M34_CollectVitalEssence` (item **[13] Vital Essence**).

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M36_PickUpFeather` When Complete | Habilita `Btn_M34_InteractSafeDial`. |
| 2 | `Trig_M34_SafeDialUnlocked` | Habilitado ao concluir M34 · `CSD OpenSafe.PlayFunction`. |
| 3 | `CSD OpenSafe` OnStopped | Habilita `Btn_M34_CollectVitalEssence`. |
| 4 | `Btn_M34_CollectVitalEssence` | **Completa M37** · se desabilita · `Trig_M34_GrantVitalEssenceItem.Trigger` · `PM_M34_HideVitalEssence.Hide Props`. |

**Como os itens somem:** Prop Manipulator `PM_M34_HideVitalEssence`.
**Ao concluir:** `Tracker_M38_CraftElixirAtBar.Assign to All`.
**Scripts:** [safe_dial_lock_device](../scripts/safe_dial_lock_device.md), [inventory_manager_device](../scripts/inventory_manager_device.md).
