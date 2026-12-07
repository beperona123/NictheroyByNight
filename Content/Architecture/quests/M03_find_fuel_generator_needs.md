# M03 · "Find fuel — the generator needs it"
Tracker: `Tracker_M03_FindGeneratorFuel` · QuestTrackers[3]
Prev: [M02_open_garage_door](M02_open_garage_door.md) · Next: [M04_canister_is_empty_search](M04_canister_is_empty_search.md)

**Como conclui:** `Btn_M03_CollectEmptyGasCan.On Interact → Tracker_M03_FindGeneratorFuel.Complete`. Segue o padrão de coleta direta, sem inspect.

**Passos do jogador:** achar o galão na mesa → "Pick up Gas Canister" (0,5 s) → o galão some da mesa e vai para o inventário.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M02_TryGarageSwitch` When Complete → `Btn_M03_CollectEmptyGasCan.Enable` | O botão começa desligado. |
| 2 | `Btn_M03_CollectEmptyGasCan` — On Interact | **Completa M3** · se desliga (one-shot) · `Audio_SFX_PickUpItem.Play` · `Accolades_Sys_XPRewards.Award` · `Prop Manipulator CollectGasCan.Hide Props`. |
| 3 | **[V]** `Verse_Sys_InventoryManager` | `Btn_M03_CollectEmptyGasCan` está nos **CollectButtons** do item **[0] Gas Canister**, que entra no inventário compartilhado. |
| 4 | `Prop Manipulator CollectGasCan` (sobre `Farm GasCan 1`, *Affect All in Zone OFF*) | Esconde o galão da mesa. |

**Como os itens somem:** **Prop Manipulator** (`Prop Manipulator CollectGasCan`).
**Ao concluir:** `Tracker_M04_SearchCarsForGas.Assign to All` · habilita `Btn_M04_SearchEmptyCar1`, `Btn_M04_SearchEmptyCar2`, `Btn_M04_SearchEmptyCar3`, `Btn_M04_SearchEmptyCar4` e `Btn_M04_SearchCarWithGas`.


